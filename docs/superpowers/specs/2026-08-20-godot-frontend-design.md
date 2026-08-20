# web-console 前端改用 Godot 重做设计

日期：2026-08-20
后端：`/Users/dn/user`（go-zero，:8888，**完全不动**）
前置设计：`docs/superpowers/specs/2026-08-19-login-frontend-design.md`（Vue 版，接口契约以其为准）

## 1. 背景与决策

Vue 版登录/注册/主页已完成，但存在三个始终调不顺的痛点：

1. **图文两层皮**：HTML 表单/按钮叠在整幅美术图上，怎么调都有"网页穿游戏皮"的违和感；
2. **缩放适配难受**：固定比例背景图在窗口变化时变形/留白/裁切；
3. **缺动效生命感**：发牌、翻牌、警报等游戏化动效用 CSS/DOM 做僵硬。

结论：这三个痛点本质是"用文档排版技术做游戏画面"。改用 **Godot 4 全量重做前端**：

- Web 导出（桌面浏览器为主）+ 未来 Steam 桌面导出（GodotSteam），一份工程多目标；
- 编辑器所见即所得排 UI，viewport 拉伸原生解决适配，Tween/AnimationPlayer 原生解决动效；
- 表单为邮箱+密码+邀请码（纯 ASCII），避开 Godot Web 中文输入法短板；
- Go 后端通过 `HTTPRequest` 对接 REST，接口契约不变。

## 2. 目标与范围

**范围内**（M0–M3）：

- Godot 工程 `client/`：boot 加载屏、登录（密码+邀请码双区块）、注册、主页、3 人局牌桌；
- HTTP 层 / 会话 / 游戏状态轮询的移植；
- 美术资产压缩管线；
- Web 版静态部署。

**范围外**：

- Steam 桌面导出 + GodotSteam 集成（M4，届时另立设计）；
- 移动端浏览器适配；
- WebSocket 服务端推送（沿用轮询 + version，够用）；
- 单元测试框架（验证期手工验收，上 Steam 前再补 GUT）。

## 3. 技术选型

| 项 | 选择 | 理由 |
|---|---|---|
| 引擎 | Godot 4（最新稳定版） | Web + 桌面双导出，Steam 有 GodotSteam 成熟方案 |
| 语言 | GDScript | C# 的 Web 导出不成熟；GDScript 是双目标下唯一稳妥选择 |
| Web 导出模式 | 单线程（4.3+ 默认） | 不需要 COOP/COEP 响应头，部署简单 |
| 后端联调 | `HTTPRequest` 节点 | REST + Bearer token，与 axios 等价 |
| 持久化 | `user://`（Web 下自动映射 IndexedDB） | token/user 跨端一份代码 |
| 美术资产 | WebP + 图集，`source/` 为母版不入库 | 控制 wasm 之外的包体 |

## 4. 工程结构

```
web-console/client/                # Godot 4 工程（.godot/ 缓存目录入 .gitignore）
├── project.godot
├── assets/                        # 压缩后 WebP 资产
│   ├── cards/  auth/  home/  table/
├── scenes/
│   ├── boot/boot.tscn             # 启动加载屏（Web 导出必需，遮 wasm+资产加载）
│   ├── auth/login.tscn / register.tscn
│   ├── home/home.tscn
│   └── game/table.tscn            # 3 人局牌桌；手牌/公共牌/警报条/金库/预测区/玩家信息为子场景
├── scripts/
│   ├── api/http.gd                # HTTPRequest 封装
│   ├── api/auth_api.gd / game_api.gd
│   └── ui/                        # 可复用组件逻辑
├── autoload/
│   ├── session.gd                 # token+user 持久化（对应 pinia auth store）
│   ├── scene_manager.gd           # 场景路由 + 过场 + 登录守卫（对应 vue-router）
│   └── game_state.gd              # 房间状态轮询 + 信号（对应 game.ts + pinia）
└── tools/                         # 资产转换脚本（source/ → assets/ WebP/图集）
```

