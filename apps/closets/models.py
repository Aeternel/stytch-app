from django.db import models

from apps.common.models import TimeStampedModel


class Closet(TimeStampedModel):
    user = models.OneToOneField("accounts.User", on_delete=models.CASCADE, related_name="closet")
    display_name = models.CharField(max_length=100)
    username = models.CharField(max_length=32, unique=True, db_index=True)
    pronouns = models.CharField(max_length=64, blank=True)
    bio = models.TextField(blank=True)
    avatar_url = models.URLField(blank=True)
    banner_url = models.URLField(blank=True)
    location_label = models.CharField(max_length=120, blank=True)
    style_score = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    total_drops = models.PositiveIntegerField(default=0)
    total_likes_received = models.PositiveIntegerField(default=0)
    total_saves_received = models.PositiveIntegerField(default=0)
    total_views_received = models.PositiveIntegerField(default=0)
    follower_count = models.PositiveIntegerField(default=0)
    following_count = models.PositiveIntegerField(default=0)
    is_private = models.BooleanField(default=False)
    hide_saved_racks = models.BooleanField(default=False)
    hide_event_history = models.BooleanField(default=False)

    class Meta:
        ordering = ["username"]
        indexes = [
            models.Index(fields=["username"]),
            models.Index(fields=["user"]),
        ]

    def save(self, *args, **kwargs):
        if self.user_id and not self.username:
            self.username = self.user.username
        super().save(*args, **kwargs)

    def __str__(self):
        return self.username


class Follow(TimeStampedModel):
    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        PENDING = "pending", "Pending"
        BLOCKED = "blocked", "Blocked"

    follower = models.ForeignKey("accounts.User", on_delete=models.CASCADE, related_name="following_links")
    following = models.ForeignKey("accounts.User", on_delete=models.CASCADE, related_name="follower_links")
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["follower", "following"], name="unique_follow_relationship"),
        ]
        indexes = [
            models.Index(fields=["follower", "following"]),
        ]


class ClosetStatsDaily(TimeStampedModel):
    user = models.ForeignKey("accounts.User", on_delete=models.CASCADE, related_name="daily_stats")
    date = models.DateField(db_index=True)
    drops_count = models.PositiveIntegerField(default=0)
    views_received = models.PositiveIntegerField(default=0)
    likes_received = models.PositiveIntegerField(default=0)
    saves_received = models.PositiveIntegerField(default=0)
    shares_received = models.PositiveIntegerField(default=0)
    comments_received = models.PositiveIntegerField(default=0)
    profile_views = models.PositiveIntegerField(default=0)
    follower_gain = models.IntegerField(default=0)
    top_patch = models.ForeignKey("patches.Patch", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    top_stitch = models.ForeignKey("stitches.Stitch", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["user", "date"], name="unique_closet_stats_daily"),
        ]


class Rotation(TimeStampedModel):
    class PeriodType(models.TextChoices):
        WEEKLY = "weekly", "Weekly"
        MONTHLY = "monthly", "Monthly"
        YEARLY = "yearly", "Yearly"

    user = models.ForeignKey("accounts.User", on_delete=models.CASCADE, related_name="rotations")
    period_type = models.CharField(max_length=20, choices=PeriodType.choices)
    period_start = models.DateField()
    period_end = models.DateField()
    title = models.CharField(max_length=255)
    summary = models.TextField(blank=True)
    top_stitch = models.ForeignKey("stitches.Stitch", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    top_patch = models.ForeignKey("patches.Patch", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    stats = models.JSONField(default=dict, blank=True)
    share_image_url = models.URLField(blank=True)
