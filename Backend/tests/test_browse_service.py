from pathlib import Path

import pytest

from app.config import settings
from app.services.browse_service import browse_directory, build_breadcrumbs, get_image_path


@pytest.fixture
def photos_root(tmp_path, monkeypatch):
    root = tmp_path / "photos"
    input_dir = root / "input" / "batch-a"
    input_dir.mkdir(parents=True)
    (input_dir / "photo1.jpg").write_bytes(b"jpeg")
    (input_dir / "photo2.png").write_bytes(b"png")
    (input_dir / "readme.txt").write_bytes(b"skip")
    sub = input_dir / "nested"
    sub.mkdir()
    (sub / "inner.jpg").write_bytes(b"j")

    monkeypatch.setattr(settings, "photos_root", root)
    monkeypatch.setattr(settings, "input_dir", root / "input")
    monkeypatch.setattr(settings, "output_dir", root / "output")
    return root


def test_build_breadcrumbs():
    assert build_breadcrumbs("") == [{"name": "photos", "path": ""}]
    assert build_breadcrumbs("input/batch") == [
        {"name": "photos", "path": ""},
        {"name": "input", "path": "input"},
        {"name": "batch", "path": "input/batch"},
    ]


def test_browse_directory_lists_folders_and_images(photos_root):
    result = browse_directory("input/batch-a")

    assert result["current_path"] == "input/batch-a"
    assert result["parent_path"] == "input"
    assert result["total_directories"] == 1
    assert result["total_files"] == 2
    assert result["directories"][0]["name"] == "nested"
    assert result["directories"][0]["image_count"] == 1
    assert {f["name"] for f in result["files"]} == {"photo1.jpg", "photo2.png"}


def test_browse_directory_pagination(photos_root):
    result = browse_directory("input/batch-a", page=1, page_size=1)
    assert len(result["files"]) == 1
    assert result["total_files"] == 2


def test_get_image_path_rejects_directory(photos_root):
    with pytest.raises(IsADirectoryError):
        get_image_path("input/batch-a")


def test_get_image_path_returns_file(photos_root):
    path = get_image_path("input/batch-a/photo1.jpg")
    assert path.name == "photo1.jpg"


def test_browse_directory_not_found(photos_root):
    with pytest.raises(FileNotFoundError):
        browse_directory("missing")
