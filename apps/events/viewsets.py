from django.db.models import F
from django.utils import timezone
from rest_framework import permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response

from apps.events.models import Event, EventBadge, EventEntry, EventVote, UserBadge
from apps.events.serializers import (
    EventBadgeDetailSerializer,
    EventBadgeListSerializer,
    EventBadgeWriteSerializer,
    EventDetailSerializer,
    EventEntryDetailSerializer,
    EventEntryListSerializer,
    EventEntryWriteSerializer,
    EventListSerializer,
    EventVoteWriteSerializer,
    EventWriteSerializer,
    UserBadgeDetailSerializer,
    UserBadgeListSerializer,
    UserBadgeWriteSerializer,
)
from core.viewsets import BaseModelViewSet


class EventViewSet(BaseModelViewSet):
    queryset = Event.objects.all().select_related("theme_patch", "created_by")
    lookup_field = "slug"
    permission_classes = [permissions.AllowAny]
    list_serializer_class = EventListSerializer
    detail_serializer_class = EventDetailSerializer
    write_serializer_class = EventWriteSerializer
    search_fields = ("title", "description", "slug")

    @action(detail=False, methods=["get"], url_path="active")
    def active(self, request):
        queryset = self.get_queryset().filter(status__in=[Event.Status.ACCEPTING_SUBMISSIONS, Event.Status.VOTING, Event.Status.JUDGING])
        page = self.paginate_queryset(queryset)
        return self.get_paginated_response(EventListSerializer(page, many=True).data)

    @action(detail=False, methods=["get"], url_path="upcoming")
    def upcoming(self, request):
        queryset = self.get_queryset().filter(starts_at__gt=timezone.now()).order_by("starts_at")
        page = self.paginate_queryset(queryset)
        return self.get_paginated_response(EventListSerializer(page, many=True).data)

    @action(detail=True, methods=["get", "post"], url_path="entries", permission_classes=[permissions.IsAuthenticatedOrReadOnly])
    def entries(self, request, slug=None):
        event = self.get_object()
        if request.method == "POST":
            serializer = EventEntryWriteSerializer(data=request.data)
            serializer.is_valid(raise_exception=True)
            entry, created = EventEntry.objects.get_or_create(
                event=event,
                user=request.user,
                defaults={"stitch": serializer.validated_data["stitch"]},
            )
            return Response(EventEntryDetailSerializer(entry).data, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)
        queryset = event.entries.select_related("stitch", "user").order_by("rank", "-final_score", "-score")
        page = self.paginate_queryset(queryset)
        return self.get_paginated_response(EventEntryListSerializer(page, many=True).data)

    @action(detail=True, methods=["delete"], url_path="entries/me", permission_classes=[permissions.IsAuthenticated])
    def remove_my_entry(self, request, slug=None):
        event = self.get_object()
        EventEntry.objects.filter(event=event, user=request.user).delete()
        return Response(status=status.HTTP_204_NO_CONTENT)

    @action(detail=True, methods=["post", "delete"], url_path=r"entries/(?P<entry_id>[^/.]+)/vote", permission_classes=[permissions.IsAuthenticated])
    def vote(self, request, slug=None, entry_id=None):
        event = self.get_object()
        entry = event.entries.get(id=entry_id)
        if request.method == "POST":
            serializer = EventVoteWriteSerializer(data=request.data or {"vote_type": EventVote.VoteType.VOTE, "weight": 1})
            serializer.is_valid(raise_exception=True)
            vote, created = EventVote.objects.get_or_create(
                event=event,
                event_entry=entry,
                voter=request.user,
                defaults=serializer.validated_data,
            )
            if created:
                EventEntry.objects.filter(id=entry.id).update(vote_count=F("vote_count") + 1)
            return Response({"voted": True}, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)
        deleted, _ = EventVote.objects.filter(event=event, event_entry=entry, voter=request.user).delete()
        if deleted:
            EventEntry.objects.filter(id=entry.id).update(vote_count=F("vote_count") - 1)
        return Response(status=status.HTTP_204_NO_CONTENT)

    @action(detail=True, methods=["get"], url_path="leaderboard")
    def leaderboard(self, request, slug=None):
        event = self.get_object()
        queryset = event.entries.select_related("stitch", "user").order_by("rank", "-final_score", "-score")[:50]
        return Response(EventEntryListSerializer(queryset, many=True).data)

    @action(detail=True, methods=["get"], url_path="results")
    def results(self, request, slug=None):
        event = self.get_object()
        queryset = event.entries.filter(status__in=[EventEntry.Status.FINALIST, EventEntry.Status.WINNER]).order_by("rank", "-final_score")
        return Response(EventEntryListSerializer(queryset, many=True).data)


class AdminEventViewSet(BaseModelViewSet):
    queryset = Event.objects.all()
    permission_classes = [permissions.IsAdminUser]
    list_serializer_class = EventListSerializer
    detail_serializer_class = EventDetailSerializer
    write_serializer_class = EventWriteSerializer

    def perform_create(self, serializer):
        serializer.save(created_by=self.request.user)

    @action(detail=True, methods=["post"], url_path="publish-results")
    def publish_results(self, request, pk=None):
        event = self.get_object()
        event.result_published_at = timezone.now()
        event.status = Event.Status.COMPLETED
        event.save(update_fields=["result_published_at", "status", "updated_at"])
        return Response(EventDetailSerializer(event).data)

    @action(detail=True, methods=["post"], url_path="recalculate-scores")
    def recalculate_scores(self, request, pk=None):
        event = self.get_object()
        for rank, entry in enumerate(event.entries.order_by("-vote_count", "-like_score", "-save_score"), start=1):
            entry.rank = rank
            entry.final_score = entry.vote_count + entry.like_score + entry.save_score + entry.share_score + entry.view_score + entry.judge_score
            entry.save(update_fields=["rank", "final_score", "updated_at"])
        return Response({"recalculated": True})

    @action(detail=True, methods=["post"], url_path="award-badges")
    def award_badges(self, request, pk=None):
        event = self.get_object()
        winner_badge = EventBadge.objects.filter(badge_type=EventBadge.BadgeType.WINNER).first()
        if winner_badge:
            for entry in event.entries.filter(status=EventEntry.Status.WINNER):
                UserBadge.objects.get_or_create(user=entry.user, badge=winner_badge, event=event, awarded_for_stitch=entry.stitch)
        return Response({"awarded": True})


class EventBadgeViewSet(BaseModelViewSet):
    queryset = EventBadge.objects.all()
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]
    list_serializer_class = EventBadgeListSerializer
    detail_serializer_class = EventBadgeDetailSerializer
    write_serializer_class = EventBadgeWriteSerializer


class UserBadgeViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]
    list_serializer_class = UserBadgeListSerializer
    detail_serializer_class = UserBadgeDetailSerializer
    write_serializer_class = UserBadgeWriteSerializer

    def get_queryset(self):
        queryset = UserBadge.objects.select_related("badge", "event", "user")
        if self.request.user.is_authenticated:
            return queryset
        return queryset.none()
