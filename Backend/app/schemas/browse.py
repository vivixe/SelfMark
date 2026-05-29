from pydantic import BaseModel, Field


class BreadcrumbItem(BaseModel):
    name: str
    path: str


class DirectoryItem(BaseModel):
    name: str
    path: str
    type: str = "directory"
    image_count: int = Field(description="该目录下直接包含的图片数量")
    modified_at: str | None = None


class ImageItem(BaseModel):
    name: str
    path: str
    type: str = "image"
    size: int
    extension: str
    modified_at: str | None = None
    preview_url: str = Field(description="缩略图/预览 URL")


class BrowseResponse(BaseModel):
    current_path: str
    parent_path: str | None
    breadcrumbs: list[BreadcrumbItem]
    total_directories: int
    total_files: int
    page: int
    page_size: int
    directories: list[DirectoryItem]
    files: list[ImageItem]


class RootItem(BaseModel):
    name: str
    path: str
    exists: bool
    description: str


class RootsResponse(BaseModel):
    roots: list[RootItem]
