from pathlib import Path

IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp", ".tif", ".tiff", ".heic"}


def resolve_safe_path(root: Path, relative_path: str) -> Path:
    """将逻辑路径解析为绝对路径，并防止目录穿越。"""
    cleaned = relative_path.strip().strip("/\\")
    target = (root / cleaned).resolve() if cleaned else root.resolve()
    root_resolved = root.resolve()

    if target != root_resolved and root_resolved not in target.parents:
        raise ValueError("非法路径：不允许访问 photos_root 之外的目录")

    return target


def list_directory(target: Path, root: Path) -> dict:
    """列出目录下的子目录与图片文件。"""
    directories = []
    files = []

    for entry in sorted(target.iterdir(), key=lambda p: p.name.lower()):
        if entry.name.startswith("."):
            continue

        rel = str(entry.relative_to(root)).replace("\\", "/")

        if entry.is_dir():
            directories.append({"name": entry.name, "path": rel, "type": "directory"})
        elif entry.is_file() and entry.suffix.lower() in IMAGE_EXTENSIONS:
            stat = entry.stat()
            files.append(
                {
                    "name": entry.name,
                    "path": rel,
                    "type": "file",
                    "size": stat.st_size,
                    "extension": entry.suffix.lower(),
                }
            )

    current_rel = str(target.relative_to(root)).replace("\\", "/")
    if current_rel == ".":
        current_rel = ""

    return {
        "current_path": current_rel,
        "parent_path": _parent_path(current_rel),
        "directories": directories,
        "files": files,
    }


def _parent_path(current: str) -> str | None:
    if not current:
        return None
    parts = current.split("/")
    if len(parts) <= 1:
        return ""
    return "/".join(parts[:-1])
