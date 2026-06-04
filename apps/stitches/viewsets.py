from django.db.models import F, Q
from django.utils import timezone
from rest_framework import permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response

from apps.analytics.models import AnalyticsEvent
from apps.notifications.models import Notification
from apps.racks.models import Rack, RackItem
from apps.stitches.models import Comment, CommentLike, DailyDropMarker, Like, ShareEvent, Stitch
from apps.stitches.serializers import (
    CommentDetailSerializer,
    CommentListSerializer,
    CommentWriteSerializer,
    DailyDropMarkerDetailSerializer,
    DailyDropMarkerListSerializer,
    DailyDropMarkerWriteSerializer,
    ShareEventWriteSerializer,
    StitchDetailSerializer,
    StitchListSerializer,
    StitchWriteSerializer,
)
from core.permissions import IsOwnerOrReadOnly
from core.viewsets import BaseModelViewSet


class StitchViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticatedOrReadOnly, IsOwnerOrReadOnly]
    list_serializer_class = StitchListSerializer
    detail_serializer_class = StitchDetailSerializer
    write_serializer_class = StitchWriteSerializer
    search_fields = ("caption",)

    def get_queryset(self):
        queryset = Stitch.objects.filter(deleted_at__isnull=True).select_related("user", "user__closet", "event", "primary_media").prefetch_related("media", "stitch_patches__patch", "likes", "rack_items", "event_entries")
        if not self.request.user.is_authenticated:
            return queryset.filter(status=Stitch.Status.PUBLISHED, visibility=Stitch.Visibility.PUBLIC)
        if self.action in {"update", "partial_update", "destroy"}:
            return queryset.filter(user=self.request.user)
        if self.action == "list":
            return queryset.filter(user=self.request.user)
        return queryset.filter(
            Q(user=self.request.user) |
            Q(status=Stitch.Status.PUBLISHED, visibility=Stitch.Visibility.PUBLIC)
        ).distinct()

    def perform_create(self, serializer):
        media_ids = serializer.validated_data.pop("media_ids", [])
        patch_ids = serializer.validated_data.pop("patch_ids", [])
        stitch = serializer.save(
            user=self.request.user,
            posted_at=timezone.now() if serializer.validated_data.get("status") == Stitch.Status.PUBLISHED else None,
        )
        if media_ids:
            stitch.media.set(media_ids)
        if patch_ids:
            from apps.patches.models import StitchPatch

            StitchPatch.objects.bulk_create(
                [StitchPatch(stitch=stitch, patch=patch, added_by=self.request.user) for patch in patch_ids],
                ignore_conflicts=True,
            )
        if stitch.is_daily_drop:
            DailyDropMarker.objects.update_or_create(
                user=self.request.user,
                date=timezone.localdate(),
                defaults={"stitch": stitch, "timezone": self.request.headers.get("X-Timezone", "UTC")},
            )

    @action(detail=True, methods=["post"], url_path="publish")
    def publish(self, request, pk=None):
        stitch = self.get_object()
        stitch.status = Stitch.Status.PUBLISHED
        stitch.posted_at = timezone.now()
        stitch.save(update_fields=["status", "posted_at", "updated_at"])
        return Response(StitchDetailSerializer(stitch, context={"request": request}).data)

    @action(detail=True, methods=["post"], url_path="archive")
    def archive(self, request, pk=None):
        stitch = self.get_object()
        stitch.status = Stitch.Status.ARCHIVED
        stitch.save(update_fields=["status", "updated_at"])
        return Response(StitchDetailSerializer(stitch, context={"request": request}).data)

    @action(detail=True, methods=["post", "delete"], url_path="like", permission_classes=[permissions.IsAuthenticated])
    def like(self, request, pk=None):
        stitch = self.get_object()
        if request.method == "POST":
            like, created = Like.objects.get_or_create(user=request.user, stitch=stitch)
            if created:
                Stitch.objects.filter(id=stitch.id).update(like_count=F("like_count") + 1)
                if stitch.user != request.user:
                    Notification.objects.create(receiver=stitch.user, actor=request.user, type=Notification.Type.LIKE, stitch=stitch)
            return Response({"liked": True}, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)
        deleted, _ = Like.objects.filter(user=request.user, stitch=stitch).delete()
        if deleted:
            Stitch.objects.filter(id=stitch.id).update(like_count=F("like_count") - 1)
        return Response(status=status.HTTP_204_NO_CONTENT)

    @action(detail=True, methods=["get", "post"], url_path="comments")
    def comments(self, request, pk=None):
        stitch = self.get_object()
        if request.method == "POST":
            serializer = CommentWriteSerializer(data={**request.data, "stitch": stitch.id})
            serializer.is_valid(raise_exception=True)
            comment = serializer.save(user=request.user)
            Stitch.objects.filter(id=stitch.id).update(comment_count=F("comment_count") + 1)
            if stitch.user != request.user:
                Notification.objects.create(receiver=stitch.user, actor=request.user, type=Notification.Type.COMMENT, stitch=stitch)
            return Response(CommentDetailSerializer(comment).data, status=status.HTTP_201_CREATED)
        queryset = stitch.comments.filter(deleted_at__isnull=True).select_related("user", "user__closet")
        page = self.paginate_queryset(queryset)
        serializer = CommentListSerializer(page, many=True)
        return self.get_paginated_response(serializer.data)

    @action(detail=True, methods=["post"], url_path="view", permission_classes=[permissions.AllowAny])
    def view(self, request, pk=None):
        stitch = self.get_object()
        Stitch.objects.filter(id=stitch.id).update(view_count=F("view_count") + 1)
        AnalyticsEvent.objects.create(
            user=request.user if request.user.is_authenticated else None,
            session_id=request.headers.get("X-Session-Id", ""),
            event_name="stitch_viewed",
            target_type="stitch",
            target_id=stitch.id,
        )
        return Response({"viewed": True})

    @action(detail=True, methods=["post"], url_path="rack", permission_classes=[permissions.IsAuthenticated])
    def rack(self, request, pk=None):
        stitch = self.get_object()
        rack = None
        rack_id = request.data.get("rack_id")
        if rack_id:
            rack = Rack.objects.get(id=rack_id, user=request.user)
        else:
            rack = Rack.objects.filter(user=request.user, name="Saved").first()
        item, created = RackItem.objects.get_or_create(rack=rack, stitch=stitch, defaults={"user": request.user, "note": request.data.get("note", "")})
        if created:
            Rack.objects.filter(id=rack.id).update(stitch_count=F("stitch_count") + 1)
            Stitch.objects.filter(id=stitch.id).update(save_count=F("save_count") + 1)
            if stitch.user != request.user:
                Notification.objects.create(receiver=stitch.user, actor=request.user, type=Notification.Type.SAVE, stitch=stitch)
        return Response({"rack_item_id": item.id, "created": created}, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)

    @action(detail=True, methods=["post"], url_path="share", permission_classes=[permissions.IsAuthenticated])
    def share(self, request, pk=None):
        stitch = self.get_object()
        serializer = ShareEventWriteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        ShareEvent.objects.create(user=request.user, stitch=stitch, **serializer.validated_data)
        Stitch.objects.filter(id=stitch.id).update(share_count=F("share_count") + 1)
        return Response({"shared": True}, status=status.HTTP_201_CREATED)

    def destroy(self, request, *args, **kwargs):
        stitch = self.get_object()
        stitch.status = Stitch.Status.DELETED
        stitch.soft_delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class DailyDropMarkerViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = DailyDropMarkerListSerializer
    detail_serializer_class = DailyDropMarkerDetailSerializer
    write_serializer_class = DailyDropMarkerWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return DailyDropMarker.objects.none()
        return DailyDropMarker.objects.filter(user=self.request.user).select_related("stitch")

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class CommentViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticatedOrReadOnly, IsOwnerOrReadOnly]
    list_serializer_class = CommentListSerializer
    detail_serializer_class = CommentDetailSerializer
    write_serializer_class = CommentWriteSerializer

    def get_queryset(self):
        return Comment.objects.filter(deleted_at__isnull=True).select_related("user", "user__closet", "stitch")

    def perform_create(self, serializer):
        comment = serializer.save(user=self.request.user)
        Stitch.objects.filter(id=comment.stitch_id).update(comment_count=F("comment_count") + 1)

    @action(detail=True, methods=["post"], url_path="like", permission_classes=[permissions.IsAuthenticated])
    def like(self, request, pk=None):
        comment = self.get_object()
        like, created = CommentLike.objects.get_or_create(user=request.user, comment=comment)
        if created:
            Comment.objects.filter(id=comment.id).update(like_count=F("like_count") + 1)
        return Response({"liked": True}, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)

    def destroy(self, request, *args, **kwargs):
        comment = self.get_object()
        comment.status = Comment.Status.DELETED
        comment.soft_delete()
        Stitch.objects.filter(id=comment.stitch_id).update(comment_count=F("comment_count") - 1)
        return Response(status=status.HTTP_204_NO_CONTENT)
