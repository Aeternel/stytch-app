from datetime import timedelta
from pathlib import Path
from uuid import uuid4

from django.utils import timezone
from rest_framework import permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response

from apps.media_library.models import MediaUploadIntent, StitchMedia
from apps.media_library.services import build_object_url, ensure_object_exists, generate_upload_url
from apps.media_library.serializers import (
    CompleteUploadSerializer,
    MediaUploadIntentSerializer,
    MediaUploadIntentWriteSerializer,
    StitchMediaDetailSerializer,
    StitchMediaListSerializer,
    StitchMediaWriteSerializer,
)
from core.permissions import IsOwnerOrReadOnly
from core.viewsets import BaseModelViewSet


class StitchMediaViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrReadOnly]
    list_serializer_class = StitchMediaListSerializer
    detail_serializer_class = StitchMediaDetailSerializer
    write_serializer_class = StitchMediaWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return StitchMedia.objects.none()
        return StitchMedia.objects.filter(user=self.request.user).select_related("upload_intent", "stitch")

    @action(detail=False, methods=["post"], url_path="upload-intent")
    def upload_intent(self, request):
        serializer = MediaUploadIntentWriteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        file_name = Path(serializer.validated_data["file_name"]).name.replace(" ", "-")
        object_key = f"uploads/{request.user.id}/{uuid4()}-{file_name}"
        upload_url = generate_upload_url(
            object_key=object_key,
            content_type=serializer.validated_data["content_type"],
        )
        intent = MediaUploadIntent.objects.create(
            user=request.user,
            file_name=serializer.validated_data["file_name"],
            content_type=serializer.validated_data["content_type"],
            object_key=object_key,
            upload_url=upload_url,
            expires_at=timezone.now() + timedelta(minutes=15),
            metadata={
                **serializer.validated_data.get("metadata", {}),
                "provider": "s3",
            },
        )
        return Response(MediaUploadIntentSerializer(intent).data, status=status.HTTP_201_CREATED)

    @action(detail=False, methods=["post"], url_path="complete-upload")
    def complete_upload(self, request):
        serializer = CompleteUploadSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        intent = serializer.validated_data["upload_intent"]
        if intent.user != request.user:
            return Response({"detail": "Upload intent does not belong to you."}, status=status.HTTP_403_FORBIDDEN)
        try:
            ensure_object_exists(intent.object_key)
        except FileNotFoundError as exc:
            return Response({"detail": str(exc)}, status=status.HTTP_400_BAD_REQUEST)
        intent.status = MediaUploadIntent.Status.COMPLETED
        intent.save(update_fields=["status", "updated_at"])
        original_url = build_object_url(intent.object_key)
        media = StitchMedia.objects.create(
            user=request.user,
            upload_intent=intent,
            original_url=original_url,
            processed_url=original_url,
            thumbnail_url=original_url,
            width=serializer.validated_data.get("width", 0),
            height=serializer.validated_data.get("height", 0),
            processing_status=StitchMedia.ProcessingStatus.PENDING,
            moderation_status=StitchMedia.ModerationStatus.PENDING,
        )
        return Response(StitchMediaDetailSerializer(media).data, status=status.HTTP_201_CREATED)