Vue 代码（`src/` 等）保留到 Godot 版功能对齐后再删除，期间作为接口契约参考。

## 5. UI 与适配

- 拉伸模式 `canvas_items` + `expand`，以美术原图比例的基准分辨率设计，锚点布局；
- 窗口任意缩放、全屏、桌面导出三种情形同一套代码；
- 排版方式：美术图作 `TextureRect` 底，Control 节点在编辑器中可视化摆放。

## 6. 数据流

### HTTP 层（`http.gd`）

- `request_json(method, path, body)`：自动附 `Authorization: Bearer <token>`、10s 超时；
- 统一错误映射（网络不通 / 未授权 / 业务错误三档），对应现 axios 拦截器 + `gameError()` 逻辑；
- 基地址可配置：dev 直连用户服务 `:8888`（`/api`）与游戏服务 `:8890`（`/game-api` 重写为 `/api`，与现 Vite 代理规则一致）；生产 nginx 同源代理；
- **后端唯一改动**：开发期跨域需 go-zero 开 CORS 中间件（仅配置，不动业务代码）。

### 会话（`session.gd`）

- `login / invite_login / register / logout / me` 契约照搬现 `src/api/auth.ts`；
- token+user 存 `user://session.json`；
- 场景守卫：`scene_manager` 进受保护场景前校验 token，失效跳登录。

### 游戏状态（`game_state.gd`）

- 沿用轮询 + `version` 版本号模式：状态有变化才发信号；
- 信号驱动动效：`cards_dealt`、`phase_changed`、`alarm_triggered`、`round_settled` 等，场景层连接播放；
- 接口契约从 `src/api/game.ts` 原样移植（房间/准备/下注/预测/结算）。

### 错误处理

- 统一哥特风错误提示组件（toast/面板），所有 API 错误经 `http.gd` 映射为用户可读文案；
- 401 统一清 session 跳登录。

## 7. 资产管线

- 现状：`source/` SVG 每张 2.5–4MB、PNG 3MB+，牌桌组件近 40MB，必须压缩；
- 流程：`source/`（母版，不入库）→ `tools/` 脚本栅格化 + 转 WebP → `client/assets/`；扑克 52 张合并图集；
- 目标：boot+登录首屏资产 ≤ 3MB；整包（引擎 wasm 压缩后约 10–15MB + 资产）brotli 预压缩托管；
- 分级加载：boot 只带最小资产，主页/牌桌资源进场景时异步加载。

## 8. 部署（Web）

- 导出纯静态文件（wasm/js/webp），nginx 托管并对 wasm/js 开 brotli/gzip；
- `/api` 同源代理到 go-zero，与原规划一致。

## 9. 里程碑

| 阶段 | 内容 | 验收 |
|---|---|---|
| M0 | 工程骨架：boot + scene_manager + http/session | 登录/注册/登出跑通，对齐 Vue 版 |
| M1 | 主页（顶栏/Hero/特性卡/Footer） | 手工验收 |
| M2 | 牌桌 3 人局：13 组件布局 + 核心动效 | 手工验收 |
| M3 | 资产压缩管线 + Web 部署 | 首屏 ≤ 3MB 达标 |
| M4 | Steam 桌面导出 + GodotSteam（路线图） | 届时另立设计 |

## 10. 风险与对策

| 风险 | 对策 |
|---|---|
| Web 加载慢（wasm + 资产） | 单线程导出、WebP/图集压缩、boot 分级加载、brotli 托管；M3 设首屏硬指标 |
| GDScript 学习曲线 | 语法近 Python，逻辑从 TS 平移，Vue 版代码在旁作契约参考 |
| 开发期跨域 | go-zero 配 CORS（仅配置）；生产同源代理规避 |
| 两套前端并存期漂移 | 以 Godot 版为唯一演进方向，Vue 版冻结不再加功能 |
