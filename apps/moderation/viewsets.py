from rest_framework import permissions

from apps.moderation.models import ModerationCase, Report
from apps.moderation.serializers import (
    ModerationCaseDetailSerializer,
    ModerationCaseListSerializer,
    ModerationCaseWriteSerializer,
    ReportDetailSerializer,
    ReportListSerializer,
    ReportWriteSerializer,
)
from core.viewsets import BaseModelViewSet


class ModerationCaseViewSet(BaseModelViewSet):
    queryset = ModerationCase.objects.select_related("reviewed_by")
    permission_classes = [permissions.IsAdminUser]
    list_serializer_class = ModerationCaseListSerializer
    detail_serializer_class = ModerationCaseDetailSerializer
    write_serializer_class = ModerationCaseWriteSerializer


class ReportViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = ReportListSerializer
    detail_serializer_class = ReportDetailSerializer
    write_serializer_class = ReportWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return Report.objects.none()
        queryset = Report.objects.all()
        if self.request.user.is_staff:
            return queryset
        return queryset.filter(reporter=self.request.user)

    def perform_create(self, serializer):
        serializer.save(reporter=self.request.user)
