from rest_framework import serializers

from apps.moderation.models import ModerationCase, Report


class ModerationCaseListSerializer(serializers.ModelSerializer):
    class Meta:
        model = ModerationCase
        fields = ("id", "target_type", "target_id", "reason", "source", "status", "severity", "created_at", "resolved_at")


class ModerationCaseDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = ModerationCase
        fields = "__all__"


class ModerationCaseWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = ModerationCase
        fields = ("target_type", "target_id", "reason", "source", "status", "severity", "reviewed_by", "resolved_at")


class ReportListSerializer(serializers.ModelSerializer):
    class Meta:
        model = Report
        fields = ("id", "target_type", "target_id", "reason", "description", "created_at")


class ReportDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = Report
        fields = "__all__"


class ReportWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Report
        fields = ("target_type", "target_id", "reason", "description")
