from rest_framework import permissions, status
from rest_framework.decorators import action
from rest_framework.exceptions import PermissionDenied
from rest_framework.response import Response
from django.utils.text import slugify

from apps.patches.models import Patch, StitchPatch
from apps.patches.serializers import (
    PatchDetailSerializer,
    PatchListSerializer,
    PatchWriteSerializer,
    StitchPatchDetailSerializer,
    StitchPatchListSerializer,
    StitchPatchWriteSerializer,
)
from apps.stitches.models import Stitch
from core.permissions import IsAdminOrReadOnly
from core.viewsets import BaseModelViewSet


class PatchViewSet(BaseModelViewSet):
    queryset = Patch.objects.all()
    lookup_field = "slug"
    permission_classes = [permissions.AllowAny]
    list_serializer_class = PatchListSerializer
    detail_serializer_class = PatchDetailSerializer
    write_serializer_class = PatchWriteSerializer
    search_fields = ("name", "description", "slug")

    def create(self, request, *args, **kwargs):
        return Response({"detail": "Use /api/patches/suggest/ for user suggestions."}, status=status.HTTP_405_METHOD_NOT_ALLOWED)

    @action(detail=False, methods=["get"], url_path="trending")
    def trending(self, request):
        queryset = self.filter_queryset(self.get_queryset().order_by("-heat_score", "-usage_count")[:20])
        return Response(PatchListSerializer(queryset, many=True).data)

    @action(detail=False, methods=["post"], url_path="suggest", permission_classes=[permissions.IsAuthenticated])
    def suggest(self, request):
        serializer = PatchWriteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        patch = serializer.save(created_by=request.user, is_official=False)
        return Response(PatchDetailSerializer(patch).data, status=status.HTTP_201_CREATED)

    @action(detail=False, methods=["post"], url_path="ensure", permission_classes=[permissions.IsAuthenticated])
    def ensure(self, request):
        name = (request.data.get("name") or "").strip()
        if not name:
            return Response({"detail": "Name is required."}, status=status.HTTP_400_BAD_REQUEST)
        slug = slugify(name)[:100]
        if not slug:
            return Response({"detail": "Could not generate a valid tag slug."}, status=status.HTTP_400_BAD_REQUEST)
        patch, created = Patch.objects.get_or_create(
            slug=slug,
            defaults={
                "name": name[:80],
                "description": request.data.get("description", ""),
                "patch_type": request.data.get("patch_type", Patch.PatchType.CUSTOM),
                "color": request.data.get("color", ""),
                "created_by": request.user,
                "is_official": False,
                "is_featured": False,
            },
        )
        if not created and patch.name != name[:80]:
            patch.name = patch.name or name[:80]
            patch.save(update_fields=["name", "updated_at"])
        return Response(PatchDetailSerializer(patch).data, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)

    @action(detail=True, methods=["get"], url_path="stitches")
    def stitches(self, request, slug=None):
        patch = self.get_object()
        queryset = Stitch.objects.filter(stitch_patches__patch=patch, status=Stitch.Status.PUBLISHED).select_related("user", "user__closet", "event", "primary_media").prefetch_related("media", "stitch_patches__patch").distinct()
        page = self.paginate_queryset(queryset)
        from apps.stitches.serializers import StitchListSerializer

        serializer = StitchListSerializer(page, many=True, context={"request": request})
        return self.get_paginated_response(serializer.data)


class AdminPatchViewSet(BaseModelViewSet):
    queryset = Patch.objects.all()
    permission_classes = [permissions.IsAdminUser]
    list_serializer_class = PatchListSerializer
    detail_serializer_class = PatchDetailSerializer
    write_serializer_class = PatchWriteSerializer


class StitchPatchViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = StitchPatchListSerializer
    detail_serializer_class = StitchPatchDetailSerializer
    write_serializer_class = StitchPatchWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return StitchPatch.objects.none()
        return StitchPatch.objects.filter(added_by=self.request.user).select_related("patch", "stitch")

    def perform_create(self, serializer):
        stitch = serializer.validated_data["stitch"]
        if stitch.user != self.request.user:
            raise PermissionDenied("You can only patch your own Stitch.")
        if stitch.stitch_patches.count() >= 5:
            raise PermissionDenied("A Stitch can only have up to 5 patches.")
        serializer.save(added_by=self.request.user)
