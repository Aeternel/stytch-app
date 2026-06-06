from rest_framework import serializers

from apps.media_library.models import MediaUploadIntent, StitchMedia
from apps.media_library.services import build_public_media_url


class MediaUploadIntentSerializer(serializers.ModelSerializer):
    class Meta:
        model = MediaUploadIntent
        fields = ("id", "file_name", "content_type", "object_key", "upload_url", "status", "expires_at", "metadata", "created_at")


class MediaUploadIntentWriteSerializer(serializers.Serializer):
    file_name = serializers.CharField()
    content_type = serializers.CharField()
    metadata = serializers.JSONField(required=False)


class CompleteUploadSerializer(serializers.Serializer):
    upload_intent_id = serializers.PrimaryKeyRelatedField(queryset=MediaUploadIntent.objects.all(), source="upload_intent")
    width = serializers.IntegerField(required=False, default=0)
    height = serializers.IntegerField(required=False, default=0)


class StitchMediaListSerializer(serializers.ModelSerializer):
    processed_url = serializers.SerializerMethodField()
    thumbnail_url = serializers.SerializerMethodField()

    class Meta:
        model = StitchMedia
        fields = (
            "id",
            "media_type",
            "processed_url",
            "thumbnail_url",
            "width",
            "height",
            "order_index",
            "processing_status",
            "moderation_status",
        )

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


class StitchMediaDetailSerializer(serializers.ModelSerializer):
    upload_intent = MediaUploadIntentSerializer(read_only=True)
    original_url = serializers.SerializerMethodField()
    processed_url = serializers.SerializerMethodField()
    thumbnail_url = serializers.SerializerMethodField()

    class Meta:
        model = StitchMedia
        fields = "__all__"

    def get_original_url(self, obj):
        return build_public_media_url(
            raw_url=obj.original_url,
            object_key=obj.upload_intent.object_key if obj.upload_intent else "",
        )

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


class StitchMediaWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = StitchMedia
        fields = (
            "stitch",
            "media_type",
            "original_url",
            "processed_url",
            "thumbnail_url",
            "blurhash",
            "width",
            "height",
            "duration_seconds",
            "order_index",
            "processing_status",
            "moderation_status",
        )
