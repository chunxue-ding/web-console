# web-console 登录前端设计

日期：2026-08-19
后端：`/Users/dn/user`（go-zero，:8888，设计文档 `docs/superpowers/specs/2026-08-19-login-system-design.md`）
参考图：`jimeng-2026-08-19-6297-30d91f48099cd2288b4879beea6ef4ec提高成高清图片.png`（CTHULHU POKER 暗黑哥特风登录页）

## 1. 目标与范围

为已就绪的用户后端做一个前后端分离的登录前端，Vue 3 组件化开发。

**范围内**：
- 登录页（参考图布局：密码登录 + 邀请码登录双区块）
- 注册页（邮箱+密码+邀请码）
- 登录后主页（参照 `homepage.png`：顶栏导航+用户区/登出、Hero、三特性卡、Footer；页面加载调 `GET /users/me` 验证 token。2026-08-19 修订：原"极简用户信息页"升级为主页）

**范围外**：
- 忘记密码（后端无接口；登录页保留链接视觉，点击提示"暂未开放"）
- 主页的牌桌/社区等真实功能（ENTER THE TABLE 与 ABOUT/GAMEPLAY 等导航先占位提示"即将开放"）
- 单元测试（验证期 YAGNI，以浏览器手工验收为准）
- 生产部署配置（开发期用 Vite 代理，生产由 nginx 同源代理，另行处理）

## 2. 技术栈

| 项 | 选择 |
|---|---|
| 框架 | Vue 3（组合式 API）+ TypeScript |
| 构建 | Vite |
| 路由 | Vue Router 4 |
| 状态 | Pinia |
| HTTP | axios |
| 样式 | 纯自定义 SCSS（不用组件库） |
| 字体 | 系统衬线栈（网络受限，不引外部字体） |

## 3. 项目结构

```
web-console/
├── index.html / package.json / vite.config.ts / tsconfig.json
└── src/
    ├── main.ts / App.vue（仅 <RouterView>）
    ├── router/index.ts            # /login /register /me + 全局守卫
    ├── api/
    │   ├── http.ts                # axios 实例 + 请求/响应拦截器
    │   └── auth.ts                # login/inviteLogin/register/logout/me
    ├── stores/auth.ts             # token+user，localStorage 持久化
    ├── components/
    │   ├── gothic/                # 纯 UI 组件（无业务）
    │   │   ├── GothicCard.vue     # 金边装饰卡片
    │   │   ├── GothicInput.vue    # label/错误提示/密码眼睛切换
    │   │   └── GothicButton.vue   # 金边按钮 solid|outline，loading 态
    │   └── auth/                  # 业务表单
    │       ├── PasswordSignInForm.vue
    │       ├── InviteCodeForm.vue
    │       └── RegisterForm.vue
    ├── views/
    │   ├── LoginView.vue / RegisterView.vue / MeView.vue
    └── styles/
        ├── _variables.scss        # 调色板
        ├── _mixins.scss           # 金色渐变边框/发光/纹理 mixin
        └── main.scss
```

## 4. 路由

| 路径 | 页面 | 守卫 |
|---|---|---|
| `/` | 重定向 `/login` | — |
| `/login` | 登录页 | 已登录 → `/home` |
| `/register` | 注册页 | 已登录 → `/home` |
| `/home` | 主页（homepage.png） | 未登录 → `/login` |

## 5. 页面设计（对照参考图）

**还原度**：风格近似。CSS 渐变 + 内联 SVG 简化哥特装饰（金色角饰、暗色纹理背景、紫色按钮+金边），不逐像素复刻参考图插画。

**调色板**（`_variables.scss`）：
- 金 `#D4AF37`（标题/边框/按钮描边，hover `#FFD700`）
- 卡片底 `#2A241D`，页面背景 `#1A1612` 径向渐变
- 按钮紫 `#5B3A8E`
- 输入框米色底 `#E8DCC8` 深色文字（对照图）
- 错误提示暗红 `#C0392B`

**LoginView**：居中 GothicCard → 金色发光标题 CTHULHU POKER →
区块一 EMAIL & PASSWORD SIGN IN（邮箱、密码两输入框 + SIGN IN 按钮）→
装饰分隔 →
密码框下右侧 "Forgot your password?"（点击提示暂未开放）→
装饰分隔 →
区块二 INVITATION CODE LOGIN（邮箱、邀请码两输入框 + ENTER WITH INVITE 按钮；参考图只有一个框，按后端 `InviteLoginReq{email, invite_code}` 补齐邮箱）→
卡片底部 "Register a new account →"（跳 /register）。

