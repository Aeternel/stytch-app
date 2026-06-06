from django.db import models
from django.db.models import F
from django.db.models.functions import Random
from rest_framework import permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response

from apps.closets.models import Closet, Follow, Rotation
from apps.closets.serializers import (
    ClosetDetailSerializer,
    ClosetListSerializer,
    ClosetWriteSerializer,
    FollowDetailSerializer,
    FollowListSerializer,
    FollowWriteSerializer,
    RotationDetailSerializer,
    RotationListSerializer,
    RotationWriteSerializer,
)
from apps.events.models import UserBadge
from apps.racks.models import Rack
from apps.stitches.models import Stitch
from core.permissions import IsOwnerOrReadOnly
from core.viewsets import BaseModelViewSet


class ClosetViewSet(BaseModelViewSet):
    queryset = Closet.objects.select_related("user")
    lookup_field = "username"
    permission_classes = [IsOwnerOrReadOnly]
    list_serializer_class = ClosetListSerializer
    detail_serializer_class = ClosetDetailSerializer
    write_serializer_class = ClosetWriteSerializer
    search_fields = ("username", "display_name", "bio")

    def get_permissions(self):
        if self.action in {"me", "follow"}:
            return [permissions.IsAuthenticated()]
        if self.action in {"list", "retrieve", "stitches", "racks", "badges", "suggestions"}:
            return [permissions.AllowAny()]
        return super().get_permissions()

    @action(detail=False, methods=["get", "patch"], url_path="me")
    def me(self, request):
        closet = request.user.closet
        if request.method == "PATCH":
            serializer = self.get_serializer(closet, data=request.data, partial=True)
            serializer.is_valid(raise_exception=True)
            serializer.save()
            return Response(ClosetDetailSerializer(closet).data)
        return Response(ClosetDetailSerializer(closet).data)

    @action(detail=True, methods=["get"], url_path="stitches")
    def stitches(self, request, username=None):
        closet = self.get_object()
        queryset = Stitch.objects.filter(user=closet.user, status=Stitch.Status.PUBLISHED).select_related("user", "user__closet", "event", "primary_media").prefetch_related("media", "stitch_patches__patch")
        page = self.paginate_queryset(queryset)
        from apps.stitches.serializers import StitchListSerializer

        serializer = StitchListSerializer(page, many=True, context={"request": request})
        return self.get_paginated_response(serializer.data)

    @action(detail=True, methods=["get"], url_path="racks")
    def racks(self, request, username=None):
        closet = self.get_object()
        queryset = Rack.objects.filter(user=closet.user).prefetch_related(
            "items__stitch__media",
            "items__stitch__primary_media",
            "items__stitch__primary_media__upload_intent",
            "items__stitch__media__upload_intent",
        )
        if request.user != closet.user:
            queryset = queryset.filter(visibility=Rack.Visibility.PUBLIC)
        page = self.paginate_queryset(queryset)
        from apps.racks.serializers import RackListSerializer

        serializer = RackListSerializer(page, many=True, context={"request": request})
        return self.get_paginated_response(serializer.data)

    @action(detail=True, methods=["get"], url_path="badges")
    def badges(self, request, username=None):
        closet = self.get_object()
        queryset = UserBadge.objects.filter(user=closet.user).select_related("badge", "event")
        page = self.paginate_queryset(queryset)
        from apps.events.serializers import UserBadgeListSerializer

        serializer = UserBadgeListSerializer(page, many=True, context={"request": request})
        return self.get_paginated_response(serializer.data)

    @action(detail=False, methods=["get"], url_path="suggestions")
    def suggestions(self, request):
        query = (request.query_params.get("q") or request.query_params.get("search") or "").strip()
        queryset = Closet.objects.filter(is_private=False).select_related("user")
        if query:
            queryset = queryset.filter(
                models.Q(username__icontains=query)
                | models.Q(display_name__icontains=query)
                | models.Q(bio__icontains=query)
            )
        queryset = queryset.annotate(_random_order=Random()).order_by("_random_order")[:12]
        return Response(ClosetListSerializer(queryset, many=True).data)

    @action(detail=True, methods=["post", "delete"], url_path="follow")
    def follow(self, request, username=None):
        closet = self.get_object()
        if closet.user == request.user:
            return Response({"detail": "You cannot follow yourself."}, status=status.HTTP_400_BAD_REQUEST)

        if request.method == "POST":
            follow, created = Follow.objects.get_or_create(
                follower=request.user,
                following=closet.user,
                defaults={"status": Follow.Status.PENDING if closet.is_private else Follow.Status.ACTIVE},
            )
            if created and follow.status == Follow.Status.ACTIVE:
                Closet.objects.filter(user=closet.user).update(follower_count=F("follower_count") + 1)
                Closet.objects.filter(user=request.user).update(following_count=F("following_count") + 1)
            return Response(FollowDetailSerializer(follow).data, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)

        deleted, _ = Follow.objects.filter(follower=request.user, following=closet.user).delete()
        if deleted:
            Closet.objects.filter(user=closet.user).update(follower_count=F("follower_count") - 1)
            Closet.objects.filter(user=request.user).update(following_count=F("following_count") - 1)
        return Response(status=status.HTTP_204_NO_CONTENT)


class FollowViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = FollowListSerializer
    detail_serializer_class = FollowDetailSerializer
    write_serializer_class = FollowWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return Follow.objects.none()
        return Follow.objects.filter(follower=self.request.user).select_related("follower", "following")


class RotationViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = RotationListSerializer
    detail_serializer_class = RotationDetailSerializer
    write_serializer_class = RotationWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return Rotation.objects.none()
        return Rotation.objects.filter(user=self.request.user)

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)
