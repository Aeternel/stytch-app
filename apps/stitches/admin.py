from django.contrib import admin

from apps.stitches.models import Comment, CommentLike, DailyDropMarker, Like, ShareEvent, Stitch

admin.site.register(Stitch)
admin.site.register(DailyDropMarker)
admin.site.register(Like)
admin.site.register(Comment)
admin.site.register(CommentLike)
admin.site.register(ShareEvent)
