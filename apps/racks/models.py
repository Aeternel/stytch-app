from django.conf import settings
from django.db import models

from apps.common.models import TimeStampedModel


class Rack(TimeStampedModel):
    class Visibility(models.TextChoices):
        PRIVATE = "private", "Private"
        PUBLIC = "public", "Public"
        FOLLOWERS_ONLY = "followers_only", "Followers Only"

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="racks")
    name = models.CharField(max_length=120)
    slug = models.SlugField(max_length=160)
    description = models.TextField(blank=True)
    cover_stitch = models.ForeignKey("stitches.Stitch", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    visibility = models.CharField(max_length=20, choices=Visibility.choices, default=Visibility.PRIVATE)
    stitch_count = models.PositiveIntegerField(default=0)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["user", "slug"], name="unique_rack_slug_per_user"),
        ]
        ordering = ["-updated_at"]


class RackItem(TimeStampedModel):
    rack = models.ForeignKey("racks.Rack", on_delete=models.CASCADE, related_name="items")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="rack_items")
    stitch = models.ForeignKey("stitches.Stitch", on_delete=models.CASCADE, related_name="rack_items")
    note = models.CharField(max_length=255, blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["rack", "stitch"], name="unique_rack_stitch"),
        ]
        indexes = [
            models.Index(fields=["user"]),
            models.Index(fields=["stitch"]),
        ]
