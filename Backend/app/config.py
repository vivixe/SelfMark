from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = "SelfMark API"
    app_version: str = "0.1.0"
    debug: bool = False

    # NAS 挂载目录（Docker 内路径）
    photos_root: Path = Path("/photos")
    input_dir: Path = Path("/photos/input")
    output_dir: Path = Path("/photos/output")

    redis_url: str = "redis://redis:6379/0"
    celery_broker_url: str = "redis://redis:6379/0"
    celery_result_backend: str = "redis://redis:6379/1"

    # 批量任务默认并发数
    default_worker_concurrency: int = 2

    # 单次请求最多上传文件数
    max_upload_files: int = 500


settings = Settings()
