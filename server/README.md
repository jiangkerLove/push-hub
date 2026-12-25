# Push Hub Server

Rust 推送服务端，基于 Axum + PostgreSQL。

## 快速开始

```bash
# 1. 创建空库（需本机 PostgreSQL）
psql -U postgres -c "CREATE DATABASE push_hub WITH ENCODING 'UTF8' TEMPLATE template0;"

# 2. 配置连接串
cp .env.example .env
# 编辑 DATABASE_URL=postgres://user:pass@127.0.0.1:5432/push_hub

cargo run
```

服务启动时会通过 **sqlx** 自动执行 `migrations/` 下的数据库迁移（建表与索引）。

服务默认监听 `http://0.0.0.0:3000`。

## 数据库迁移

迁移文件位于 `migrations/`，启动时由 sqlx **自动执行**；版本与 **SQL 文件 SHA-384 指纹** 记录在 `_sqlx_migrations` 表。细则见 [migrations/README.md](migrations/README.md)。

**约定**

- 已上过线的迁移 **不要改内容**（否则 `VersionMismatch`，API 拒绝启动）。
- 表结构变更只 **新增** `YYYYMMDDHHMMSS_description.sql`（幂等 `IF NOT EXISTS`），勿在 Repository 里写零散 `ALTER TABLE`。
- Docker 与本地共用同一 `DATABASE_URL` 时，指纹只需对齐一次；`deploy/.env` 与 `server/.env` 若指向不同库，需分别迁移/修复。

**老库报 `VersionMismatch(20250301000000)`**：在 API 实际连接的库上执行一次性脚本 [deploy/sql/align-sqlx-initial-migration-checksum.sql](../deploy/sql/align-sqlx-initial-migration-checksum.sql)，见 [deploy/sql/README.md](../deploy/sql/README.md)。

```bash
# 本地开发可选：安装 sqlx-cli 后手动执行
cargo install sqlx-cli --no-default-features --features postgres
sqlx migrate run --database-url "$DATABASE_URL"
```

## 开发

```bash
cargo fmt
cargo clippy
cargo test
```

API 文档见 [docs/server-api.md](../docs/server-api.md)。

## Docker / 生产部署

**推荐**：CI 构建镜像，服务器 Compose 拉取运行。见 [deploy/README.md](../deploy/README.md)。

`Dockerfile` 在镜像内完成 `cargo build --release`（构建上下文为**仓库根目录**）：

```bash
# 仓库根目录
docker build -f server/Dockerfile -t push-hub-api:local .
```

推送至阿里云仓库由 `.github/workflows/api-image.yml` 完成（需 `ALIYUN_REGISTRY_*` Secrets）。

依赖 PostgreSQL；`DATABASE_URL`、`JWT_SECRET` 等通过 `deploy/.env` 注入。首次启动不会自动创建管理员；打开 `/admin/` 按引导创建账号后再创建应用。