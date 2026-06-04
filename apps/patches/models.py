from django.conf import settings
from django.db import models

from apps.common.models import TimeStampedModel


class Patch(TimeStampedModel):
    class PatchType(models.TextChoices):
        STYLE = "style", "Style"
        MOOD = "mood", "Mood"
        OCCASION = "occasion", "Occasion"
        COLOR = "color", "Color"
        BRAND = "brand", "Brand"
        WEATHER = "weather", "Weather"
        EVENT = "event", "Event"
        CAMPUS = "campus", "Campus"
        CITY = "city", "City"
        CUSTOM = "custom", "Custom"

    name = models.CharField(max_length=80, unique=True)
    slug = models.SlugField(unique=True, max_length=100)
    description = models.TextField(blank=True)
    patch_type = models.CharField(max_length=20, choices=PatchType.choices, default=PatchType.CUSTOM)
    icon_url = models.URLField(blank=True)
    color = models.CharField(max_length=20, blank=True)
    usage_count = models.PositiveIntegerField(default=0)
    heat_score = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    is_featured = models.BooleanField(default=False)
    is_official = models.BooleanField(default=False)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="created_patches")

    class Meta:
        ordering = ["-heat_score", "name"]
        indexes = [
            models.Index(fields=["slug"]),
            models.Index(fields=["heat_score"]),
            models.Index(fields=["usage_count"]),
        ]


class StitchPatch(TimeStampedModel):
    stitch = models.ForeignKey("stitches.Stitch", on_delete=models.CASCADE, related_name="stitch_patches")
    patch = models.ForeignKey("patches.Patch", on_delete=models.CASCADE, related_name="stitch_patches")
    added_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="added_stitch_patches")

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["stitch", "patch"], name="unique_stitch_patch"),
        ]
        indexes = [
            models.Index(fields=["patch"]),
        ]
