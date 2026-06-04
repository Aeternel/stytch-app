from django.contrib import admin

from apps.events.models import Event, EventBadge, EventEntry, EventVote, UserBadge

admin.site.register(Event)
admin.site.register(EventEntry)
admin.site.register(EventVote)
admin.site.register(EventBadge)
admin.site.register(UserBadge)
