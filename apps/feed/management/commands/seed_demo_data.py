from datetime import timedelta
from decimal import Decimal

from django.core.management.base import BaseCommand
from django.db import transaction
from django.db.models import Sum
from django.utils import timezone

from apps.accounts.models import User
from apps.closets.models import Closet, Follow
from apps.events.models import Event
from apps.media_library.models import StitchMedia
from apps.patches.models import Patch, StitchPatch
from apps.stitches.models import Stitch


DEMO_PASSWORD = "demo12345"

PATCH_DEFINITIONS = [
    {
        "name": "Streetcore",
        "slug": "streetcore",
        "patch_type": Patch.PatchType.STYLE,
        "description": "Boxy fits, sneakers, and clean layering.",
        "color": "#F0C24F",
    },
    {
        "name": "Monochrome",
        "slug": "monochrome",
        "patch_type": Patch.PatchType.COLOR,
        "description": "Black, white, and tonal looks.",
        "color": "#EAEAEA",
    },
    {
        "name": "After Dark",
        "slug": "after-dark",
        "patch_type": Patch.PatchType.MOOD,
        "description": "Night-out textures and low-light energy.",
        "color": "#9E9E9E",
    },
    {
        "name": "Clean Girl",
        "slug": "clean-girl",
        "patch_type": Patch.PatchType.STYLE,
        "description": "Sharp basics with an easy finish.",
        "color": "#E6D6C4",
    },
    {
        "name": "Campus",
        "slug": "campus",
        "patch_type": Patch.PatchType.CAMPUS,
        "description": "Day-to-day college rotation.",
        "color": "#7BA8FF",
    },
    {
        "name": "Minimal",
        "slug": "minimal",
        "patch_type": Patch.PatchType.STYLE,
        "description": "Quiet pieces and calm silhouettes.",
        "color": "#CFCFCF",
    },
    {
        "name": "Utility",
        "slug": "utility",
        "patch_type": Patch.PatchType.STYLE,
        "description": "Cargo, hardware, and workwear details.",
        "color": "#9AA57D",
    },
    {
        "name": "Weekend",
        "slug": "weekend",
        "patch_type": Patch.PatchType.OCCASION,
        "description": "Easy looks for slower days.",
        "color": "#F4A261",
    },
]

USER_DEFINITIONS = [
    {
        "username": "demo_viewer",
        "email": "demo_viewer@stytch.local",
        "display_name": "Demo Viewer",
        "bio": "Use this account to preview the app with ready-made feed data.",
        "location_label": "Mumbai",
        "avatar_url": "https://i.pravatar.cc/300?img=12",
    },
    {
        "username": "aeonfit",
        "email": "aeonfit@stytch.local",
        "display_name": "Aeron Vale",
        "bio": "Monochrome layers, quiet flex, and camera-roll mirrors.",
        "location_label": "Bengaluru",
        "avatar_url": "https://i.pravatar.cc/300?img=18",
    },
    {
        "username": "nixlane",
        "email": "nixlane@stytch.local",
        "display_name": "Nix Lane",
        "bio": "Tailored basics, gold details, and shoes that do the talking.",
        "location_label": "Delhi",
        "avatar_url": "https://i.pravatar.cc/300?img=32",
    },
    {
        "username": "solthread",
        "email": "solthread@stytch.local",
        "display_name": "Sol Thread",
        "bio": "Warm neutrals, clean lines, and weekend uniforms.",
        "location_label": "Pune",
        "avatar_url": "https://i.pravatar.cc/300?img=40",
    },
    {
        "username": "kaiaframe",
        "email": "kaiaframe@stytch.local",
        "display_name": "Kaia Frame",
        "bio": "Streetwear cuts, flash photos, and late-night textures.",
        "location_label": "Hyderabad",
        "avatar_url": "https://i.pravatar.cc/300?img=47",
    },
    {
        "username": "moro.studio",
        "email": "moro.studio@stytch.local",
        "display_name": "Moro Studio",
        "bio": "Daily drop experiments from a tiny black-room setup.",
        "location_label": "Chennai",
        "avatar_url": "https://i.pravatar.cc/300?img=56",
    },
]

IMAGE_BASE = "https://picsum.photos"

