# web-console —— CTHULHU POKER 前端（Vue 3）

哥特风前端：登录（密码/邀请码双区块）+ 注册 + 登录后主页（顶栏/Hero/特性卡/Footer）。

- 设计文档：`docs/superpowers/specs/2026-08-19-login-frontend-design.md`
- 参考图：`login.png`（登录页）、`homepage.png`（主页，不入库）
- 后端：`/Users/dn/user`（go-zero，:8888）

## 快速开始

```bash
npm install   # 网络受限时：npm install --registry=https://registry.npmmirror.com
npm run dev   # :5173，/api 代理到 http://localhost:8888
```

后端（另开终端）：

```bash
cd /Users/dn/user
make up       # mysql(13306) + redis(16379)
make run      # :8888
```

有效邀请码见后端 `etc/user-api.yaml` 的 `InviteCodes`。

## 命令

- `npm run dev` 开发服务器
- `npm run build` 类型检查（vue-tsc）+ 生产构建
- `npm run preview` 预览构建产物
