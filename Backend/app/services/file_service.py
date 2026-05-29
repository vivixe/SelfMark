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
