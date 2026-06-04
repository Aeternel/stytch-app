from rest_framework import serializers

from apps.racks.models import Rack, RackItem


class RackItemPreviewSerializer(serializers.ModelSerializer):
    stitch_caption = serializers.CharField(source="stitch.caption", read_only=True)
    stitch_id = serializers.IntegerField(source="stitch.id", read_only=True)

    class Meta:
        model = RackItem
        fields = ("id", "stitch_id", "stitch_caption", "note", "created_at")


class RackListSerializer(serializers.ModelSerializer):
    class Meta:
        model = Rack
        fields = ("id", "name", "slug", "description", "visibility", "stitch_count", "updated_at")


class RackDetailSerializer(serializers.ModelSerializer):
    items = RackItemPreviewSerializer(many=True, read_only=True)

    class Meta:
        model = Rack
        fields = "__all__"


class RackWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Rack
        fields = ("name", "slug", "description", "cover_stitch", "visibility")


class RackItemListSerializer(RackItemPreviewSerializer):
    class Meta(RackItemPreviewSerializer.Meta):
        fields = RackItemPreviewSerializer.Meta.fields


class RackItemDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = RackItem
        fields = "__all__"


class RackItemWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = RackItem
        fields = ("rack", "stitch", "note")
