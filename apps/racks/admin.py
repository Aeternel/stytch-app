from django.contrib import admin

from apps.racks.models import Rack, RackItem

admin.site.register(Rack)
admin.site.register(RackItem)
