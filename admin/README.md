# Push Hub Admin

Vue 3 管理端，用于管理应用、推送配置、模板和设备。

## 功能

- 管理员登录（JWT）
- 应用管理（CRUD、设为默认）
- 推送配置（小米/华为密钥、在线降级超时）
- 推送模板管理
- 设备列表查看
- 测试推送发送

## 开发

先启动服务端：

```bash
cd ../server
cp .env.example .env
cargo run
```

再启动管理端：

```bash
cd admin
npm install
npm run dev
```

本地开发时 Vite 将 `/api` 代理到 `http://127.0.0.1:3000`（`npm run dev` 下访问 http://localhost:5173/admin/）。若需指向其他环境，复制 `.env.development.example` 为 `.env.development` 并设置 `VITE_API_PROXY_TARGET`。

访问 http://localhost:5173/admin/

首次打开管理端时，若尚未创建管理员，会进入「创建管理员」引导；创建并登录后，再在应用列表中创建第一个应用。

## 构建

```bash
npm run build
```

产物在 `dist/`，生产部署由 nginx 挂在 **`/admin/`**（`vite.config.ts` 的 `base`）。

## Docker / 生产部署

**推荐**：CI 构建 `push-hub-web` 镜像，与 API 一起通过 Compose 部署。见 [deploy/README.md](../deploy/README.md)。

本地试打镜像：

```bash
docker build -t push-hub-web:local .
```

同域访问：`http://<host>:8080/admin/`；`/api/**` 由 web 容器反代到 `api:3000`。

GitHub Actions：`.github/workflows/web-image.yml`（改动 `admin/**` 时触发）。