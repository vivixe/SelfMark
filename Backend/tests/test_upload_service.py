import io

import pytest
from fastapi import UploadFile

from app.config import settings
from app.services.upload_service import (
    UploadError,
    default_folder_name,
    resolve_upload_directory,
    sanitize_folder_name,
    sanitize_filename,
    upload_files,
)


@pytest.fixture
def photos_root(tmp_path, monkeypatch):
    root = tmp_path / "photos"
    input_dir = root / "input"
    input_dir.mkdir(parents=True)
    monkeypatch.setattr(settings, "photos_root", root)
    monkeypatch.setattr(settings, "input_dir", input_dir)
    monkeypatch.setattr(settings, "output_dir", root / "output")
    return root


def test_sanitize_folder_name_uses_default_when_empty():
    assert sanitize_folder_name(None) == default_folder_name()
    assert sanitize_folder_name("   ") == default_folder_name()


def test_sanitize_folder_name_cleans_invalid_chars():
    assert sanitize_folder_name("周末 出游!!") == "周末 出游"


def test_sanitize_filename_rejects_unsupported_extension():
    with pytest.raises(UploadError):
        sanitize_filename("test.txt")


def test_sanitize_filename_keeps_extension():
    assert sanitize_filename("../../photo.JPG") == "photo.jpg"


@pytest.mark.asyncio
async def test_upload_files_creates_folder_and_saves(photos_root):
    content = b"fake-image-data"
    uploads = [
        UploadFile(filename="a.jpg", file=io.BytesIO(content)),
        UploadFile(filename="b.png", file=io.BytesIO(content)),
    ]

    result = await upload_files(uploads, "input", "测试批次")

    assert result["folder_name"] == "测试批次"
    assert result["folder_path"] == "input/测试批次"
    assert result["uploaded_count"] == 2
    assert (photos_root / "input" / "测试批次" / "a.jpg").exists()


@pytest.mark.asyncio
async def test_upload_files_default_folder_name(photos_root):
    upload = UploadFile(filename="photo.jpg", file=io.BytesIO(b"data"))
    result = await upload_files([upload], "input", None)

    assert result["folder_name"] == default_folder_name()
    assert result["folder_path"].startswith("input/")


def test_resolve_upload_directory_rejects_outside_input(photos_root):
    with pytest.raises(ValueError, match="input"):
        resolve_upload_directory("output", "batch")
