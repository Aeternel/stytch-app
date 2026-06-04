from rest_framework import permissions
from rest_framework.decorators import action
from rest_framework.response import Response

from apps.notifications.models import Notification
from apps.notifications.serializers import NotificationDetailSerializer, NotificationListSerializer, NotificationWriteSerializer
from core.viewsets import BaseModelViewSet


class NotificationViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = NotificationListSerializer
    detail_serializer_class = NotificationDetailSerializer
    write_serializer_class = NotificationWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return Notification.objects.none()
        return Notification.objects.filter(receiver=self.request.user).select_related("actor", "stitch", "event", "patch")

    @action(detail=True, methods=["post"], url_path="read")
    def read(self, request, pk=None):
        notification = self.get_object()
        notification.is_read = True
        notification.save(update_fields=["is_read", "updated_at"])
        return Response(NotificationDetailSerializer(notification).data)

    @action(detail=False, methods=["post"], url_path="read-all")
    def read_all(self, request):
        self.get_queryset().update(is_read=True)
        return Response({"read_all": True})
