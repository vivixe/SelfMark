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
| GET | `/api/files/roots` | 可用根目录 |
| GET | `/api/files/browse?path=` | 浏览 NAS 目录 |
| POST | `/api/tasks` | 创建批量任务（骨架） |
| GET | `/api/tasks/{task_id}` | 查询任务状态 |

## 后续阶段

- **Phase 2**：预览接口、Pillow 水印合成
- **Phase 3**：WebSocket 进度推送、任务列表
- **Phase 4**：成果画廊 API、缩略图生成
