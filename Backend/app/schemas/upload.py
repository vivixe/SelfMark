from pydantic import BaseModel, Field


class UploadedFileInfo(BaseModel):
    name: str
    original_name: str
    path: str
    size: int
    content_type: str | None = None


class UploadErrorInfo(BaseModel):
    filename: str
    error: str


class UploadResponse(BaseModel):
    folder_name: str = Field(description="实际创建的文件夹名称")
    folder_path: str = Field(description="相对 photos_root 的文件夹路径")
    target_path: str = Field(description="上传父目录（相对 photos_root）")
    uploaded_count: int
    failed_count: int
    files: list[UploadedFileInfo]
    errors: list[UploadErrorInfo]
