from django.utils.text import slugify
from rest_framework import serializers

from apps.racks.models import Rack, RackItem
from apps.media_library.services import build_public_media_url


class RackItemPreviewSerializer(serializers.ModelSerializer):
    stitch_caption = serializers.CharField(source="stitch.caption", read_only=True)
    stitch_id = serializers.IntegerField(source="stitch.id", read_only=True)
    stitch_view_count = serializers.IntegerField(source="stitch.view_count", read_only=True)
    stitch_thumbnail_url = serializers.SerializerMethodField()

    class Meta:
        model = RackItem
        fields = (
            "id",
            "stitch_id",
            "stitch_caption",
            "stitch_view_count",
            "stitch_thumbnail_url",
            "note",
            "created_at",
        )

    def get_stitch_thumbnail_url(self, obj):
        media = obj.stitch.media.first() or obj.stitch.primary_media
        if not media:
            return ""
        return build_public_media_url(
            raw_url=media.thumbnail_url or media.processed_url,
            object_key=media.upload_intent.object_key if media.upload_intent else "",
        )


class RackListSerializer(serializers.ModelSerializer):
    items = serializers.SerializerMethodField()

    class Meta:
        model = Rack
        fields = (
            "id",
            "name",
            "slug",
            "description",
            "visibility",
            "stitch_count",
            "items",
            "updated_at",
        )

    def get_items(self, obj):
        items = obj.items.all()[:6]
        return RackItemPreviewSerializer(items, many=True).data


class RackDetailSerializer(serializers.ModelSerializer):
    items = RackItemPreviewSerializer(many=True, read_only=True)

    class Meta:
        model = Rack
        fields = "__all__"


class RackWriteSerializer(serializers.ModelSerializer):
    slug = serializers.SlugField(required=False, allow_blank=True)

    class Meta:
        model = Rack
        fields = ("name", "slug", "description", "cover_stitch", "visibility")

    def validate(self, attrs):
        attrs = super().validate(attrs)
        request = self.context.get("request")
        user = getattr(request, "user", None)
        name = attrs.get("name") or getattr(self.instance, "name", "")
        raw_slug = attrs.get("slug") or name
        base_slug = slugify(raw_slug)[:140] or "collection"
        candidate = base_slug

        if user and user.is_authenticated:
            queryset = Rack.objects.filter(user=user)
            if self.instance:
                queryset = queryset.exclude(id=self.instance.id)
            suffix = 2
            while queryset.filter(slug=candidate).exists():
                candidate = f"{base_slug[:130]}-{suffix}"
                suffix += 1

        attrs["slug"] = candidate
        return attrs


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
