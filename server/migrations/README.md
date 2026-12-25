# sqlx 迁移

服务启动时自动执行本目录下的 `*.sql`（见 `src/db/postgres/mod.rs`），已执行版本记录在 PostgreSQL 表 `_sqlx_migrations`（含**文件内容 SHA-384 指纹**）。

## 约定

1. **禁止修改已上线的迁移文件**（改一个字指纹就变，已建库会 `VersionMismatch` 并拒绝启动）。
2. **表结构变更**只新增 `YYYYMMDDHHMMSS_说明.sql`，使用 `IF NOT EXISTS` / `ADD COLUMN IF NOT EXISTS` 等幂等写法。
3. `20250301000000_initial_schema.sql` 仅用于**空库建表**，**不要再编辑**；老库缺列用后续增量迁移（例如 `20251225100000_push_outbox_unread_count.sql`）。
4. 文件使用 **LF** 换行（根目录 `.gitattributes` 已约束）。Windows 若工作区被检出成 CRLF，本地 `cargo run` 算出的指纹会与 **Linux Docker 镜像不一致**；可用 `git checkout -- server/migrations` 恢复为仓库内字节，或配置 `core.autocrlf=false`。

## 指纹与本地 / Docker

指纹只由 **SQL 文件字节** 决定，与运行环境无关；但 **编译进 API 二进制/镜像的是当前 Git 中的文件**，库里记的是**当年 apply 时**的文件。二者不一致即报错。

核对指纹（与 sqlx 一致，为文件字节的 SHA-384）：

```bash
openssl dgst -sha384 -hex server/migrations/20250301000000_initial_schema.sql
```

## 老库指纹不一致

若日志出现 `Migration(VersionMismatch(20250301000000))`，在 **API 使用的 `DATABASE_URL` 对应库**执行一次性修复，见 [deploy/sql/README.md](../../deploy/sql/README.md)。