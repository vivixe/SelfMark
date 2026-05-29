# SelfMark Backend

SelfMark 后端服务骨架，基于 **FastAPI + Celery + Redis**。

## 目录结构

```
Backend/
├── app/
│   ├── main.py              # FastAPI 入口
│   ├── config.py            # 配置（环境变量）
│   ├── api/routes/          # REST 路由
│   ├── core/celery_app.py   # Celery 实例
│   ├── services/            # 业务逻辑
│   └── tasks/               # 异步任务
├── docker-compose.yml
├── Dockerfile
└── requirements.txt
```

## 快速启动

### Docker（推荐）

```bash
cd Backend
mkdir -p data/photos/input data/photos/output
docker compose up --build
```

- API 文档：http://localhost:8000/docs
- 健康检查：http://localhost:8000/health

### 本地开发

```bash
cd Backend
python -m venv .venv
.venv\Scripts\activate        # Windows
pip install -r requirements.txt
copy .env.example .env

# 终端 1：API
uvicorn app.main:app --reload --port 8000

# 终端 2：Worker（需本地 Redis）
celery -A app.core.celery_app worker --loglevel=info
```

## 已实现接口（Phase 1 骨架）

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | `/health` | 健康检查 |
| GET | `/api/files/roots` | NAS 浏览入口目录 |
| GET | `/api/files/browse?path=` | 浏览文件夹与图片列表 |
| GET | `/api/files/preview?path=` | 图片预览/缩略图 |
| POST | `/api/files/upload` | 手机多图上传到 NAS |
| POST | `/api/tasks` | 创建批量任务（骨架） |
| GET | `/api/tasks/{task_id}` | 查询任务状态 |

### 浏览接口 `GET /api/files/browse`

查询参数：

| 参数 | 默认 | 说明 |
|------|------|------|
| `path` | `""` | 相对 `/photos` 的路径，空为根目录 |
| `page` | `1` | 图片分页页码 |
| `page_size` | `50` | 每页图片数（1-200） |
| `sort` | `name` | 排序：`name` / `modified` |
| `order` | `asc` | 方向：`asc` / `desc` |

响应包含 `breadcrumbs`、`directories`（含 `image_count`）、`files`（含 `preview_url`）。

### 预览接口 `GET /api/files/preview`

| 参数 | 默认 | 说明 |
|------|------|------|
| `path` | 必填 | 图片相对路径 |
| `max_size` | `512` | 缩略图最长边；`0` 返回原图 |

### 上传接口 `POST /api/files/upload`

`multipart/form-data` 字段：

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `files` | File[] | 是 | 图片文件，可多选 |
| `folder_name` | string | 否 | 子文件夹名；省略则用 `YYYYMMDD_HHMMSS` |
| `target_path` | string | 否 | 父目录，相对 `/photos`，默认 `input` |

示例响应：

```json
{
  "folder_name": "周末出游",
  "folder_path": "input/周末出游",
  "target_path": "input",
  "uploaded_count": 3,
  "failed_count": 0,
  "files": [
    {
      "name": "IMG_001.jpg",
      "original_name": "IMG_001.jpg",
      "path": "input/周末出游/IMG_001.jpg",
      "size": 2048576,
      "content_type": "image/jpeg"
    }
  ],
  "errors": []
}
```

## 后续阶段

- **Phase 2**：预览接口、Pillow 水印合成
- **Phase 3**：WebSocket 进度推送、任务列表
- **Phase 4**：成果画廊 API、缩略图生成
