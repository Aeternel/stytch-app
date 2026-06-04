from django.contrib import admin

from apps.patches.models import Patch, StitchPatch

admin.site.register(Patch)
admin.site.register(StitchPatch)
