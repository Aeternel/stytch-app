from rest_framework import serializers

from apps.accounts.serializers import UserMiniSerializer
from apps.closets.models import Closet, Follow, Rotation


class ClosetListSerializer(serializers.ModelSerializer):
    user = UserMiniSerializer(read_only=True)

    class Meta:
        model = Closet
        fields = (
            "id",
            "username",
            "display_name",
            "pronouns",
            "bio",
            "avatar_url",
            "location_label",
            "style_score",
            "total_drops",
            "follower_count",
            "following_count",
            "is_private",
            "user",
        )


class ClosetDetailSerializer(ClosetListSerializer):
    class Meta(ClosetListSerializer.Meta):
        fields = ClosetListSerializer.Meta.fields + (
            "banner_url",
            "total_likes_received",
            "total_saves_received",
            "total_views_received",
            "hide_saved_racks",
            "hide_event_history",
            "created_at",
            "updated_at",
        )


class ClosetWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Closet
        fields = (
            "display_name",
            "pronouns",
            "bio",
            "avatar_url",
            "banner_url",
            "location_label",
            "is_private",
            "hide_saved_racks",
            "hide_event_history",
        )


class FollowListSerializer(serializers.ModelSerializer):
    follower = UserMiniSerializer(read_only=True)
    following = UserMiniSerializer(read_only=True)

    class Meta:
        model = Follow
        fields = ("id", "follower", "following", "status", "created_at")


class FollowDetailSerializer(FollowListSerializer):
    class Meta(FollowListSerializer.Meta):
        fields = FollowListSerializer.Meta.fields


class FollowWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Follow
        fields = ("status",)


class RotationListSerializer(serializers.ModelSerializer):
    class Meta:
        model = Rotation
        fields = ("id", "period_type", "period_start", "period_end", "title", "share_image_url", "created_at")


class RotationDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = Rotation
        fields = "__all__"


class RotationWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Rotation
        exclude = ("user",)
