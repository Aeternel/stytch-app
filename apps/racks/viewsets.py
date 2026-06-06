from django.db.models import F
from rest_framework import permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response

from apps.racks.models import Rack, RackItem
from apps.racks.serializers import (
    RackDetailSerializer,
    RackItemDetailSerializer,
    RackItemListSerializer,
    RackItemWriteSerializer,
    RackListSerializer,
    RackWriteSerializer,
)
from core.viewsets import BaseModelViewSet


class RackViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = RackListSerializer
    detail_serializer_class = RackDetailSerializer
    write_serializer_class = RackWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return Rack.objects.none()
        return Rack.objects.filter(user=self.request.user).prefetch_related(
            "items__stitch__media",
            "items__stitch__primary_media",
            "items__stitch__primary_media__upload_intent",
            "items__stitch__media__upload_intent",
        )

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)

    @action(detail=True, methods=["get", "post"], url_path="items")
    def items(self, request, pk=None):
        rack = self.get_object()
        if request.method == "POST":
            serializer = RackItemWriteSerializer(data={**request.data, "rack": rack.id})
            serializer.is_valid(raise_exception=True)
            item, created = RackItem.objects.get_or_create(
                rack=rack,
                stitch=serializer.validated_data["stitch"],
                defaults={"user": request.user, "note": serializer.validated_data.get("note", "")},
            )
            if created:
                Rack.objects.filter(id=rack.id).update(stitch_count=F("stitch_count") + 1)
                from apps.stitches.models import Stitch

                Stitch.objects.filter(id=item.stitch_id).update(save_count=F("save_count") + 1)
            return Response(RackItemDetailSerializer(item).data, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)
        queryset = rack.items.select_related("stitch").prefetch_related("stitch__media")
        page = self.paginate_queryset(queryset)
        serializer = RackItemListSerializer(page, many=True)
        return self.get_paginated_response(serializer.data)

    @action(detail=True, methods=["delete"], url_path=r"items/(?P<stitch_id>[^/.]+)")
    def remove_item(self, request, pk=None, stitch_id=None):
        rack = self.get_object()
        deleted, _ = RackItem.objects.filter(rack=rack, stitch_id=stitch_id).delete()
        if deleted:
            Rack.objects.filter(id=rack.id).update(stitch_count=F("stitch_count") - 1)
            from apps.stitches.models import Stitch

            Stitch.objects.filter(id=stitch_id).update(save_count=F("save_count") - 1)
        return Response(status=status.HTTP_204_NO_CONTENT)


class RackItemViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = RackItemListSerializer
    detail_serializer_class = RackItemDetailSerializer
    write_serializer_class = RackItemWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return RackItem.objects.none()
        return RackItem.objects.filter(user=self.request.user).select_related("rack", "stitch")

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)
