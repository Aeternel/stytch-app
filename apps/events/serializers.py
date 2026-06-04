from rest_framework import serializers

from apps.events.models import Event, EventBadge, EventEntry, EventVote, UserBadge


class EventListSerializer(serializers.ModelSerializer):
    class Meta:
        model = Event
        fields = ("id", "title", "slug", "event_type", "status", "visibility", "starts_at", "ends_at", "cover_image_url")


class EventDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = Event
        fields = "__all__"


class EventWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Event
        exclude = ("created_by",)


class EventEntryListSerializer(serializers.ModelSerializer):
    class Meta:
        model = EventEntry
        fields = ("id", "event", "stitch", "user", "status", "rank", "score", "vote_count", "final_score", "submitted_at")


class EventEntryDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = EventEntry
        fields = "__all__"


class EventEntryWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = EventEntry
        fields = ("stitch",)


class EventVoteWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = EventVote
        fields = ("vote_type", "weight")


class EventBadgeListSerializer(serializers.ModelSerializer):
    class Meta:
        model = EventBadge
        fields = ("id", "name", "slug", "badge_type", "rarity", "icon_url")


class EventBadgeDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = EventBadge
        fields = "__all__"


class EventBadgeWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = EventBadge
        fields = ("name", "slug", "description", "badge_type", "icon_url", "rarity")


class UserBadgeListSerializer(serializers.ModelSerializer):
    badge = EventBadgeListSerializer(read_only=True)

    class Meta:
        model = UserBadge
        fields = ("id", "badge", "event", "awarded_for_stitch", "awarded_at")


class UserBadgeDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserBadge
        fields = "__all__"


class UserBadgeWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserBadge
        fields = ("user", "badge", "event", "awarded_for_stitch")
