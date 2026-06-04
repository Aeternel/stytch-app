from django.db.models.signals import post_save
from django.dispatch import receiver

from apps.accounts.models import User, UserPrivacySettings


@receiver(post_save, sender=User)
def bootstrap_user_profile(sender, instance, created, **kwargs):
    if not created:
        return

    from apps.closets.models import Closet
    from apps.racks.models import Rack

    Closet.objects.create(
        user=instance,
        display_name=instance.username,
        username=instance.username,
    )
    UserPrivacySettings.objects.create(user=instance)
    for rack_name in ("Saved", "Inspo", "Try Later"):
        Rack.objects.create(
            user=instance,
            name=rack_name,
            slug=f"{instance.username}-{rack_name.lower().replace(' ', '-')}",
        )
