from django.contrib import admin

from apps.analytics.models import AnalyticsEvent

admin.site.register(AnalyticsEvent)
