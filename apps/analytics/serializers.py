from rest_framework import serializers

from apps.analytics.models import AnalyticsEvent


class AnalyticsEventListSerializer(serializers.ModelSerializer):
    class Meta:
        model = AnalyticsEvent
        fields = ("id", "event_name", "target_type", "target_id", "metadata", "created_at")


class AnalyticsEventDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = AnalyticsEvent
        fields = "__all__"


class AnalyticsEventWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = AnalyticsEvent
        fields = ("session_id", "event_name", "target_type", "target_id", "metadata")
