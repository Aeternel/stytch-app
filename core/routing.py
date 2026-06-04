from rest_framework.routers import DefaultRouter

from apps.accounts.viewsets import AuthViewSet, UserSessionViewSet
from apps.analytics.viewsets import AnalyticsEventViewSet
from apps.closets.viewsets import ClosetViewSet, FollowViewSet, RotationViewSet
from apps.events.viewsets import AdminEventViewSet, EventBadgeViewSet, EventViewSet, UserBadgeViewSet
from apps.feed.viewsets import FeedViewSet
from apps.media_library.viewsets import StitchMediaViewSet
from apps.moderation.viewsets import ModerationCaseViewSet, ReportViewSet
from apps.notifications.viewsets import NotificationViewSet
from apps.patches.viewsets import AdminPatchViewSet, PatchViewSet, StitchPatchViewSet
from apps.racks.viewsets import RackItemViewSet, RackViewSet
from apps.stitches.viewsets import CommentViewSet, DailyDropMarkerViewSet, StitchViewSet

router = DefaultRouter()
router.register(r"auth", AuthViewSet, basename="auth")
router.register(r"sessions", UserSessionViewSet, basename="sessions")
router.register(r"closets", ClosetViewSet, basename="closets")
router.register(r"follows", FollowViewSet, basename="follows")
router.register(r"stitches", StitchViewSet, basename="stitches")
router.register(r"daily-drops", DailyDropMarkerViewSet, basename="daily-drops")
router.register(r"media", StitchMediaViewSet, basename="media")
router.register(r"racks", RackViewSet, basename="racks")
router.register(r"rack-items", RackItemViewSet, basename="rack-items")
router.register(r"patches", PatchViewSet, basename="patches")
router.register(r"stitch-patches", StitchPatchViewSet, basename="stitch-patches")
router.register(r"comments", CommentViewSet, basename="comments")
router.register(r"feed", FeedViewSet, basename="feed")
router.register(r"events", EventViewSet, basename="events")
router.register(r"badges", EventBadgeViewSet, basename="badges")
router.register(r"user-badges", UserBadgeViewSet, basename="user-badges")
router.register(r"notifications", NotificationViewSet, basename="notifications")
router.register(r"reports", ReportViewSet, basename="reports")
router.register(r"moderation-cases", ModerationCaseViewSet, basename="moderation-cases")
router.register(r"analytics-events", AnalyticsEventViewSet, basename="analytics-events")
router.register(r"rotations", RotationViewSet, basename="rotations")
router.register(r"admin/patches", AdminPatchViewSet, basename="admin-patches")
router.register(r"admin/events", AdminEventViewSet, basename="admin-events")

urlpatterns = router.urls
