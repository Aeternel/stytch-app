from django.conf import settings
from django.db import models

from apps.common.models import SoftDeleteModel, TimeStampedModel


class Stitch(SoftDeleteModel):
    class Visibility(models.TextChoices):
        PUBLIC = "public", "Public"
        FOLLOWERS_ONLY = "followers_only", "Followers Only"
        PRIVATE = "private", "Private"
        EVENT_ONLY = "event_only", "Event Only"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        PUBLISHED = "published", "Published"
        ARCHIVED = "archived", "Archived"
        HIDDEN = "hidden", "Hidden"
        DELETED = "deleted", "Deleted"
        FLAGGED = "flagged", "Flagged"
        UNDER_REVIEW = "under_review", "Under Review"

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="stitches")
    caption = models.TextField(blank=True)
    visibility = models.CharField(max_length=20, choices=Visibility.choices, default=Visibility.PUBLIC)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.DRAFT)
    primary_media = models.ForeignKey("media_library.StitchMedia", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    event = models.ForeignKey("events.Event", null=True, blank=True, on_delete=models.SET_NULL, related_name="stitches")
    like_count = models.PositiveIntegerField(default=0)
    save_count = models.PositiveIntegerField(default=0)
    comment_count = models.PositiveIntegerField(default=0)
    share_count = models.PositiveIntegerField(default=0)
    view_count = models.PositiveIntegerField(default=0)
    heat_score = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    ranking_score = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    posted_at = models.DateTimeField(null=True, blank=True)
    is_daily_drop = models.BooleanField(default=False)

    class Meta:
        ordering = ["-posted_at", "-created_at"]
        indexes = [
            models.Index(fields=["user", "created_at"]),
            models.Index(fields=["status", "created_at"]),
            models.Index(fields=["heat_score"]),
            models.Index(fields=["posted_at"]),
            models.Index(fields=["event"]),
            models.Index(fields=["visibility"]),
        ]


class DailyDropMarker(TimeStampedModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="daily_drop_markers")
    stitch = models.ForeignKey("stitches.Stitch", on_delete=models.CASCADE, related_name="daily_drop_markers")
    date = models.DateField()
    timezone = models.CharField(max_length=64, default="UTC")

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["user", "date"], name="unique_daily_drop_per_day"),
        ]


class Like(TimeStampedModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="likes")
    stitch = models.ForeignKey("stitches.Stitch", on_delete=models.CASCADE, related_name="likes")

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["user", "stitch"], name="unique_stitch_like"),
        ]
        indexes = [
            models.Index(fields=["stitch"]),
            models.Index(fields=["user"]),
        ]


class Comment(SoftDeleteModel):
    class Status(models.TextChoices):
        VISIBLE = "visible", "Visible"
        HIDDEN = "hidden", "Hidden"
        FLAGGED = "flagged", "Flagged"
        DELETED = "deleted", "Deleted"

    stitch = models.ForeignKey("stitches.Stitch", on_delete=models.CASCADE, related_name="comments")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="comments")
    parent_comment = models.ForeignKey("self", null=True, blank=True, on_delete=models.SET_NULL, related_name="replies")
    body = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.VISIBLE)
    like_count = models.PositiveIntegerField(default=0)

    class Meta:
        ordering = ["created_at"]


class CommentLike(TimeStampedModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="comment_likes")
    comment = models.ForeignKey("stitches.Comment", on_delete=models.CASCADE, related_name="comment_likes")

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["user", "comment"], name="unique_comment_like"),
        ]


class ShareEvent(TimeStampedModel):
    class Platform(models.TextChoices):
        COPY_LINK = "copy_link", "Copy Link"
        INSTAGRAM = "instagram", "Instagram"
        WHATSAPP = "whatsapp", "WhatsApp"
        SNAPCHAT = "snapchat", "Snapchat"
        X = "x", "X"
        NATIVE_SHARE = "native_share", "Native Share"
        OTHER = "other", "Other"

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="share_events")
    stitch = models.ForeignKey("stitches.Stitch", on_delete=models.CASCADE, related_name="share_events")
    platform = models.CharField(max_length=20, choices=Platform.choices)
    share_target = models.CharField(max_length=120, blank=True)
