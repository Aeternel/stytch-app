from django.contrib import admin

from apps.moderation.models import ModerationCase, Report

admin.site.register(ModerationCase)
admin.site.register(Report)
