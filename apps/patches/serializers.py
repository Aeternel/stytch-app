from rest_framework import serializers

from apps.patches.models import Patch, StitchPatch


class PatchListSerializer(serializers.ModelSerializer):
    class Meta:
        model = Patch
        fields = ("id", "name", "slug", "patch_type", "color", "usage_count", "heat_score", "is_featured", "is_official")


class PatchDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = Patch
        fields = "__all__"


class PatchWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Patch
        fields = (
            "name",
            "slug",
            "description",
            "patch_type",
            "icon_url",
            "color",
            "is_featured",
            "is_official",
        )


class StitchPatchListSerializer(serializers.ModelSerializer):
    patch = PatchListSerializer(read_only=True)

    class Meta:
        model = StitchPatch
        fields = ("id", "patch", "created_at")


class StitchPatchDetailSerializer(serializers.ModelSerializer):
    patch = PatchDetailSerializer(read_only=True)

    class Meta:
        model = StitchPatch
        fields = ("id", "stitch", "patch", "added_by", "created_at")


class StitchPatchWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = StitchPatch
        fields = ("stitch", "patch")
