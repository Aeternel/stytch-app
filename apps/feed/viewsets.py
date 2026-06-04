from rest_framework import permissions, viewsets
from rest_framework.decorators import action

from apps.events.models import Event
from apps.patches.models import Patch
from apps.stitches.models import Stitch
from apps.stitches.serializers import StitchListSerializer
from core.pagination import DefaultCursorPagination


class FeedViewSet(viewsets.GenericViewSet):
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]
    serializer_class = StitchListSerializer
    pagination_class = DefaultCursorPagination

    def _serialize(self, request, queryset):
        page = self.paginate_queryset(queryset)
        serializer = self.get_serializer(page, many=True, context={"request": request})
        return self.get_paginated_response(serializer.data)

    def _base_queryset(self):
        return Stitch.objects.filter(status=Stitch.Status.PUBLISHED, deleted_at__isnull=True).select_related("user", "user__closet", "event", "primary_media").prefetch_related("media", "stitch_patches__patch")

    @action(detail=False, methods=["get"], url_path="following")
    def following(self, request):
        queryset = self._base_queryset().filter(user__in=request.user.following_links.values("following_id")) if request.user.is_authenticated else self._base_queryset().none()
        return self._serialize(request, queryset)

    @action(detail=False, methods=["get"], url_path="explore")
    def explore(self, request):
        queryset = self._base_queryset().order_by("-ranking_score", "-heat_score", "-posted_at")
        return self._serialize(request, queryset)

    @action(detail=False, methods=["get"], url_path="heat")
    def heat(self, request):
        queryset = self._base_queryset().order_by("-heat_score", "-posted_at")
        return self._serialize(request, queryset)

    @action(detail=False, methods=["get"], url_path=r"patches/(?P<slug>[^/.]+)")
    def patches(self, request, slug=None):
        patch = Patch.objects.get(slug=slug)
        queryset = self._base_queryset().filter(stitch_patches__patch=patch).distinct()
        return self._serialize(request, queryset)

    @action(detail=False, methods=["get"], url_path=r"events/(?P<event_slug>[^/.]+)")
    def events(self, request, event_slug=None):
        event = Event.objects.get(slug=event_slug)
        queryset = self._base_queryset().filter(event=event)
        return self._serialize(request, queryset)

    @action(detail=False, methods=["get"], url_path=r"closets/(?P<username>[^/.]+)")
    def closets(self, request, username=None):
        queryset = self._base_queryset().filter(user__closet__username=username)
        return self._serialize(request, queryset)
