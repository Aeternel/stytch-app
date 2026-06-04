from django.contrib import admin

from apps.accounts.models import Block, User, UserPrivacySettings, UserSession

admin.site.register(User)
admin.site.register(UserSession)
admin.site.register(UserPrivacySettings)
admin.site.register(Block)
