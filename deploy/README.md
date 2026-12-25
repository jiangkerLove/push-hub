# 部署（手动 Docker Compose · 同域）

GitHub Actions **在云端构建并推送两个镜像**（见文末「Secrets（打包）」），**不自动 SSH 部署**。服务器上拉镜像后 `docker compose up` 即可运行。

| 镜像 | 内容 |
|------|------|
| `…/jiangker/push-hub-api` | Rust 推送服务端 |
| `…/jiangker/push-hub-web` | Vue 管理端 + nginx |

对外由 **web** 提供 HTTP；浏览器同一域名访问管理端与 API：

| 路径 | 说明 |
|------|------|
| `/admin/` | 管理后台 SPA |
| `/api/v1/admin/**` | 管理 API（经 nginx 反代） |
| `/api/v1/push`、`/api/v1/devices`、`/api/v1/online/ws` 等 | 业务 API（经 nginx 反代，与 `/admin/` 同端口；**`/api/v1/online/ws` 需转发 WebSocket 升级头**，见 `admin/nginx.conf`） |
| `/health` | 探活 |

HTTPS 由外部反代（如 Nginx Proxy Manager）终止，反代到 `HTTP_PORT`（默认 **3000**，即 **web** 容器，不是直连 Rust API）。  
PostgreSQL 使用已有实例（Compose 未内置数据库）；`DATABASE_URL` 指向宿主机或远程库即可。

表结构由 API 容器启动时执行 `server/migrations/`。**勿手工改已上线的迁移 SQL**；新变更只加新文件。若老库报 `VersionMismatch(20250301000000)`，见 [sql/README.md](sql/README.md)（一次性对齐指纹，再 `docker compose up -d`）。

---

## 首次部署

```bash
mkdir -p /opt/push-hub
cd /opt/push-hub

# 从仓库 deploy/ 复制：docker-compose.yml、.env（从 .env.example 复制）
cp .env.example .env
vim .env
# 必改：DATABASE_URL、JWT_SECRET

# 宿主机先建空库 push_hub（表结构由 API 启动时 sqlx 自动迁移）

docker login registry.cn-hangzhou.aliyuncs.com
docker compose pull
docker compose up -d

docker compose ps
curl -s http://127.0.0.1:3000/health
curl -sI http://127.0.0.1:3000/admin/
```

管理后台：`http://<host>:3000/admin/`（NPM 填 `http://宿主机IP:3000` 即可）。  
SDK / 推送 / WebSocket 统一配 **`https://<你的域名>`**（无端口），路径 `/api/v1/...`；对外只需反代 **一个** `HTTP_PORT`。

---

## `.env` 要点

| 变量 | 说明 |
|------|------|
| `API_IMAGE` / `WEB_IMAGE` | 两个镜像地址 |
| `HTTP_PORT` | **唯一**宿主机端口，默认 `3000`（映射到 web/nginx；api 不占宿主机端口） |
| `DATABASE_URL` | Postgres（必填） |
| `JWT_SECRET` | 管理端 JWT 签名密钥（必填，生产务必更换） |
| `ONLINE_PUSH_FALLBACK_SECS` / `ONLINE_MESSAGE_CACHE_SECS` | 在线通道默认参数 |

容器内 API 监听 **3000**（`SERVER_HOST` / `SERVER_PORT` 见 `server/.env.example`）。

---

## WebSocket（`/api/v1/online/ws`）

路径：`wss://<域名>/api/v1/online/ws?push_token=...`（与 HTTPS 同域，经 **web → api** 两级反代）。

1. **Nginx Proxy Manager**：对应 Proxy Host 打开 **Websockets Support**；Forward Port 指向 **`HTTP_PORT`（web）**，不要直连未带静态页/升级头的 Rust 端口。
2. **`push-hub-web` 镜像**：`admin/nginx.conf` 已为 `/api/` 配置 `Upgrade` / `Connection` 头；更新后需 `docker compose pull && up -d` 拉新 **web** 镜像。
3. **SDK**：Manifest / 控制台里的服务端地址为 `https://<域名>`（无尾斜杠），客户端会自动换成 `wss://`。

自测（本机 3000 已映射 web 时）：

```bash
# 需安装 websocat：应返回 101 Switching Protocols，而不是 400/502
websocat -v "ws://127.0.0.1:3000/api/v1/online/ws?push_token=test-token"
```

---

## 日常更新

```bash
cd /opt/push-hub
docker compose pull
docker compose up -d
```

---

## GitHub Secrets（打包）

Settings → Secrets and variables → Actions：

| Secret | 用途 |
|--------|------|
| `ALIYUN_REGISTRY_USER` | ACR 登录名 |
| `ALIYUN_REGISTRY_PASSWORD` | ACR 镜像仓库密码 |

阿里云需有仓库 **`jiangker/push-hub-api`** 与 **`jiangker/push-hub-web`**（或允许自动创建）。

两条流水线，**按改动目录分开触发**：

| 流水线 | 触发路径 | 产出镜像 |
|--------|----------|----------|
| `.github/workflows/api-image.yml` | `server/**` | `jiangker/push-hub-api` |
| `.github/workflows/web-image.yml` | `admin/**` | `jiangker/push-hub-web` |

改 `android/**`、`deploy/**`（compose / env 示例）不会自动重打镜像；需要时在 Actions 里手动 **Run workflow**。

PostgreSQL 与 Compose 编排细节另见 [docs/deploy.md](../docs/deploy.md)。