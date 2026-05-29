import re
from datetime import datetime
from pathlib import Path

from fastapi import UploadFile

from app.config import settings
from app.services.file_service import IMAGE_EXTENSIONS, resolve_safe_path

_FOLDER_NAME_PATTERN = re.compile(r"[^\w\u4e00-\u9fff\- ]+", re.UNICODE)
_MAX_FOLDER_NAME_LENGTH = 64
_MAX_FILENAME_LENGTH = 200
_CHUNK_SIZE = 1024 * 1024


class UploadError(Exception):
    def __init__(self, filename: str, message: str):
        self.filename = filename
        self.message = message
        super().__init__(message)


def default_folder_name() -> str:
    return datetime.now().strftime("%Y%m%d_%H%M%S")


def sanitize_folder_name(name: str | None) -> str:
    if not name or not name.strip():
        return default_folder_name()

    cleaned = _FOLDER_NAME_PATTERN.sub("", name.strip())
    cleaned = re.sub(r"\s+", " ", cleaned).strip(" .-_")
    if not cleaned:
        return default_folder_name()

    return cleaned[:_MAX_FOLDER_NAME_LENGTH]


def sanitize_filename(name: str) -> str:
    basename = Path(name).name.strip()
    basename = re.sub(r'[<>:"/\\|?*\x00]', "_", basename)
    basename = basename.strip(" .")
    if not basename:
        raise UploadError(name, "无效的文件名")

    stem = Path(basename).stem[:_MAX_FILENAME_LENGTH]
    suffix = Path(basename).suffix.lower()
    if suffix not in IMAGE_EXTENSIONS:
        raise UploadError(name, f"不支持的图片格式: {suffix or '(无扩展名)'}")

    return f"{stem}{suffix}" if stem else f"image{suffix}"


def resolve_upload_parent(relative_path: str) -> Path:
    """解析上传父目录，限定在 input 目录及其子目录内。"""
    cleaned = relative_path.strip().strip("/\\") or "input"
    target = resolve_safe_path(settings.photos_root, cleaned)
    input_dir = settings.input_dir.resolve()

    if target != input_dir and input_dir not in target.parents:
        raise ValueError("上传目标必须在 input 目录及其子目录下")

    target.mkdir(parents=True, exist_ok=True)
    return target


def resolve_upload_directory(
    target_path: str,
    folder_name: str | None,
) -> tuple[Path, str]:
    parent = resolve_upload_parent(target_path)
    resolved_name = sanitize_folder_name(folder_name)
    upload_dir = parent / resolved_name

    if upload_dir.exists() and not upload_dir.is_dir():
        raise ValueError(f"目标路径已存在且不是目录: {resolved_name}")

    upload_dir.mkdir(parents=True, exist_ok=True)
    return upload_dir, resolved_name


def _unique_destination(directory: Path, filename: str) -> Path:
    destination = directory / filename
    if not destination.exists():
        return destination

    stem = Path(filename).stem
    suffix = Path(filename).suffix
    index = 1
    while True:
        candidate = directory / f"{stem}_{index}{suffix}"
        if not candidate.exists():
            return candidate
        index += 1


async def save_upload_file(directory: Path, upload: UploadFile) -> dict:
    if not upload.filename:
        raise UploadError("(unknown)", "缺少文件名")

    filename = sanitize_filename(upload.filename)
    destination = _unique_destination(directory, filename)

    size = 0
    with destination.open("wb") as buffer:
        while True:
            chunk = await upload.read(_CHUNK_SIZE)
            if not chunk:
                break
            size += len(chunk)
            buffer.write(chunk)

    if size == 0:
        destination.unlink(missing_ok=True)
        raise UploadError(upload.filename, "文件为空")

    rel = destination.relative_to(settings.photos_root)
    return {
        "name": destination.name,
        "original_name": upload.filename,
        "path": str(rel).replace("\\", "/"),
        "size": size,
        "content_type": upload.content_type,
    }


async def upload_files(
    files: list[UploadFile],
    target_path: str,
    folder_name: str | None,
) -> dict:
    if not files:
        raise ValueError("至少需要上传一个文件")

    upload_dir, resolved_folder_name = resolve_upload_directory(
        target_path, folder_name
    )
    folder_rel = str(upload_dir.relative_to(settings.photos_root)).replace("\\", "/")

    saved: list[dict] = []
    errors: list[dict] = []

    for upload in files:
        try:
            saved.append(await save_upload_file(upload_dir, upload))
        except UploadError as exc:
            errors.append({"filename": exc.filename, "error": exc.message})
        finally:
            await upload.close()

    return {
        "folder_name": resolved_folder_name,
        "folder_path": folder_rel,
        "target_path": target_path.strip().strip("/\\") or "input",
        "uploaded_count": len(saved),
        "failed_count": len(errors),
        "files": saved,
        "errors": errors,
    }
