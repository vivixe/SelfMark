from fastapi import APIRouter, File, Form, HTTPException, Query, UploadFile
from fastapi.responses import FileResponse, Response

from app.config import settings
from app.schemas.browse import BrowseResponse, RootsResponse
from app.schemas.upload import UploadResponse
from app.services.browse_service import BrowseOrder, BrowseSort, browse_directory, get_image_path
from app.services.preview_service import generate_thumbnail, get_media_type
from app.services.upload_service import upload_files

router = APIRouter()

_ROOT_DESCRIPTIONS = {
    "photos": "NAS 照片根目录",
    "input": "导入目录，手机上传与待处理照片",
    "output": "处理完成输出目录",
}


@router.get("/roots", response_model=RootsResponse)
def list_roots():
    """返回 NAS 浏览入口目录。"""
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

        roots.append(
            {
                "name": name,
                "path": rel,
                "exists": path.exists(),
                "description": _ROOT_DESCRIPTIONS.get(name, ""),
            }
        )
    return {"roots": roots}


@router.get("/browse", response_model=BrowseResponse)
def browse_nas_directory(
    path: str = Query(default="", description="相对 photos_root 的逻辑路径，空字符串表示根目录"),
    page: int = Query(default=1, ge=1, description="图片分页页码（目录不分页）"),
    page_size: int = Query(default=50, ge=1, le=200, description="每页图片数量"),
    sort: BrowseSort = Query(default=BrowseSort.name, description="排序字段"),
    order: BrowseOrder = Query(default=BrowseOrder.asc, description="排序方向"),
):
    """
    浏览 NAS 目录结构与图片列表。

    - 返回当前目录下的子文件夹与图片
    - 子文件夹包含直接图片数量，便于前端展示
    - 图片支持分页，目录始终完整返回
    - 提供 breadcrumbs 供前端导航
    """
    try:
        return browse_directory(
            path,
            page=page,
            page_size=page_size,
            sort=sort,
            order=order,
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except FileNotFoundError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc
    except NotADirectoryError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except PermissionError as exc:
        raise HTTPException(status_code=403, detail=str(exc)) from exc


@router.get("/preview")
def preview_image(
    path: str = Query(..., description="相对 photos_root 的图片路径"),
    max_size: int | None = Query(
        default=512,
        ge=0,
        le=2048,
        description="缩略图最长边像素；0 表示返回原图",
    ),
):
    """
    获取图片预览或缩略图。

    - 默认返回最长边 512px 的 JPEG 缩略图
    - `max_size=0` 时返回原图
    """
    try:
        image_path = get_image_path(path)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except FileNotFoundError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc
    except IsADirectoryError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc

    if max_size == 0:
        return FileResponse(
            image_path,
            media_type=get_media_type(image_path),
            filename=image_path.name,
        )

    try:
        content, media_type = generate_thumbnail(image_path, max_size)
    except ValueError:
        return FileResponse(
            image_path,
            media_type=get_media_type(image_path),
            filename=image_path.name,
        )

    return Response(content=content, media_type=media_type)


@router.post("/upload", response_model=UploadResponse)
async def upload_photos(
    files: list[UploadFile] = File(..., description="待上传的图片文件，支持多选"),
    folder_name: str | None = Form(
        default=None,
        description="上传子文件夹名称；不传则按当前日期时间自动创建，如 20260529_143052",
    ),
    target_path: str = Form(
        default="input",
        description="NAS 目标父目录，相对 photos_root，默认 input",
    ),
):
    """
    从手机上传一组照片到 NAS。

    - 在 `target_path` 下自动创建子文件夹
    - `folder_name` 可选；省略时使用 `YYYYMMDD_HHMMSS` 格式时间戳
    - 仅允许上传到 `input` 目录及其子目录
    - 支持 jpg/jpeg/png/webp/tif/tiff/heic
    """
    if len(files) > settings.max_upload_files:
        raise HTTPException(
            status_code=400,
            detail=f"单次最多上传 {settings.max_upload_files} 个文件",
        )

    try:
        result = await upload_files(files, target_path, folder_name)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc

    if result["uploaded_count"] == 0:
        raise HTTPException(
            status_code=400,
            detail={
                "message": "所有文件上传失败",
                "errors": result["errors"],
            },
        )

    return result
