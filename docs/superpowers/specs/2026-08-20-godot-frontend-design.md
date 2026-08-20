# web-console 前端改用 Godot 重做设计

日期：2026-08-20（同日修订：对局同步已改 WebSocket、Vue 版已上线生产，迁移策略调整为并行重建）
后端：`/Users/dn/user`（go-zero，:8888）+ `~/card`（card-api，:8890），**均不动**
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

### 2026-08-20 修订背景

原设计后，Vue 版大幅演进并已上线生产（`http://120.27.241.134/`）：对局改 **WebSocket** 实时推送、新增金币经济（余额/奖池/瓜分）、52 张卡牌资产已按精灵图切片接入。迁移由"实验项目重做"变为"**生产系统并行重建**"，经确认仍坚持迁移，策略调整：

- **Vue 版继续担任生产主线**直至 Godot 版 M3 验收切换，期间只修缺陷、不加新功能；
- 后端契约视为**冻结**，新功能的前端实现只落在 Godot 版；
- 对局同步按 WebSocket 协议移植（§6.3），不再是原设计的"轮询 + version"。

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
| 后端联调 | `HTTPRequest` + `WebSocketPeer` | REST（auth/房间）与对局实时推送，与 axios/浏览器 WebSocket 等价 |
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
│   └── game_socket.gd             # WebSocket 对局客户端 + 状态 diff 信号（对应 GameView socket）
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

- `login / invite_login / register / logout / me` 契约照搬现 `src/api/auth.ts`；`users/me` 响应的 `user` 新增 `balance`（金币余额，钱包模块）；
- token+user 存 `user://session.json`；
- 场景守卫：`scene_manager` 进受保护场景前校验 token，失效跳登录。

### 游戏房间 REST（`game_api.gd`）

仅三步，契约照搬 `src/api/game.ts`（基地址 :8890，代理前缀 `/game-api` → `/api`）：

| 接口 | 说明 |
|---|---|
| `POST /rooms` body `{max_players: 3}` | 建房 → `{room}` |
| `POST /rooms/{code}/join` | 加入（code trim+大写）→ `{room}` |
| `GET /rooms/{code}` | 查房（直链恢复用）→ `{room}` |

### 对局实时协议（`game_socket.gd`，Godot 用 `WebSocketPeer`）

连接：`ws(s)://{host}/game-api/v1/ws`。消息均为 JSON。

**上行**（`{type, ...payload}`，照搬 `GameView.vue` `sendCommand`）：

| type | payload | 说明 |
|---|---|---|
| `authenticate` | `{token, room_code}` | 连接建立后第一帧 |
| `set_ready` | `{ready: bool}` | 大厅准备 |
| `add_bot` | `{}` | 房主补位 |
| `remove_bot` | `{player_id}` | 房主移除 bot |
| `start_game` | `{}` | 房主开局（三人齐备且全 ready） |
| `claim_chip` | `{rank: 1\|2\|3}` | 认领排名（已被他人认领的 rank 禁用） |
| `confirm_phase` | `{}` | 锁定预测 |
| `next_round` | `{}` | 房主开下一轮 |

**下行信封**：

| type | 载荷 | 说明 |
|---|---|---|
| `state` | `{state: GameRoom}` | 全量房间状态推送；客户端以 `version >=` 守卫丢弃乱序旧帧 |
| `error` | `{error: string}` | 指令失败提示 |

**GameRoom 字段**（Vue 版现状，含经济扩展）：`code/host_id/max_players/status(lobby|playing|round_complete|finished)/phase(white|yellow|orange|red)/players[]/community_cards[]/vaults/alarms/pot/payout{total,each}/round_succeeded/winner(gang|alarm)/version`；玩家 `players[]`：`id/name/avatar_color/is_bot/ready/chip(认领的排名)/confirmed/hole_cards[]/best_hand{category,tiebreak,cards[]}/balance`。

**断线处理**：socket 关闭即置 `offline` 并提示，提供手动 RECONNECT（重连后重发 `authenticate`）；鉴权失效按 401 同路处理。

**信号驱动**：`game_socket.gd` 收 `state` 后 diff 前后版本，发出 `cards_dealt`、`phase_changed`、`alarm_triggered`、`round_settled` 等信号，场景层连接播放动效。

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
- `/api`、`/game-api`（含 WebSocket upgrade）同源代理已有，直接复用（服务器配置见仓库 `CLAUDE.md`）；
- **并行策略**：迁移期间生产根路径继续服务 Vue 版；Godot 导出先挂预览路径（如 `/godot/`，nginx 增加一段静态 root + wasm MIME），M3 验收后将根路径切换到 Godot 版、Vue 版归档下线。

## 9. 里程碑

| 阶段 | 内容 | 验收 |
|---|---|---|
| M0 | 工程骨架：boot + scene_manager + http/session（计划已就绪：`docs/superpowers/plans/2026-08-20-godot-m0-skeleton.md`，auth 契约未变，仍有效） | 登录/注册/登出跑通，对齐 Vue 版 |
| M1 | 主页（顶栏/Hero/特性卡/Footer，含余额展示） | 手工验收 |
| M2 | 牌桌 3 人局：WebSocket 对局客户端 + 断线重连 + 13 组件布局 + 经济 UI（余额/奖池/瓜分）+ 卡牌资产映射 + 核心动效 | 与 Vue 版同房对局联调通过 |
| M3 | 资产压缩管线 + 预览路径部署 + 生产切换 | 首屏 ≤ 3MB；根路径切换后回归通过 |
| M4 | Steam 桌面导出 + GodotSteam（路线图） | 届时另立设计 |

## 10. 风险与对策

| 风险 | 对策 |
|---|---|
| Web 加载慢（wasm + 资产） | 单线程导出、WebP/图集压缩、boot 分级加载、brotli 托管；M3 设首屏硬指标 |
| GDScript 学习曲线 | 语法近 Python，逻辑从 TS 平移，Vue 版代码在旁作契约参考 |
| 开发期跨域 | go-zero 配 CORS（仅配置）；生产同源代理规避 |
| 双客户端并存期漂移（生产 Vue 迭代中） | 后端契约冻结；新功能只做 Godot 侧，Vue 只修缺陷；M2 起用同一后端联调对齐 |
| `WebSocketPeer` 与浏览器 ws 行为差异 | 协议按 §6.3 表格逐条移植；M2 联调以真实 card-api 为准，先跑通 authenticate→state 再做动效 |
| 迁移期生产事故 | Godot 版只挂预览路径，切换根路径前先回归；Vue 版保留可随时切回 |
