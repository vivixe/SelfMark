from io import BytesIO
from pathlib import Path

from PIL import Image, UnidentifiedImageError

from app.services.file_service import IMAGE_EXTENSIONS

_THUMBNAIL_FORMATS = {".jpg", ".jpeg", ".png", ".webp", ".tif", ".tiff"}


def generate_thumbnail(image_path: Path, max_size: int) -> tuple[bytes, str]:
    suffix = image_path.suffix.lower()
    if suffix not in _THUMBNAIL_FORMATS:
        raise ValueError(f"该格式暂不支持缩略图: {suffix}")

    max_size = min(max(max_size, 64), 2048)

    try:
        with Image.open(image_path) as img:
            if img.mode not in ("RGB", "L"):
                img = img.convert("RGB")
            img.thumbnail((max_size, max_size))
            buffer = BytesIO()
            img.save(buffer, format="JPEG", quality=85)
            return buffer.getvalue(), "image/jpeg"
    except UnidentifiedImageError as exc:
        raise ValueError("无法解析图片文件") from exc


def get_media_type(path: Path) -> str:
    mapping = {
        ".jpg": "image/jpeg",
        ".jpeg": "image/jpeg",
        ".png": "image/png",
        ".webp": "image/webp",
        ".tif": "image/tiff",
        ".tiff": "image/tiff",
        ".heic": "image/heic",
    }
    return mapping.get(path.suffix.lower(), "application/octet-stream")


def is_image_path(path: Path) -> bool:
    return path.suffix.lower() in IMAGE_EXTENSIONS
