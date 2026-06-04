from django.contrib import admin

from apps.media_library.models import MediaUploadIntent, StitchMedia

admin.site.register(MediaUploadIntent)
admin.site.register(StitchMedia)
