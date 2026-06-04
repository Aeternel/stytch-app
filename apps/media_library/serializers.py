from rest_framework import serializers

from apps.media_library.models import MediaUploadIntent, StitchMedia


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


class StitchMediaDetailSerializer(serializers.ModelSerializer):
    upload_intent = MediaUploadIntentSerializer(read_only=True)

    class Meta:
        model = StitchMedia
        fields = "__all__"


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
