from datetime import UTC, datetime
from enum import Enum
from pathlib import Path
from urllib.parse import quote

from app.config import settings
from app.services.file_service import IMAGE_EXTENSIONS, resolve_safe_path


class BrowseSort(str, Enum):
    name = "name"
    modified = "modified"


class BrowseOrder(str, Enum):
    asc = "asc"
    desc = "desc"


def _format_mtime(path: Path) -> str | None:
    try:
        ts = path.stat().st_mtime
        return datetime.fromtimestamp(ts, tz=UTC).isoformat()
    except OSError:
        return None


def build_breadcrumbs(relative_path: str) -> list[dict]:
    crumbs = [{"name": "photos", "path": ""}]
    if not relative_path:
        return crumbs

    parts = relative_path.split("/")
    current = ""
    for part in parts:
        current = f"{current}/{part}" if current else part
        crumbs.append({"name": part, "path": current})
    return crumbs


def _count_direct_images(directory: Path) -> int:
    count = 0
    try:
        for entry in directory.iterdir():
            if entry.is_file() and entry.suffix.lower() in IMAGE_EXTENSIONS:
                count += 1
    except OSError:
        return 0
    return count


def _sort_key_name(entry: Path) -> str:
    return entry.name.lower()


def _sort_key_modified(entry: Path) -> float:
    try:
        return entry.stat().st_mtime
    except OSError:
        return 0.0


def browse_directory(
    relative_path: str,
    *,
    page: int = 1,
    page_size: int = 50,
    sort: BrowseSort = BrowseSort.name,
    order: BrowseOrder = BrowseOrder.asc,
) -> dict:
    target = resolve_safe_path(settings.photos_root, relative_path)

    if not target.exists():
        raise FileNotFoundError("目录不存在")

    if not target.is_dir():
        raise NotADirectoryError("目标路径不是目录")

    page = max(page, 1)
    page_size = min(max(page_size, 1), 200)

    root = settings.photos_root.resolve()
    directories_data: list[dict] = []
    files_data: list[dict] = []

    sort_key = _sort_key_modified if sort == BrowseSort.modified else _sort_key_name
    reverse = order == BrowseOrder.desc

    try:
        entries = [
            entry
            for entry in target.iterdir()
            if not entry.name.startswith(".")
        ]
    except OSError as exc:
        raise PermissionError("无法读取目录") from exc

    entries.sort(key=sort_key, reverse=reverse)

    for entry in entries:
        rel = str(entry.relative_to(root)).replace("\\", "/")

        if entry.is_dir():
            directories_data.append(
                {
                    "name": entry.name,
                    "path": rel,
                    "type": "directory",
                    "image_count": _count_direct_images(entry),
                    "modified_at": _format_mtime(entry),
                }
            )
        elif entry.is_file() and entry.suffix.lower() in IMAGE_EXTENSIONS:
            stat = entry.stat()
            files_data.append(
                {
                    "name": entry.name,
                    "path": rel,
                    "type": "image",
                    "size": stat.st_size,
                    "extension": entry.suffix.lower(),
                    "modified_at": _format_mtime(entry),
                    "preview_url": f"/api/files/preview?path={quote(rel, safe='')}",
                }
            )

    total_files = len(files_data)
    start = (page - 1) * page_size
    end = start + page_size
    paged_files = files_data[start:end]

    current_rel = str(target.relative_to(root)).replace("\\", "/")
    if current_rel == ".":
        current_rel = ""

    parent = _parent_path(current_rel)

    return {
        "current_path": current_rel,
        "parent_path": parent,
        "breadcrumbs": build_breadcrumbs(current_rel),
        "total_directories": len(directories_data),
        "total_files": total_files,
        "page": page,
        "page_size": page_size,
        "directories": directories_data,
        "files": paged_files,
    }


def get_image_path(relative_path: str) -> Path:
    target = resolve_safe_path(settings.photos_root, relative_path)

    if not target.exists():
        raise FileNotFoundError("文件不存在")

    if not target.is_file():
        raise IsADirectoryError("目标路径不是文件")

    if target.suffix.lower() not in IMAGE_EXTENSIONS:
        raise ValueError("不支持的图片格式")

    return target


def _parent_path(current: str) -> str | None:
    if not current:
        return None
    parts = current.split("/")
    if len(parts) <= 1:
        return ""
    return "/".join(parts[:-1])
