from django.conf import settings
from django.db import models

from apps.common.models import SoftDeleteModel, TimeStampedModel


class MediaUploadIntent(TimeStampedModel):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        UPLOADED = "uploaded", "Uploaded"
        COMPLETED = "completed", "Completed"
        EXPIRED = "expired", "Expired"

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="media_upload_intents")
    file_name = models.CharField(max_length=255)
    content_type = models.CharField(max_length=100)
    object_key = models.CharField(max_length=255, unique=True)
    upload_url = models.URLField(max_length=2000)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    expires_at = models.DateTimeField()
    metadata = models.JSONField(default=dict, blank=True)

    class Meta:
        ordering = ["-created_at"]


class StitchMedia(SoftDeleteModel):
    class MediaType(models.TextChoices):
        IMAGE = "image", "Image"
        VIDEO = "video", "Video"

    class ProcessingStatus(models.TextChoices):
        PENDING = "pending", "Pending"
        PROCESSING = "processing", "Processing"
        READY = "ready", "Ready"
        FAILED = "failed", "Failed"

    class ModerationStatus(models.TextChoices):
        PENDING = "pending", "Pending"
        SAFE = "safe", "Safe"
        UNSAFE = "unsafe", "Unsafe"
        REVIEW_REQUIRED = "review_required", "Review Required"

    stitch = models.ForeignKey("stitches.Stitch", null=True, blank=True, on_delete=models.SET_NULL, related_name="media")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="media_assets")
    upload_intent = models.ForeignKey(MediaUploadIntent, null=True, blank=True, on_delete=models.SET_NULL, related_name="media_assets")
    media_type = models.CharField(max_length=20, choices=MediaType.choices, default=MediaType.IMAGE)
    original_url = models.URLField(max_length=2000)
    processed_url = models.URLField(blank=True, max_length=2000)
    thumbnail_url = models.URLField(blank=True, max_length=2000)
    blurhash = models.CharField(max_length=255, blank=True)
    width = models.PositiveIntegerField(default=0)
    height = models.PositiveIntegerField(default=0)
    duration_seconds = models.PositiveIntegerField(null=True, blank=True)
    order_index = models.PositiveIntegerField(default=0)
    processing_status = models.CharField(max_length=20, choices=ProcessingStatus.choices, default=ProcessingStatus.PENDING)
    moderation_status = models.CharField(max_length=20, choices=ModerationStatus.choices, default=ModerationStatus.PENDING)

    class Meta:
        ordering = ["order_index", "created_at"]
