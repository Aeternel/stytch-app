from django.contrib.auth import authenticate
from rest_framework import serializers
from rest_framework_simplejwt.tokens import RefreshToken

from apps.accounts.models import Block, User, UserPrivacySettings, UserSession
from apps.closets.models import Closet


class UserMiniSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ("id", "username", "email", "is_verified")


class UserPrivacySettingsSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserPrivacySettings
        exclude = ("id", "created_at", "updated_at")


class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=8)
    pronouns = serializers.CharField(write_only=True, required=False, allow_blank=True)

    class Meta:
        model = User
        fields = ("id", "username", "email", "phone_number", "password", "first_name", "last_name", "pronouns")

    def create(self, validated_data):
        password = validated_data.pop("password")
        pronouns = validated_data.pop("pronouns", "")
        user = User.objects.create_user(password=password, **validated_data)
        if pronouns:
            Closet.objects.filter(user=user).update(pronouns=pronouns)
        return user


class LoginSerializer(serializers.Serializer):
    username = serializers.CharField()
    password = serializers.CharField(write_only=True)
    device_label = serializers.CharField(required=False, allow_blank=True)

    def validate(self, attrs):
        user = authenticate(username=attrs["username"], password=attrs["password"])
        if not user:
            raise serializers.ValidationError("Invalid credentials.")
        attrs["user"] = user
        return attrs


class RefreshSerializer(serializers.Serializer):
    refresh = serializers.CharField()


class LogoutSerializer(serializers.Serializer):
    refresh = serializers.CharField(required=False)


class MessageSerializer(serializers.Serializer):
    message = serializers.CharField()


class UserSessionListSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserSession
        fields = ("id", "device_label", "ip_address", "is_active", "expires_at", "created_at")


class UserSessionDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserSession
        fields = ("id", "refresh_token_jti", "device_label", "ip_address", "user_agent", "is_active", "expires_at", "created_at", "updated_at")


class UserSessionWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserSession
        fields = ("device_label", "is_active")


class BlockSerializer(serializers.ModelSerializer):
    blocked = UserMiniSerializer(read_only=True)
    blocked_id = serializers.PrimaryKeyRelatedField(queryset=User.objects.all(), write_only=True, source="blocked")

    class Meta:
        model = Block
        fields = ("id", "blocked", "blocked_id", "created_at")


def build_auth_tokens(user):
    refresh = RefreshToken.for_user(user)
    return {
        "access": str(refresh.access_token),
        "refresh": str(refresh),
        "jti": refresh["jti"],
    }
