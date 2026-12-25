# 部署

生产推荐与 [xingce-analyzer](https://github.com/jiangkerLove/xingce-analyzer) 同款方式：**GitHub Actions 构建镜像 → 服务器 `docker compose pull && up`**。完整步骤见 **[deploy/README.md](../deploy/README.md)**。

## 架构（Compose 同域）

```
浏览器 ──► web(:HTTP_PORT / nginx)
              │  /admin/     → Vue 静态资源
              │  /api/**     → 反代 api:3000
              ▼
           api(:3000)  ──►  PostgreSQL
```

- 默认：只映射 `HTTP_PORT=3000` → **web**（管理端 + 全部 API 同域）；Rust `api` 仅在 Compose 内网。
- 表结构由 API 启动时自动执行 `server/migrations/`（sqlx 校验 SQL 文件指纹）。老库升级异常见 [deploy/sql/README.md](../deploy/sql/README.md)。

## PostgreSQL

### 复用已有实例

```bash
psql -U postgres -c "CREATE DATABASE push_hub WITH ENCODING 'UTF8' TEMPLATE template0;"
```

连接串写入 `deploy/.env` 的 `DATABASE_URL`：

```text
DATABASE_URL=postgres://用户名:密码@主机:5432/push_hub
```

容器访问宿主机上的 Postgres 时，可用 `host.docker.internal`（Compose 已配置 `extra_hosts`）。

### Docker 单独起库（可选）

```bash
docker run -d --name push-hub-postgres \
  -e POSTGRES_USER=push_hub \
  -e POSTGRES_PASSWORD=换成强密码 \
  -e POSTGRES_DB=push_hub \
  -v push-hub-pgdata:/var/lib/postgresql/data \
  -p 5432:5432 \
  postgres:16
```

同机 Compose 时示例：

```text
DATABASE_URL=postgres://push_hub:换成强密码@host.docker.internal:5432/push_hub
```

## 服务器运行（概要）

```bash
cd /opt/push-hub   # 含 docker-compose.yml、.env
docker login registry.cn-hangzhou.aliyuncs.com
docker compose pull && docker compose up -d
```

| 环境变量（`.env`） | 说明 |
|-------------------|------|
| `DATABASE_URL` | 必填 |
| `JWT_SECRET` | 管理端 JWT，生产务必更换 |
| `API_IMAGE` / `WEB_IMAGE` | 默认可拉阿里云 `jiangker/push-hub-*` |

健康检查：`GET http://<host>:3000/health`。首次打开 `http://<host>:3000/admin/` 创建管理员与应用。

## 本地调试镜像（可选）

在仓库根目录构建 API（无需本机交叉编译）：

```bash
docker build -f server/Dockerfile -t push-hub-api:local .
```

管理端：

```bash
docker build -t push-hub-web:local ./admin
```

另见 [server/README.md](../server/README.md)、[admin/README.md](../admin/README.md)。