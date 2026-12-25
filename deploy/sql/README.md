# 数据库一次性脚本（不随 API 自动执行）

仅在运维/升级时**手工**在目标库执行；Compose 里的 API 仍只跑 `server/migrations/` 自动迁移。

## `VersionMismatch(20250301000000)`

**现象**：拉新 API 镜像后容器反复退出，日志含 `migration 20250301000000 was previously applied but has been modified`。

**原因**：该库很早执行过初始迁移，之后仓库合并/调整了 `20250301000000_initial_schema.sql`，库中指纹与当前镜像内嵌文件不一致。

**处理**（在 `deploy/.env` 里 **`DATABASE_URL` 指向的库**执行，勿搞错库）：

```bash
psql "$DATABASE_URL" -f deploy/sql/align-sqlx-initial-migration-checksum.sql
```

然后：

```bash
docker compose pull && docker compose up -d
```

未执行过的迁移（如 `20251225100000_push_outbox_unread_count.sql`）会在 API 下次启动时自动 apply。

**以后**：不要改已上线迁移文件；新变更只加 `server/migrations/` 新文件。若极少情况需改 `align-sqlx-initial-migration-checksum.sql` 内指纹，用 `openssl dgst -sha384 -hex` 对应该 SQL 文件计算。