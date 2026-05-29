from fastapi import APIRouter, HTTPException, Query

from app.config import settings
from app.services.file_service import list_directory, resolve_safe_path

router = APIRouter()


@router.get("/browse")
def browse_directory(
    path: str = Query(default="", description="相对 photos_root 的逻辑路径"),
):
    """浏览 NAS 照片目录结构（Phase 1 核心接口）。"""
    try:
        target = resolve_safe_path(settings.photos_root, path)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc

    if not target.exists():
        raise HTTPException(status_code=404, detail="目录不存在")

    if not target.is_dir():
        raise HTTPException(status_code=400, detail="目标路径不是目录")

    return list_directory(target, settings.photos_root)


@router.get("/roots")
def list_roots():
    """返回可用的根目录列表。"""
    roots = []
    for name, path in (
        ("photos", settings.photos_root),
        ("input", settings.input_dir),
        ("output", settings.output_dir),
    ):
        try:
            rel = str(path.relative_to(settings.photos_root)).replace("\\", "/")
        except ValueError:
            rel = ""

        roots.append({"name": name, "path": rel, "exists": path.exists()})
    return {"roots": roots}
