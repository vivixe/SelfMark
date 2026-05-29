from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from app.tasks.watermark import process_watermark_batch

router = APIRouter()


class CreateTaskRequest(BaseModel):
    source_path: str = Field(..., description="相对 photos_root 的源目录路径")
    task_name: str = Field(..., min_length=1, max_length=128)
    style_id: str = Field(default="classic_film", description="边框样式 ID")


class TaskResponse(BaseModel):
    task_id: str
    status: str
    message: str


@router.post("", response_model=TaskResponse)
def create_task(payload: CreateTaskRequest):
    """创建批量水印任务（骨架接口，后续 Phase 3 完善）。"""
    result = process_watermark_batch.delay(
        source_path=payload.source_path,
        task_name=payload.task_name,
        style_id=payload.style_id,
    )
    return TaskResponse(
        task_id=result.id,
        status="pending",
        message="任务已提交至处理队列",
    )


@router.get("/{task_id}")
def get_task_status(task_id: str):
    """查询任务状态。"""
    from celery.result import AsyncResult

    from app.core.celery_app import celery_app

    result = AsyncResult(task_id, app=celery_app)
    response = {
        "task_id": task_id,
        "status": result.status,
        "progress": None,
        "result": None,
        "error": None,
    }

    if result.status == "PROGRESS" and isinstance(result.info, dict):
        response["progress"] = result.info
    elif result.successful():
        response["result"] = result.result
    elif result.failed():
        response["error"] = str(result.info)

    return response
