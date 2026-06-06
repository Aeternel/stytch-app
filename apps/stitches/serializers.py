from rest_framework import serializers

from apps.closets.models import Closet
from apps.events.models import Event
from apps.media_library.models import StitchMedia
from apps.media_library.services import build_public_media_url
from apps.patches.models import Patch, StitchPatch
from apps.stitches.models import Comment, DailyDropMarker, ShareEvent, Stitch


class ClosetMiniSerializer(serializers.ModelSerializer):
    class Meta:
        model = Closet
        fields = ("id", "username", "display_name", "avatar_url")


class PatchMiniSerializer(serializers.ModelSerializer):
    class Meta:
        model = Patch
        fields = ("id", "name", "slug", "color")


class MediaMiniSerializer(serializers.ModelSerializer):
    processed_url = serializers.SerializerMethodField()
    thumbnail_url = serializers.SerializerMethodField()

    class Meta:
        model = StitchMedia
        fields = ("id", "processed_url", "thumbnail_url", "width", "height", "order_index", "processing_status")

    def get_processed_url(self, obj):
        return build_public_media_url(
            raw_url=obj.processed_url,
            object_key=obj.upload_intent.object_key if obj.upload_intent else "",
        )

    def get_thumbnail_url(self, obj):
        return build_public_media_url(
            raw_url=obj.thumbnail_url,
            object_key=obj.upload_intent.object_key if obj.upload_intent else "",
        )


class EventMiniSerializer(serializers.ModelSerializer):
    class Meta:
        model = Event
        fields = ("id", "title", "slug", "event_type", "status", "starts_at", "ends_at")


class StitchListSerializer(serializers.ModelSerializer):
    closet = serializers.SerializerMethodField()
    media = MediaMiniSerializer(many=True, read_only=True)
    patches = serializers.SerializerMethodField()
    viewer_state = serializers.SerializerMethodField()
    counts = serializers.SerializerMethodField()
    event_preview = EventMiniSerializer(source="event", read_only=True)

    class Meta:
        model = Stitch
        fields = (
            "id",
            "caption",
            "status",
            "visibility",
            "closet",
            "media",
            "patches",
            "counts",
            "viewer_state",
            "event_preview",
            "posted_at",
            "created_at",
            "updated_at",
        )

    def get_closet(self, obj):
        return ClosetMiniSerializer(obj.user.closet).data

    def get_patches(self, obj):
        return PatchMiniSerializer([link.patch for link in obj.stitch_patches.all()], many=True).data

    def get_counts(self, obj):
        return {
            "likes": obj.like_count,
            "saves": obj.save_count,
            "comments": obj.comment_count,
            "shares": obj.share_count,
            "views": obj.view_count,
        }

    def get_viewer_state(self, obj):
        request = self.context.get("request")
        if not request or not request.user.is_authenticated:
            return {
                "has_liked": False,
                "has_saved": False,
                "is_following_author": False,
                "can_edit": False,
                "can_delete": False,
                "can_enter_event": bool(obj.event_id),
                "has_voted": False,
            }
        user = request.user
        return {
            "has_liked": obj.likes.filter(user=user).exists(),
            "has_saved": obj.rack_items.filter(user=user).exists(),
            "is_following_author": obj.user.follower_links.filter(follower=user, status="active").exists(),
            "can_edit": obj.user_id == user.id,
            "can_delete": obj.user_id == user.id,
            "can_enter_event": bool(obj.event_id),
            "has_voted": obj.event_entries.filter(event__votes__voter=user).exists(),
        }


class StitchDetailSerializer(StitchListSerializer):
    primary_media = MediaMiniSerializer(read_only=True)

    class Meta(StitchListSerializer.Meta):
        fields = StitchListSerializer.Meta.fields + ("primary_media", "heat_score", "ranking_score", "deleted_at")


class StitchWriteSerializer(serializers.ModelSerializer):
    media_ids = serializers.PrimaryKeyRelatedField(queryset=StitchMedia.objects.all(), many=True, write_only=True, required=False)
    patch_ids = serializers.PrimaryKeyRelatedField(queryset=Patch.objects.all(), many=True, write_only=True, required=False)

    class Meta:
        model = Stitch
        fields = ("caption", "visibility", "status", "primary_media", "event", "is_daily_drop", "media_ids", "patch_ids")


class DailyDropMarkerListSerializer(serializers.ModelSerializer):
    class Meta:
        model = DailyDropMarker
        fields = ("id", "stitch", "date", "timezone", "created_at")


class DailyDropMarkerDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = DailyDropMarker
        fields = "__all__"


class DailyDropMarkerWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = DailyDropMarker
        fields = ("stitch", "date", "timezone")


class CommentListSerializer(serializers.ModelSerializer):
    user = ClosetMiniSerializer(source="user.closet", read_only=True)

    class Meta:
        model = Comment
        fields = ("id", "stitch", "user", "body", "status", "like_count", "created_at", "updated_at")


class CommentDetailSerializer(CommentListSerializer):
    class Meta(CommentListSerializer.Meta):
        fields = CommentListSerializer.Meta.fields + ("deleted_at",)


class CommentWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Comment
        fields = ("stitch", "body", "parent_comment")


class ShareEventWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = ShareEvent
        fields = ("platform", "share_target")
