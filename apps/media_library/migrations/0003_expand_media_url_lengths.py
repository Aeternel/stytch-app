from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("media_library", "0002_initial"),
    ]

    operations = [
        migrations.AlterField(
            model_name="mediauploadintent",
            name="upload_url",
            field=models.URLField(max_length=2000),
        ),
        migrations.AlterField(
            model_name="stitchmedia",
            name="original_url",
            field=models.URLField(max_length=2000),
        ),
        migrations.AlterField(
            model_name="stitchmedia",
            name="processed_url",
            field=models.URLField(blank=True, max_length=2000),
        ),
        migrations.AlterField(
            model_name="stitchmedia",
            name="thumbnail_url",
            field=models.URLField(blank=True, max_length=2000),
        ),
    ]
