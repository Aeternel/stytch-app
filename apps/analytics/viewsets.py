from rest_framework import permissions

from apps.analytics.models import AnalyticsEvent
from apps.analytics.serializers import AnalyticsEventDetailSerializer, AnalyticsEventListSerializer, AnalyticsEventWriteSerializer
from core.viewsets import BaseModelViewSet


class AnalyticsEventViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]
    list_serializer_class = AnalyticsEventListSerializer
    detail_serializer_class = AnalyticsEventDetailSerializer
    write_serializer_class = AnalyticsEventWriteSerializer

    def get_queryset(self):
        if self.request.user.is_authenticated:
            return AnalyticsEvent.objects.filter(user=self.request.user)
        return AnalyticsEvent.objects.none()

    def perform_create(self, serializer):
        serializer.save(user=self.request.user if self.request.user.is_authenticated else None)
