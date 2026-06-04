from django.contrib import admin

from apps.closets.models import Closet, ClosetStatsDaily, Follow, Rotation

admin.site.register(Closet)
admin.site.register(Follow)
admin.site.register(ClosetStatsDaily)
admin.site.register(Rotation)
