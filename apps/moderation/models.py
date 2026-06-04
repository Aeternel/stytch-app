from django.conf import settings
from django.db import models

from apps.common.models import TimeStampedModel


class ModerationCase(TimeStampedModel):
    class TargetType(models.TextChoices):
        STITCH = "stitch", "Stitch"
        COMMENT = "comment", "Comment"
        CLOSET = "closet", "Closet"
        PATCH = "patch", "Patch"
        EVENT_ENTRY = "event_entry", "Event Entry"

    class Source(models.TextChoices):
        SYSTEM = "system", "System"
        USER_REPORT = "user_report", "User Report"
        ADMIN = "admin", "Admin"

    class Status(models.TextChoices):
        OPEN = "open", "Open"
        REVIEWING = "reviewing", "Reviewing"
        RESOLVED = "resolved", "Resolved"
        DISMISSED = "dismissed", "Dismissed"

    class Severity(models.TextChoices):
        LOW = "low", "Low"
        MEDIUM = "medium", "Medium"
        HIGH = "high", "High"
        CRITICAL = "critical", "Critical"

    target_type = models.CharField(max_length=20, choices=TargetType.choices)
    target_id = models.PositiveBigIntegerField()
    reason = models.CharField(max_length=255)
    source = models.CharField(max_length=20, choices=Source.choices, default=Source.SYSTEM)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.OPEN)
    severity = models.CharField(max_length=20, choices=Severity.choices, default=Severity.LOW)
    reviewed_by = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="moderation_reviews")
    resolved_at = models.DateTimeField(null=True, blank=True)


class Report(TimeStampedModel):
    class TargetType(models.TextChoices):
        STITCH = "stitch", "Stitch"
        COMMENT = "comment", "Comment"
        CLOSET = "closet", "Closet"
        PATCH = "patch", "Patch"
        EVENT_ENTRY = "event_entry", "Event Entry"

    class Reason(models.TextChoices):
        NUDITY = "nudity", "Nudity"
        HATE = "hate", "Hate"
        BULLYING = "bullying", "Bullying"
        SPAM = "spam", "Spam"
        IMPERSONATION = "impersonation", "Impersonation"
        SELF_HARM = "self_harm", "Self Harm"
        UNDERAGE = "underage_concern", "Underage Concern"
        OTHER = "other", "Other"

    reporter = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="reports")
    target_type = models.CharField(max_length=20, choices=TargetType.choices)
    target_id = models.PositiveBigIntegerField()
    reason = models.CharField(max_length=30, choices=Reason.choices)
    description = models.TextField(blank=True)
