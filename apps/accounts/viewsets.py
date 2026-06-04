from django.utils import timezone
from rest_framework import permissions, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken

from apps.accounts.models import UserSession
from apps.accounts.serializers import (
    LoginSerializer,
    LogoutSerializer,
    MessageSerializer,
    RefreshSerializer,
    RegisterSerializer,
    UserSessionDetailSerializer,
    UserSessionListSerializer,
    UserSessionWriteSerializer,
    build_auth_tokens,
)
from core.viewsets import BaseModelViewSet


class AuthViewSet(viewsets.GenericViewSet):
    permission_classes = [permissions.AllowAny]
    serializer_class = RegisterSerializer

    def get_serializer_class(self):
        serializer_map = {
            "register": RegisterSerializer,
            "login": LoginSerializer,
            "logout": LogoutSerializer,
            "refresh": RefreshSerializer,
            "verify_email": MessageSerializer,
            "forgot_password": MessageSerializer,
            "reset_password": MessageSerializer,
        }
        return serializer_map.get(self.action, self.serializer_class)

    @action(detail=False, methods=["post"], url_path="register")
    def register(self, request):
        serializer = RegisterSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        tokens = build_auth_tokens(user)
        UserSession.objects.create(
            user=user,
            refresh_token_jti=tokens["jti"],
            device_label=request.data.get("device_label", ""),
            ip_address=request.META.get("REMOTE_ADDR"),
            user_agent=request.META.get("HTTP_USER_AGENT", ""),
            expires_at=timezone.now() + RefreshToken(tokens["refresh"]).lifetime,
        )
        return Response({"user": serializer.data, "tokens": tokens}, status=status.HTTP_201_CREATED)

    @action(detail=False, methods=["post"], url_path="login")
    def login(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.validated_data["user"]
        tokens = build_auth_tokens(user)
        UserSession.objects.create(
            user=user,
            refresh_token_jti=tokens["jti"],
            device_label=serializer.validated_data.get("device_label", ""),
            ip_address=request.META.get("REMOTE_ADDR"),
            user_agent=request.META.get("HTTP_USER_AGENT", ""),
            expires_at=timezone.now() + RefreshToken(tokens["refresh"]).lifetime,
        )
        return Response({"user": RegisterSerializer(user).data, "tokens": tokens})

    @action(detail=False, methods=["post"], url_path="logout", permission_classes=[permissions.IsAuthenticated])
    def logout(self, request):
        serializer = LogoutSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        refresh = serializer.validated_data.get("refresh")
        if refresh:
            token = RefreshToken(refresh)
            token.blacklist()
            UserSession.objects.filter(refresh_token_jti=token["jti"], user=request.user).update(is_active=False)
        return Response({"message": "Logged out successfully."})

    @action(detail=False, methods=["post"], url_path="refresh")
    def refresh(self, request):
        serializer = RefreshSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        refresh = RefreshToken(serializer.validated_data["refresh"])
        return Response({"access": str(refresh.access_token)})

    @action(detail=False, methods=["post"], url_path="verify-email")
    def verify_email(self, request):
        return Response({"message": "Email verification flow can be wired once your provider env values are added."})

    @action(detail=False, methods=["post"], url_path="forgot-password")
    def forgot_password(self, request):
        return Response({"message": "Password reset request accepted."})

    @action(detail=False, methods=["post"], url_path="reset-password")
    def reset_password(self, request):
        return Response({"message": "Password reset flow placeholder ready for provider integration."})


class UserSessionViewSet(BaseModelViewSet):
    permission_classes = [permissions.IsAuthenticated]
    list_serializer_class = UserSessionListSerializer
    detail_serializer_class = UserSessionDetailSerializer
    write_serializer_class = UserSessionWriteSerializer

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False) or not self.request.user.is_authenticated:
            return UserSession.objects.none()
        return UserSession.objects.filter(user=self.request.user)