**RegisterView**：同款卡片，邮箱+密码+邀请码+REGISTER，附 "Already registered? Go back to Sign In"。

**HomeView（登录后主页，参照 homepage.png）**：`requiresAuth`。
- 顶栏（HomeHeader）：左导航 HOME/ABOUT/GAMEPLAY/LURE/NEWS/CONTACT（占位提示"即将开放"），中间 CTHULHU POKER logo，右侧用户区（avatar_color 色点 + 昵称 + LOGOUT）
- Hero（HeroSection）：大标题 "POKER IS NOT A GAME OF CHANCE. / IT'S A TEST OF SANITY."（第二行紫色）+ 斜体副文 + ENTER THE TABLE 按钮（点击提示"牌桌系统即将开放"）；背景用 CSS 渐变近似风暴海洋氛围，不嵌外链位图
- 三特性卡（FeatureCards）：COSMIC HORROR POKER / SANITY IS YOUR CURRENCY / UNVEIL THE MYTHOS，内联 SVG 简笔图标 + 说明文字，金边 hover
- Footer（SiteFooter）：FOLLOW US / JOIN THE COMMUNITY 占位
- onMounted 调 `GET /users/me` 刷新 user（token 闭环）；401 由拦截器统一跳登录；LOGOUT 调后端后清会话回 `/login`

## 6. API 对接

axios `baseURL: '/api/v1'`；Vite dev 代理 `'/api' → http://localhost:8888`（开发期无 CORS；生产 nginx 同源代理）。

| 前端调用 | 后端接口 | 请求体 |
|---|---|---|
| login | `POST /auth/login` | `{email, password}` |
| inviteLogin | `POST /auth/invite-login` | `{email, invite_code}` |
| register | `POST /auth/register` | `{email, password, invite_code}` |
| logout | `POST /auth/logout` | —（JWT） |
| me | `GET /users/me` | —（JWT） |

成功响应含 `token` + `user` + `is_new_user`（AuthResp）；user 字段：id/email/name/avatar_color/has_password。

### 拦截器规则（对齐后端 user.go 错误约定）

- 请求：自动带 `Authorization: Bearer <token>`（后端 `mustjwtmiddleware.go` 读取格式）
- 响应：
  - HTTP 200 且 `code==0` 或含 `token` 字段 → resolve
  - HTTP 200 且 `code!=0` → 业务错误，按映射表转中文，reject
  - HTTP 401（未认证）→ 清 token → 跳 `/login`
  - 网络错误/超时 → "网络异常，请稍后重试"

### 错误码映射（后端 `internal/errs/errs.go`）

| code | 提示 |
|---|---|
| 100001 | 输入格式有误，请检查 |
| 100002 | 邀请码无效 |
| 100003 | 该邮箱已注册 |
| 100004 | 邮箱或密码错误 |
| 100005 | 该账号未设置密码，请用邀请码登录 |
| 100006 | 尝试过于频繁，请 10 分钟后再试 |
| 其他/未知 | 服务异常，请稍后重试 |

## 7. 状态管理

Pinia `auth` store：
- state：`token`、`user`
- 持久化：localStorage `wc_token` / `wc_user`（初始化时恢复）
- 动作：`login(resp)`（存 token+user）、`setUser`、`logout()`（清 storage，调后端 logout）
- getter：`isLoggedIn`

## 8. 表单校验（与后端规则一致）

- 邮箱：`^[^@\s]+@[^@\s]+\.[^@\s]+$`（同后端 `authx.emailRe`）
- 密码：注册时 ≥8 位（同后端 `MinPasswordLen=8`）
- 邀请码：非空
- 错误就地显示在 GothicInput 下方；提交中按钮 loading + 禁用防重复提交

## 9. 验收（浏览器手工）

后端 `make run`（:8888）+ 前端 `npm run dev`（:5173），走通：
1. 注册：email+密码≥8位+有效邀请码 → 成功跳 /home，顶栏显示昵称/头像色点
2. 密码登录 → 成功跳 /home；错误密码 → 100004 提示
3. 邀请码登录（新邮箱）→ 成功即注册，is_new_user=true
4. 无效邀请码 → 100002 提示；未登录访问 /home → 跳 /login；顶栏 LOGOUT → 回 /login 且 wc_token/wc_user 清空
5. 主页 ENTER THE TABLE 与导航项 → 提示"即将开放"；onMounted 调 /users/me（token 闭环）
6. UI 与参考图风格对照走查：登录页（布局/配色/两区块/金边）+ 主页（顶栏/Hero/三卡/Footer 对照 homepage.png）
