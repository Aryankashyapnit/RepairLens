"""Image upload validation using explicit consent, size limits, and magic bytes."""

import hashlib
from dataclasses import dataclass

from app.core.config import settings
from app.core.errors import ValidationError

ALLOWED_CONTENT_TYPES = frozenset({"image/jpeg", "image/png", "image/webp"})


@dataclass(frozen=True)
class ValidatedImage:
    content_type: str
    size_bytes: int
    sha256_checksum: str


def _detect_magic_type(data: bytes) -> str | None:
    if len(data) >= 3 and data[:3] == b"\xff\xd8\xff":
        return "image/jpeg"
    if len(data) >= 8 and data[:8] == b"\x89PNG\r\n\x1a\n":
        return "image/png"
    if len(data) >= 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return "image/webp"
    return None


def validate_image_upload(
    *,
    data: bytes,
    declared_content_type: str | None,
    consent_confirmed: bool,
) -> ValidatedImage:
    if not consent_confirmed:
        raise ValidationError(
            "Explicit user consent is required before uploading a photo.",
            code="consent_required",
        )
    if not data:
        raise ValidationError("Uploaded file is empty.", code="empty_file")
    if len(data) > settings.max_upload_bytes:
        raise ValidationError(
            f"Uploaded file exceeds maximum allowed size of {settings.max_upload_bytes} bytes.",
            code="file_too_large",
        )
    if declared_content_type not in ALLOWED_CONTENT_TYPES:
        raise ValidationError(
            "Only JPEG, PNG, and WEBP images are supported.",
            code="unsupported_media_type",
        )
    detected = _detect_magic_type(data)
    if detected != declared_content_type:
        raise ValidationError(
            "File signature does not match declared image content type.",
            code="invalid_image_signature",
        )
    return ValidatedImage(
        content_type=declared_content_type,
        size_bytes=len(data),
        sha256_checksum=hashlib.sha256(data).hexdigest(),
    )
