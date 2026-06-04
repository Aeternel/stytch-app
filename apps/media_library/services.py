from functools import lru_cache
from urllib.parse import quote

import boto3
from botocore.client import Config
from botocore.exceptions import ClientError
from django.conf import settings
from django.core.exceptions import ImproperlyConfigured


def s3_is_enabled():
    return settings.AWS_S3_ENABLED


@lru_cache
def get_s3_client():
    if not s3_is_enabled():
        raise ImproperlyConfigured("AWS S3 is not configured.")

    return boto3.client(
        "s3",
        region_name=settings.AWS_S3_REGION_NAME,
        aws_access_key_id=settings.AWS_ACCESS_KEY_ID,
        aws_secret_access_key=settings.AWS_SECRET_ACCESS_KEY,
        config=Config(signature_version="s3v4"),
    )


def generate_upload_url(*, object_key, content_type):
    if not s3_is_enabled():
        return f"{settings.MEDIA_SIGNED_UPLOAD_BASE_URL.rstrip('/')}/{object_key}"

    return get_s3_client().generate_presigned_url(
        "put_object",
        Params={
            "Bucket": settings.AWS_STORAGE_BUCKET_NAME,
            "Key": object_key,
            "ContentType": content_type,
        },
        ExpiresIn=settings.AWS_S3_PRESIGNED_EXPIRY,
    )


def build_object_url(object_key):
    safe_key = quote(object_key, safe="/")

    if settings.AWS_S3_CUSTOM_DOMAIN:
        return f"https://{settings.AWS_S3_CUSTOM_DOMAIN}/{safe_key}"

    if s3_is_enabled():
        return f"https://{settings.AWS_STORAGE_BUCKET_NAME}.s3.{settings.AWS_S3_REGION_NAME}.amazonaws.com/{safe_key}"

    return f"{settings.MEDIA_SIGNED_UPLOAD_BASE_URL.rstrip('/')}/{safe_key}"


def ensure_object_exists(object_key):
    if not s3_is_enabled():
        return

    try:
        get_s3_client().head_object(
            Bucket=settings.AWS_STORAGE_BUCKET_NAME,
            Key=object_key,
        )
    except ClientError as exc:
        raise FileNotFoundError(f"S3 object {object_key} was not found.") from exc