STITCH_DEFINITIONS = [
    {
        "username": "aeonfit",
        "caption": "Late shift layers with a washed tee, a soft blazer, and the same beat-up sneakers I keep pretending I will replace.",
        "image_seed": "stytch-look-01",
        "patches": ["streetcore", "monochrome", "after-dark"],
        "like_count": 182,
        "save_count": 41,
        "comment_count": 16,
        "share_count": 9,
        "view_count": 1542,
        "heat_score": "98.50",
        "ranking_score": "112.20",
        "hours_ago": 2,
        "is_daily_drop": True,
        "event_slug": "midnight-runway",
    },
    {
        "username": "nixlane",
        "caption": "White shirt, black denim, small gold chain. Nothing loud, just a look that keeps working.",
        "image_seed": "stytch-look-02",
        "patches": ["minimal", "monochrome"],
        "like_count": 96,
        "save_count": 27,
        "comment_count": 8,
        "share_count": 3,
        "view_count": 932,
        "heat_score": "76.10",
        "ranking_score": "87.90",
        "hours_ago": 5,
        "is_daily_drop": False,
    },
    {
        "username": "solthread",
        "caption": "Pulled this together for class and somehow it still held up for dinner after. Soft knit, easy trousers, clean white pair.",
        "image_seed": "stytch-look-03",
        "patches": ["clean-girl", "campus", "weekend"],
        "like_count": 121,
        "save_count": 35,
        "comment_count": 11,
        "share_count": 5,
        "view_count": 1104,
        "heat_score": "83.40",
        "ranking_score": "95.25",
        "hours_ago": 8,
        "is_daily_drop": True,
    },
    {
        "username": "kaiaframe",
        "caption": "Cargo skirt, cropped jacket, low flash, no notes.",
        "image_seed": "stytch-look-04",
        "patches": ["utility", "after-dark", "streetcore"],
        "like_count": 207,
        "save_count": 63,
        "comment_count": 19,
        "share_count": 14,
        "view_count": 1890,
        "heat_score": "115.90",
        "ranking_score": "129.70",
        "hours_ago": 11,
        "is_daily_drop": False,
        "event_slug": "midnight-runway",
    },
    {
        "username": "moro.studio",
        "caption": "Testing a sharper silhouette this week. Boxy black overshirt, cropped pants, and just enough shine on the belt.",
        "image_seed": "stytch-look-05",
        "patches": ["minimal", "utility"],
        "like_count": 88,
        "save_count": 21,
        "comment_count": 7,
        "share_count": 2,
        "view_count": 745,
        "heat_score": "69.75",
        "ranking_score": "78.35",
        "hours_ago": 16,
        "is_daily_drop": False,
    },
    {
        "username": "aeonfit",
        "caption": "A cleaner take for daylight. Same palette, less noise, better shoes.",
        "image_seed": "stytch-look-06",
        "patches": ["minimal", "monochrome"],
        "like_count": 72,
        "save_count": 18,
        "comment_count": 4,
        "share_count": 2,
        "view_count": 632,
        "heat_score": "61.10",
        "ranking_score": "70.55",
        "hours_ago": 22,
        "is_daily_drop": False,
    },
    {
        "username": "nixlane",
        "caption": "Trying a softer weekend look with washed denim, loose stripes, and shoes that stay out of the way.",
        "image_seed": "stytch-look-07",
        "patches": ["weekend", "clean-girl"],
        "like_count": 103,
        "save_count": 29,
        "comment_count": 9,
        "share_count": 4,
        "view_count": 980,
        "heat_score": "79.80",
        "ranking_score": "88.60",
        "hours_ago": 28,
        "is_daily_drop": False,
    },
    {
        "username": "kaiaframe",
        "caption": "Mesh layer under a crisp shirt and a lot of confidence from the camera timer.",
        "image_seed": "stytch-look-08",
        "patches": ["after-dark", "campus"],
        "like_count": 146,
        "save_count": 37,
        "comment_count": 12,
        "share_count": 7,
        "view_count": 1248,
        "heat_score": "91.20",
        "ranking_score": "103.10",
        "hours_ago": 34,
        "is_daily_drop": False,
    },
]


