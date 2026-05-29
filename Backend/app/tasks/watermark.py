from pathlib import Path

from app.config import settings
from app.core.celery_app import celery_app
from app.services.file_service import IMAGE_EXTENSIONS, resolve_safe_path


@celery_app.task(bind=True, name="watermark.process_batch")
def process_watermark_batch(
    self,
    source_path: str,
    task_name: str,
    style_id: str = "classic_film",
):
    """
    批量水印处理任务（骨架实现）。
    Phase 2/3 将接入 Pillow 合成与进度上报。
    """
    source = resolve_safe_path(settings.photos_root, source_path)
    if not source.exists() or not source.is_dir():
        raise FileNotFoundError(f"源目录不存在: {source_path}")

    images = [
        p
        for p in sorted(source.rglob("*"))
        if p.is_file() and p.suffix.lower() in IMAGE_EXTENSIONS
    ]
    total = len(images)
    output_dir = settings.output_dir / task_name
    output_dir.mkdir(parents=True, exist_ok=True)

    processed = 0
    for image_path in images:
        # TODO: Phase 2 — 读取 EXIF、应用 style_id 对应模板、写入 output_dir
        processed += 1
        self.update_state(
            state="PROGRESS",
            meta={
                "current": processed,
                "total": total,
                "percent": round(processed / total * 100, 1) if total else 100,
                "current_file": image_path.name,
                "style_id": style_id,
                "output_dir": str(output_dir),
            },
        )

    return {
        "task_name": task_name,
        "style_id": style_id,
        "total": total,
        "processed": processed,
        "output_dir": str(output_dir.relative_to(settings.photos_root)).replace("\\", "/"),
        "message": "骨架任务已完成，图像处理逻辑待 Phase 2 实现",
    }
