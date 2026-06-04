from django.conf import settings
from django.db import models

from apps.common.models import TimeStampedModel


class Notification(TimeStampedModel):
    class Type(models.TextChoices):
        LIKE = "like", "Like"
        SAVE = "save", "Save"
        COMMENT = "comment", "Comment"
        FOLLOW = "follow", "Follow"
        EVENT_STARTED = "event_started", "Event Started"
        EVENT_RESULT = "event_result", "Event Result"
        BADGE_AWARDED = "badge_awarded", "Badge Awarded"
        STITCH_FEATURED = "stitch_featured", "Stitch Featured"
        PATCH_TRENDING = "patch_trending", "Patch Trending"

    receiver = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="notifications")
    actor = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="notifications_triggered")
    type = models.CharField(max_length=30, choices=Type.choices)
    stitch = models.ForeignKey("stitches.Stitch", null=True, blank=True, on_delete=models.SET_NULL, related_name="notifications")
    event = models.ForeignKey("events.Event", null=True, blank=True, on_delete=models.SET_NULL, related_name="notifications")
    patch = models.ForeignKey("patches.Patch", null=True, blank=True, on_delete=models.SET_NULL, related_name="notifications")
    metadata = models.JSONField(default=dict, blank=True)
    is_read = models.BooleanField(default=False)

    class Meta:
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["receiver", "created_at"]),
            models.Index(fields=["receiver", "is_read"]),
        ]