class Command(BaseCommand):
    help = "Seed demo closets, media, and stitches for the explore feed."

    def handle(self, *args, **options):
        with transaction.atomic():
            patches = self._seed_patches()
            users = self._seed_users()
            event = self._seed_event(users["demo_viewer"], patches["after-dark"])
            stitches_created = self._seed_stitches(users, patches, event)
            self._seed_follows(users)
            self._refresh_closet_stats(users)

        self.stdout.write(
            self.style.SUCCESS(
                f"Seeded demo feed data successfully. Upserted {stitches_created} stitches."
            )
        )
        self.stdout.write(
            self.style.WARNING(
                f"Demo login: username='demo_viewer' password='{DEMO_PASSWORD}'"
            )
        )

    def _seed_patches(self):
        patches = {}
        for definition in PATCH_DEFINITIONS:
            patch, _ = Patch.objects.update_or_create(
                slug=definition["slug"],
                defaults={
                    "name": definition["name"],
                    "description": definition["description"],
                    "patch_type": definition["patch_type"],
                    "color": definition["color"],
                    "is_featured": True,
                    "is_official": True,
                },
            )
            patches[patch.slug] = patch
        return patches

    def _seed_users(self):
        users = {}
        for definition in USER_DEFINITIONS:
            user, _ = User.objects.update_or_create(
                username=definition["username"],
                defaults={
                    "email": definition["email"],
                    "is_active": True,
                    "is_verified": True,
                },
            )
            user.set_password(DEMO_PASSWORD)
            user.save(update_fields=["password", "updated_at"])

            Closet.objects.update_or_create(
                user=user,
                defaults={
                    "display_name": definition["display_name"],
                    "username": definition["username"],
                    "bio": definition["bio"],
                    "avatar_url": definition["avatar_url"],
                    "location_label": definition["location_label"],
                    "is_private": False,
                },
            )
            users[user.username] = user
        return users

    def _seed_event(self, owner, theme_patch):
        now = timezone.now()
        event, _ = Event.objects.update_or_create(
            slug="midnight-runway",
            defaults={
                "title": "Midnight Runway",
                "description": "A dark-tone weekly runway for layered looks and flash-shot fits.",
                "event_type": Event.EventType.WEEKLY_RUNWAY,
                "status": Event.Status.ACCEPTING_SUBMISSIONS,
                "visibility": Event.Visibility.PUBLIC,
                "cover_image_url": self._image_url("midnight-runway-cover", 1200, 1600),
                "theme_patch": theme_patch,
                "starts_at": now - timedelta(days=1),
                "ends_at": now + timedelta(days=5),
                "submission_starts_at": now - timedelta(days=1),
                "submission_ends_at": now + timedelta(days=2),
                "voting_starts_at": now + timedelta(days=2),
                "voting_ends_at": now + timedelta(days=4),
                "timezone": "Asia/Kolkata",
                "rules": {"max_entries": 1, "media": "image"},
                "display_config": {"theme": "dark-grid"},
                "created_by": owner,
            },
        )
        return event

    def _seed_stitches(self, users, patches, event):
        stitched = 0
        now = timezone.now()
        for definition in STITCH_DEFINITIONS:
            user = users[definition["username"]]
            stitch, _ = Stitch.objects.update_or_create(
                user=user,
                caption=definition["caption"],
                defaults={
                    "visibility": Stitch.Visibility.PUBLIC,
                    "status": Stitch.Status.PUBLISHED,
                    "like_count": definition["like_count"],
                    "save_count": definition["save_count"],
                    "comment_count": definition["comment_count"],
                    "share_count": definition["share_count"],
                    "view_count": definition["view_count"],
                    "heat_score": Decimal(definition["heat_score"]),
                    "ranking_score": Decimal(definition["ranking_score"]),
                    "posted_at": now - timedelta(hours=definition["hours_ago"]),
                    "is_daily_drop": definition["is_daily_drop"],
                    "event": event if definition.get("event_slug") == event.slug else None,
                },
            )

            media_url = self._image_url(definition["image_seed"], 1080, 1350)
            thumbnail_url = self._image_url(f"{definition['image_seed']}-thumb", 360, 450)
            media, _ = StitchMedia.objects.update_or_create(
                stitch=stitch,
                user=user,
                order_index=0,
                defaults={
                    "media_type": StitchMedia.MediaType.IMAGE,
                    "original_url": media_url,
                    "processed_url": media_url,
                    "thumbnail_url": thumbnail_url,
                    "width": 1080,
                    "height": 1350,
                    "processing_status": StitchMedia.ProcessingStatus.READY,
                    "moderation_status": StitchMedia.ModerationStatus.SAFE,
                },
            )
            if stitch.primary_media_id != media.id:
                stitch.primary_media = media
                stitch.save(update_fields=["primary_media", "updated_at"])

            StitchPatch.objects.filter(stitch=stitch).exclude(
                patch__slug__in=definition["patches"]
            ).delete()
            for patch_slug in definition["patches"]:
                StitchPatch.objects.update_or_create(
                    stitch=stitch,
                    patch=patches[patch_slug],
                    defaults={"added_by": user},
                )
            stitched += 1
        return stitched

    def _seed_follows(self, users):
        viewer = users["demo_viewer"]
        for username in ("aeonfit", "nixlane", "solthread", "kaiaframe"):
            Follow.objects.update_or_create(
                follower=viewer,
                following=users[username],
                defaults={"status": Follow.Status.ACTIVE},
            )

    def _refresh_closet_stats(self, users):
        for user in users.values():
            closet = user.closet
            totals = Stitch.objects.filter(
                user=user, status=Stitch.Status.PUBLISHED
            ).aggregate(
                total_likes_received=Sum("like_count"),
                total_saves_received=Sum("save_count"),
                total_views_received=Sum("view_count"),
            )
            total_drops = Stitch.objects.filter(
                user=user, status=Stitch.Status.PUBLISHED
            ).count()
            closet.total_drops = total_drops
            closet.total_likes_received = totals["total_likes_received"] or 0
            closet.total_saves_received = totals["total_saves_received"] or 0
            closet.total_views_received = totals["total_views_received"] or 0
            closet.follower_count = Follow.objects.filter(
                following=user, status=Follow.Status.ACTIVE
            ).count()
            closet.following_count = Follow.objects.filter(
                follower=user, status=Follow.Status.ACTIVE
            ).count()
            closet.save(
                update_fields=[
                    "total_drops",
                    "total_likes_received",
                    "total_saves_received",
                    "total_views_received",
                    "follower_count",
                    "following_count",
                    "updated_at",
                ]
            )

    def _image_url(self, seed, width, height):
        return f"{IMAGE_BASE}/seed/{seed}/{width}/{height}"
