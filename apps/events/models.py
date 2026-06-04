from django.conf import settings
from django.db import models

from apps.common.models import TimeStampedModel


class Event(TimeStampedModel):
    class EventType(models.TextChoices):
        WEEKLY_RUNWAY = "weekly_runway", "Weekly Runway"
        MONTHLY_RED_CARPET = "monthly_red_carpet", "Monthly Red Carpet"
        YEARLY_MET_GALA = "yearly_met_gala", "Yearly Met Gala"
        PATCH_CHALLENGE = "patch_challenge", "Patch Challenge"
        CAMPUS_CHALLENGE = "campus_challenge", "Campus Challenge"
        CITY_CHALLENGE = "city_challenge", "City Challenge"
        BRAND_CHALLENGE = "brand_challenge", "Brand Challenge"
        INVITE_ONLY = "invite_only", "Invite Only"
        FLASH_EVENT = "flash_event", "Flash Event"
        FESTIVAL_EVENT = "festival_event", "Festival Event"
        CUSTOM = "custom", "Custom"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        SCHEDULED = "scheduled", "Scheduled"
        ACCEPTING_SUBMISSIONS = "accepting_submissions", "Accepting Submissions"
        VOTING = "voting", "Voting"
        JUDGING = "judging", "Judging"
        COMPLETED = "completed", "Completed"
        ARCHIVED = "archived", "Archived"
        CANCELLED = "cancelled", "Cancelled"

    class Visibility(models.TextChoices):
        PUBLIC = "public", "Public"
        FOLLOWERS_ONLY = "followers_only", "Followers Only"
        CAMPUS_ONLY = "campus_only", "Campus Only"
        CITY_ONLY = "city_only", "City Only"
        INVITE_ONLY = "invite_only", "Invite Only"
        PRIVATE = "private", "Private"

    title = models.CharField(max_length=255)
    slug = models.SlugField(unique=True, max_length=255)
    description = models.TextField(blank=True)
    event_type = models.CharField(max_length=30, choices=EventType.choices, default=EventType.WEEKLY_RUNWAY)
    status = models.CharField(max_length=30, choices=Status.choices, default=Status.DRAFT)
    visibility = models.CharField(max_length=30, choices=Visibility.choices, default=Visibility.PUBLIC)
    cover_image_url = models.URLField(blank=True)
    theme_patch = models.ForeignKey("patches.Patch", null=True, blank=True, on_delete=models.SET_NULL, related_name="themed_events")
    starts_at = models.DateTimeField()
    ends_at = models.DateTimeField()
    submission_starts_at = models.DateTimeField(null=True, blank=True)
    submission_ends_at = models.DateTimeField(null=True, blank=True)
    voting_starts_at = models.DateTimeField(null=True, blank=True)
    voting_ends_at = models.DateTimeField(null=True, blank=True)
    result_published_at = models.DateTimeField(null=True, blank=True)
    timezone = models.CharField(max_length=64, default="UTC")
    rules = models.JSONField(default=dict, blank=True)
    eligibility_config = models.JSONField(default=dict, blank=True)
    scoring_config = models.JSONField(default=dict, blank=True)
    reward_config = models.JSONField(default=dict, blank=True)
    display_config = models.JSONField(default=dict, blank=True)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="created_events")

    class Meta:
        ordering = ["-starts_at"]
        indexes = [
            models.Index(fields=["slug"]),
            models.Index(fields=["status"]),
            models.Index(fields=["starts_at"]),
            models.Index(fields=["event_type"]),
        ]


class EventEntry(TimeStampedModel):
    class Status(models.TextChoices):
        SUBMITTED = "submitted", "Submitted"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"
        WITHDRAWN = "withdrawn", "Withdrawn"
        FINALIST = "finalist", "Finalist"
        WINNER = "winner", "Winner"
        DISQUALIFIED = "disqualified", "Disqualified"

    event = models.ForeignKey("events.Event", on_delete=models.CASCADE, related_name="entries")
    stitch = models.ForeignKey("stitches.Stitch", on_delete=models.CASCADE, related_name="event_entries")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="event_entries")
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.SUBMITTED)
    rank = models.PositiveIntegerField(null=True, blank=True)
    score = models.DecimalField(max_digits=12, decimal_places=4, default=0)
    vote_count = models.PositiveIntegerField(default=0)
    judge_score = models.DecimalField(max_digits=12, decimal_places=4, default=0)
    like_score = models.DecimalField(max_digits=12, decimal_places=4, default=0)
    save_score = models.DecimalField(max_digits=12, decimal_places=4, default=0)
    share_score = models.DecimalField(max_digits=12, decimal_places=4, default=0)
    view_score = models.DecimalField(max_digits=12, decimal_places=4, default=0)
    final_score = models.DecimalField(max_digits=12, decimal_places=4, default=0)
    submitted_at = models.DateTimeField(auto_now_add=True)
    reviewed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["event", "user"], name="unique_event_entry_per_user"),
        ]
        indexes = [
            models.Index(fields=["event", "user"]),
            models.Index(fields=["event", "score"]),
            models.Index(fields=["event", "rank"]),
            models.Index(fields=["stitch"]),
        ]


class EventVote(TimeStampedModel):
    class VoteType(models.TextChoices):
        VOTE = "vote", "Vote"
        SUPER_VOTE = "super_vote", "Super Vote"
        JUDGE_VOTE = "judge_vote", "Judge Vote"

    event = models.ForeignKey("events.Event", on_delete=models.CASCADE, related_name="votes")
    event_entry = models.ForeignKey("events.EventEntry", on_delete=models.CASCADE, related_name="votes")
    voter = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="event_votes")
    vote_type = models.CharField(max_length=20, choices=VoteType.choices, default=VoteType.VOTE)
    weight = models.DecimalField(max_digits=8, decimal_places=2, default=1)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["event", "event_entry", "voter"], name="unique_vote_per_entry"),
        ]


class EventBadge(TimeStampedModel):
    class BadgeType(models.TextChoices):
        PARTICIPANT = "participant", "Participant"
        FINALIST = "finalist", "Finalist"
        WINNER = "winner", "Winner"
        TOP_10 = "top_10", "Top 10"
        EDITOR_PICK = "editor_pick", "Editor Pick"
        CROWD_FAVORITE = "crowd_favorite", "Crowd Favorite"
        BEST_PATCH = "best_patch", "Best Patch"
        BEST_ROTATION = "best_rotation", "Best Rotation"
        MET_GALA_INVITEE = "met_gala_invitee", "Met Gala Invitee"

    class Rarity(models.TextChoices):
        COMMON = "common", "Common"
        RARE = "rare", "Rare"
        EPIC = "epic", "Epic"
        LEGENDARY = "legendary", "Legendary"

    name = models.CharField(max_length=120)
    slug = models.SlugField(unique=True)
    description = models.TextField(blank=True)
    badge_type = models.CharField(max_length=30, choices=BadgeType.choices)
    icon_url = models.URLField(blank=True)
    rarity = models.CharField(max_length=20, choices=Rarity.choices, default=Rarity.COMMON)


class UserBadge(TimeStampedModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="badges")
    badge = models.ForeignKey("events.EventBadge", on_delete=models.CASCADE, related_name="user_badges")
    event = models.ForeignKey("events.Event", null=True, blank=True, on_delete=models.SET_NULL, related_name="awarded_badges")
    awarded_for_stitch = models.ForeignKey("stitches.Stitch", null=True, blank=True, on_delete=models.SET_NULL, related_name="awarded_badges")
    awarded_at = models.DateTimeField(auto_now_add=True)
