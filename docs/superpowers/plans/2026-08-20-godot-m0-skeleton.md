# Godot 前端 M0 工程骨架 实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 建立 Godot 4 工程 `client/`，跑通登录（密码/邀请码）、注册、登出、会话持久化，功能对齐现有 Vue 版。

**Architecture:** Godot 4 单工程放在仓库 `client/` 目录；autoload 单例承载会话（Session）、场景路由（SceneManager）、HTTP 层（Http）、认证接口（AuthApi）；场景 = 根 Control 节点 + 在 `_ready()` 中程序化构建 UI（M1 再做美术排版与编辑器可视化调整）。后端 go-zero 不动。

**Tech Stack:** Godot 4.3+（GDScript）、go-zero 后端（已有，`:8888`）。

**规格：** `docs/superpowers/specs/2026-08-20-godot-frontend-design.md`（本计划只覆盖其 M0；M1–M3 另立计划）

## Global Constraints

- 引擎：Godot 4.3 或更高（brew cask `godot`，GDScript，`gl_compatibility` 渲染器）。
- 后端接口契约（不可变更，照搬自 `src/api/auth.ts`、`src/api/http.ts`）：
  - 基地址 `http://localhost:8888/api/v1`
  - `POST /auth/login` body `{email, password}` → `{token, user, is_new_user}`
  - `POST /auth/invite-login` body `{email, invite_code}` → 同上
  - `POST /auth/register` body `{email, password, invite_code}` → 同上
  - `POST /auth/logout` → `{code, message}`
  - `GET /users/me` → `{user}`
  - `user` 字段：`{id:int, email:String, name:String, avatar_color:String, has_password:bool}`
- 错误约定：业务错误 = HTTP 200 + `{code != 0, message}`；HTTP 401 → 清会话回登录；错误码→文案映射表见 `src/api/http.ts:8-16`（100001 输入格式有误 / 100002 邀请码无效 / 100003 该邮箱已注册 / 100004 邮箱或密码错误 / 100005 该账号未设置密码，请用邀请码登录 / 100006 尝试过于频繁，请 10 分钟后再试 / 401 登录已过期，请重新登录）。
- 场景守卫（照搬 `src/router/index.ts:44-48`）：`home`/`game` 需登录，未登录去 `login`；`login`/`register` 仅游客，已登录去 `home`。
- 校验规则（照搬 `src/utils/validate.ts`）：邮箱 `^[^@\s]+@[^@\s]+\.[^@\s]+$`（先 trim）；密码 ≥ 8 位。
- 测试：不引测试框架；用 `godot --headless -s` 跑 `extends SceneTree` 的断言脚本（退出码 0/1），场景类功能走手工验收。
- 提交：Conventional Commits，英文祈使句 subject（仓库既有风格）。
- 本机网络受限：brew 走不通时加代理 `export HTTPS_PROXY=http://127.0.0.1:7890`。
- M0 界面用占位样式（深色 ColorRect + 系统字体），美术资产在 M1 计划接入。

---

### Task 1: 安装 Godot 并搭建工程骨架

**Files:**
- Create: `client/project.godot`
- Create: `client/scenes/boot/boot.tscn`、`client/scenes/boot/boot.gd`（占位）
- Create: `client/autoload/`、`client/scripts/api/`、`client/scripts/ui/`、`client/tests/`（空目录放 `.gitkeep`）
- Modify: `.gitignore`

**Interfaces:**
- Consumes: 无
- Produces: 可被 Godot 打开的工程（主场景 `res://scenes/boot/boot.tscn`）；目录结构供后续任务放文件

- [ ] **Step 1: 安装 Godot 并验证**

```bash
brew install --cask godot
# 网络不通时先：export HTTPS_PROXY=http://127.0.0.1:7890
mkdir -p ~/bin
ln -sf "/Applications/Godot.app/Contents/MacOS/Godot" ~/bin/godot
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc
export PATH="$HOME/bin:$PATH"
godot --version
```

Expected: 输出 `4.3` 或更高版本号。

- [ ] **Step 2: 建目录与 .gitignore**

```bash
mkdir -p client/scenes/boot client/autoload client/scripts/api client/scripts/ui client/tests
touch client/autoload/.gitkeep client/scripts/api/.gitkeep client/scripts/ui/.gitkeep client/tests/.gitkeep
```

`.gitignore` 追加一行：

```
client/.godot/
```

- [ ] **Step 3: 写 `client/project.godot`**

```ini
; Engine configuration file.
config_version=5

[application]

config/name="cthulhu-poker"
run/main_scene="res://scenes/boot/boot.tscn"
config/features=PackedStringArray("4.3")

[display]

window/size/viewport_width=1920
window/size/viewport_height=1080
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
```

（若安装的 Godot 高于 4.3，编辑器首次打开会把 features 升级为对应版本，无需手改。）

- [ ] **Step 4: 写占位 boot 场景**

`client/scenes/boot/boot.tscn`：

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scenes/boot/boot.gd" id="1"]

[node name="Boot" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
script = ExtResource("1")
```

`client/scenes/boot/boot.gd`：

```gdscript
extends Control
## 启动场景（M0 占位；Task 8 接入会话分流）

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var label := Label.new()
	label.text = "CTHULHU POKER"
	label.add_theme_font_size_override("font_size", 48)
	label.set_anchors_preset(Control.PRESET_CENTER)
	add_child(label)
```

- [ ] **Step 5: 验证工程可加载**

```bash
godot --headless --quit --path client 2>&1 | tail -5
```

Expected: 无 `ERROR`/`SCRIPT ERROR` 行，进程退出码 0。（首次运行会生成 `client/.godot/` 缓存，已被 gitignore。）

- [ ] **Step 6: Commit**

```bash
git add client .gitignore
git commit -m "chore: scaffold godot client project"
```

---

### Task 2: Session autoload（会话持久化）

**Files:**
- Create: `client/autoload/session.gd`
- Create: `client/tests/test_session.gd`
- Modify: `client/project.godot`（注册 autoload）

**Interfaces:**
- Consumes: 无
- Produces: autoload `Session`，方法 `is_logged_in() -> bool`、`set_session(token: String, user: Dictionary)`、`set_user(user: Dictionary)`、`clear()`、`load_from_disk()`；属性 `token: String`、`user: Dictionary`。后续任务经全局名 `Session` 使用。

- [ ] **Step 1: 写失败测试 `client/tests/test_session.gd`**

```gdscript
extends SceneTree
## godot --headless --path client -s res://tests/test_session.gd

func _fail(msg: String) -> void:
	push_error("FAIL: " + msg)
	quit(1)

func _init() -> void:
	var script := load("res://autoload/session.gd")
	# 干净起点
	var s0: Node = script.new()
	s0.clear()

	# 1) 无会话时未登录
	var s1: Node = script.new()
	s1.load_from_disk()
	if s1.is_logged_in():
		_fail("empty state should not be logged in")

	# 2) set_session 落盘后，新实例可读回（模拟重启）
	var user := {"id": 7, "email": "a@b.c", "name": "n", "avatar_color": "#123456", "has_password": true}
	s1.set_session("tok123", user)
	var s2: Node = script.new()
	s2.load_from_disk()
	if not s2.is_logged_in() or s2.token != "tok123":
		_fail("token should survive restart")
	if String(s2.user["email"]) != "a@b.c" or int(s2.user["id"]) != 7:
		_fail("user should roundtrip, got %s" % [s2.user])

	# 3) set_user 只更新用户
	s2.set_user({"id": 7, "email": "x@y.z", "name": "m", "avatar_color": "#000000", "has_password": false})
	var s3: Node = script.new()
	s3.load_from_disk()
	if String(s3.user["email"]) != "x@y.z" or s3.token != "tok123":
		_fail("set_user must keep token and update user")

	# 4) clear 后回到未登录
	s3.clear()
	var s4: Node = script.new()
	s4.load_from_disk()
	if s4.is_logged_in():
		_fail("clear should log out")

	print("test_session OK")
	quit(0)
```

- [ ] **Step 2: 跑测试确认失败**

```bash
godot --headless --path client -s res://tests/test_session.gd 2>&1 | tail -5
```

Expected: FAIL（`res://autoload/session.gd` 不存在，加载报错），退出码非 0。

- [ ] **Step 3: 写 `client/autoload/session.gd`**

```gdscript
extends Node
## 会话：token+user 持久化到 user://session.json
## （Web 导出下 user:// 映射 IndexedDB，桌面版为本地文件，代码两端通用）

const SESSION_FILE := "session.json"

var token := ""
var user: Dictionary = {}

func is_logged_in() -> bool:
	return token != ""

func set_session(t: String, u: Dictionary) -> void:
	token = t
	user = u
	_save()

func set_user(u: Dictionary) -> void:
	user = u
	_save()

func clear() -> void:
	token = ""
	user = {}
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + SESSION_FILE))

func load_from_disk() -> void:
	var f := FileAccess.open("user://" + SESSION_FILE, FileAccess.READ)
	if f == null:
		return
	var text := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) == TYPE_DICTIONARY and String(parsed.get("token", "")) != "":
		token = String(parsed["token"])
		user = parsed.get("user", {})

func _ready() -> void:
	load_from_disk()

func _save() -> void:
	var f := FileAccess.open("user://" + SESSION_FILE, FileAccess.WRITE)
	if f == null:
		push_error("session save failed: %d" % FileAccess.get_open_error())
		return
	f.store_string(JSON.stringify({"token": token, "user": user}))
	f.close()
```

- [ ] **Step 4: 注册 autoload**

`client/project.godot` 的 `[application]` 段之后追加：

```ini
[autoload]

Session="*res://autoload/session.gd"
```

- [ ] **Step 5: 跑测试确认通过**

```bash
godot --headless --path client -s res://tests/test_session.gd 2>&1 | tail -3
```

Expected: `test_session OK`，退出码 0。

- [ ] **Step 6: Commit**

```bash
git add client/autoload/session.gd client/tests/test_session.gd client/project.godot
git commit -m "feat: add session persistence autoload"
```

---

### Task 3: SceneManager autoload（场景路由 + 守卫）与场景占位

**Files:**
- Create: `client/autoload/scene_manager.gd`
- Create: `client/scenes/auth/login.tscn`、`client/scenes/auth/register.tscn`、`client/scenes/home/home.tscn`、`client/scenes/game/table.tscn`（占位根节点+脚本，Task 6/7/9 填充）
- Create: `client/tests/test_scene_manager.gd`
- Modify: `client/project.godot`（注册 autoload）

**Interfaces:**
- Consumes: `Session.is_logged_in()`（Task 2）
- Produces: autoload `SceneManager`，方法 `goto(scene_name: String) -> void`、`current() -> String`；静态 `decide_target(scene_name: String, logged_in: bool) -> String`。合法场景名：`boot`/`login`/`register`/`home`/`game`。

- [ ] **Step 1: 建 4 个占位场景**

每个场景同构，以 login 为例。`client/scenes/auth/login.tscn`：

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scenes/auth/login.gd" id="1"]

[node name="Login" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
script = ExtResource("1")
```

`client/scenes/auth/login.gd`（占位，Task 6 重写）：

```gdscript
extends Control
## 登录场景（占位，Task 6 实现）

func _ready() -> void:
	var label := Label.new()
	label.text = "LOGIN (stub)"
	label.set_anchors_preset(Control.PRESET_CENTER)
	add_child(label)
```

同样方式创建：`register.tscn`+`register.gd`（节点名 `Register`，文案 `REGISTER (stub)`，目录 `client/scenes/auth/`）、`home.tscn`+`home.gd`（`HOME (stub)`，`client/scenes/home/`）、`table.tscn`+`table.gd`（`GAME TABLE (stub)`，`client/scenes/game/`）。

- [ ] **Step 2: 写失败测试 `client/tests/test_scene_manager.gd`**

```gdscript
extends SceneTree
## godot --headless --path client -s res://tests/test_scene_manager.gd

func _fail(msg: String) -> void:
	push_error("FAIL: " + msg)
	quit(1)

func _init() -> void:
	var SM := load("res://autoload/scene_manager.gd")
	# 1) 守卫规则（照搬 src/router/index.ts:44-48）
	if SM.decide_target("home", false) != "login":
		_fail("guest -> home should go login")
	if SM.decide_target("game", false) != "login":
		_fail("guest -> game should go login")
	if SM.decide_target("login", true) != "home":
		_fail("logged-in -> login should go home")
	if SM.decide_target("register", true) != "home":
		_fail("logged-in -> register should go home")
	if SM.decide_target("home", true) != "home":
		_fail("logged-in -> home stays")
	if SM.decide_target("login", false) != "login":
		_fail("guest -> login stays")
	# 2) 场景表里每个路径都真实存在
	for scene_name in SM.SCENES:
		if not FileAccess.file_exists(SM.SCENES[scene_name]):
			_fail("missing scene file for %s: %s" % [scene_name, SM.SCENES[scene_name]])

	print("test_scene_manager OK")
	quit(0)
```

- [ ] **Step 3: 跑测试确认失败**

```bash
godot --headless --path client -s res://tests/test_scene_manager.gd 2>&1 | tail -5
```

Expected: FAIL（`scene_manager.gd` 不存在），退出码非 0。

- [ ] **Step 4: 写 `client/autoload/scene_manager.gd`**

```gdscript
extends Node
## 场景路由 + 登录守卫（对应 Vue 版 vue-router + beforeEach）

const SCENES := {
	"boot": "res://scenes/boot/boot.tscn",
	"login": "res://scenes/auth/login.tscn",
	"register": "res://scenes/auth/register.tscn",
	"home": "res://scenes/home/home.tscn",
	"game": "res://scenes/game/table.tscn",
}

const GUEST_ONLY := ["login", "register"]
const REQUIRES_AUTH := ["home", "game"]

var _current := "boot"

func current() -> String:
	return _current

static func decide_target(scene_name: String, logged_in: bool) -> String:
	if REQUIRES_AUTH.has(scene_name) and not logged_in:
		return "login"
	if GUEST_ONLY.has(scene_name) and logged_in:
		return "home"
	return scene_name

func goto(scene_name: String) -> void:
	assert(SCENES.has(scene_name), "unknown scene: %s" % scene_name)
	var target := decide_target(scene_name, Session.is_logged_in())
	get_tree().change_scene_to_file(SCENES[target])
	_current = target
```

- [ ] **Step 5: 注册 autoload**

`client/project.godot` 的 `[autoload]` 段追加一行（Session 之后）：

```ini
SceneManager="*res://autoload/scene_manager.gd"
```

- [ ] **Step 6: 跑测试确认通过**

```bash
godot --headless --path client -s res://tests/test_scene_manager.gd 2>&1 | tail -3
```

Expected: `test_scene_manager OK`，退出码 0。

- [ ] **Step 7: Commit**

```bash
git add client/autoload/scene_manager.gd client/scenes client/tests/test_scene_manager.gd client/project.godot
git commit -m "feat: add scene manager with auth guards"
```

---

### Task 4: Http autoload（HTTP 层 + 错误映射）

**Files:**
- Create: `client/scripts/api/http.gd`
- Create: `client/tests/test_http.gd`
- Modify: `client/project.godot`（注册 autoload，脚本位置按规格 §4 放 `scripts/api/`）

**Interfaces:**
- Consumes: `Session.token`、`Session.clear()`（Task 2）、`SceneManager.goto()`（Task 3）
- Produces: autoload `Http`，异步方法 `request_json(method: int, url: String, body: Dictionary = {}) -> Dictionary`、`post_json(path: String, body: Dictionary = {}) -> Dictionary`、`get_json(path: String) -> Dictionary`；静态 `message_for(code: int, fallback: String = "") -> String`。返回值统一为 `{"ok": true, "data": <后端 JSON>}` 或 `{"ok": false, "code": int, "error": String}`。`post_json/get_json` 的 path 相对 `http://localhost:8888/api/v1`。

- [ ] **Step 1: 写失败测试 `client/tests/test_http.gd`**

```gdscript
extends SceneTree
## godot --headless --path client -s res://tests/test_http.gd

func _fail(msg: String) -> void:
	push_error("FAIL: " + msg)
	quit(1)

func _init() -> void:
	var Http := load("res://scripts/api/http.gd")
	# 1) 错误码 → 中文文案（照搬 src/api/http.ts:8-16）
	var cases := {
		100001: "输入格式有误，请检查",
		100002: "邀请码无效",
		100003: "该邮箱已注册",
		100004: "邮箱或密码错误",
		100005: "该账号未设置密码，请用邀请码登录",
		100006: "尝试过于频繁，请 10 分钟后再试",
		401: "登录已过期，请重新登录",
	}
	for code in cases:
		if Http.message_for(code) != cases[code]:
			_fail("message_for(%d) wrong" % code)
	# 2) 未知码回退
	if Http.message_for(999999, "后端消息") != "后端消息":
		_fail("unknown code should use fallback")
	if Http.message_for(999999, "") != "服务异常，请稍后重试":
		_fail("unknown code without fallback should use default")

	print("test_http OK")
	quit(0)
```

- [ ] **Step 2: 跑测试确认失败**

```bash
godot --headless --path client -s res://tests/test_http.gd 2>&1 | tail -5
```

Expected: FAIL（`http.gd` 不存在），退出码非 0。

- [ ] **Step 3: 写 `client/scripts/api/http.gd`**

```gdscript
extends Node
## HTTP 层：封装 HTTPRequest（对应 Vue 版 axios 实例 + 拦截器）
## 业务错误约定：HTTP 200 + {code != 0, message}；HTTP 401 清会话回登录

const USER_BASE := "http://localhost:8888/api/v1"
const GAME_BASE := "http://localhost:8890/api/v1"
const TIMEOUT_SECONDS := 10.0

const ERR_MESSAGES := {
	100001: "输入格式有误，请检查",
	100002: "邀请码无效",
	100003: "该邮箱已注册",
	100004: "邮箱或密码错误",
	100005: "该账号未设置密码，请用邀请码登录",
	100006: "尝试过于频繁，请 10 分钟后再试",
	401: "登录已过期，请重新登录",
}

static func message_for(code: int, fallback: String = "") -> String:
	if ERR_MESSAGES.has(code):
		return ERR_MESSAGES[code]
	if fallback != "":
		return fallback
	return "服务异常，请稍后重试"

func post_json(path: String, body: Dictionary = {}) -> Dictionary:
	return await request_json(HTTPClient.METHOD_POST, USER_BASE + path, body)

func get_json(path: String) -> Dictionary:
	return await request_json(HTTPClient.METHOD_GET, USER_BASE + path)

func request_json(method: int, url: String, body: Dictionary = {}) -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = TIMEOUT_SECONDS
	add_child(http)
	# 经节点路径取 autoload（-s 测试模式下裸 autoload 标识符无法编译，
	# 与 scene_manager.gd 同一惯用法；应用运行时语义等价）
	var session := get_node_or_null("/root/Session")
	var token := String(session.token) if session != null else ""
	var headers := PackedStringArray(["Content-Type: application/json"])
	if token != "":
		headers.append("Authorization: Bearer " + token)
	var payload := JSON.stringify(body) if method != HTTPClient.METHOD_GET else ""
	var err := http.request(method, url, headers, payload)
	if err != OK:
		http.queue_free()
		return {"ok": false, "code": -1, "error": "网络异常，请稍后重试"}
	var result: Array = await http.request_completed
	http.queue_free()
	if result[0] != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "code": -1, "error": "网络异常，请稍后重试"}
	var status: int = result[1]
	var text: String = (result[3] as PackedByteArray).get_string_from_utf8()
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		data = {}
	if status == 401:
		if session != null:
			session.clear()
			var scene_manager := get_node_or_null("/root/SceneManager")
			if scene_manager != null:
				scene_manager.goto("login")
		return {"ok": false, "code": 401, "error": message_for(401)}
	if status != 200:
		return {"ok": false, "code": -1, "error": message_for(int(data.get("code", -999)), String(data.get("message", "")))}
	var biz_code := int(data.get("code", 0))
	if biz_code != 0:
		return {"ok": false, "code": biz_code, "error": message_for(biz_code, String(data.get("message", "")))}
	return {"ok": true, "data": data}
```

- [ ] **Step 4: 注册 autoload**

`[autoload]` 段追加：

```ini
Http="*res://scripts/api/http.gd"
```

- [ ] **Step 5: 跑测试确认通过**

```bash
godot --headless --path client -s res://tests/test_http.gd 2>&1 | tail -3
```

Expected: `test_http OK`，退出码 0。

- [ ] **Step 6: Commit**

```bash
git add client/scripts/api/http.gd client/tests/test_http.gd client/project.godot
git commit -m "feat: add http layer with error mapping"
```

---

### Task 5: AuthApi autoload（认证接口）与输入校验

**Files:**
- Create: `client/scripts/api/auth_api.gd`
- Create: `client/scripts/ui/validate.gd`
- Create: `client/tests/test_validate.gd`
- Modify: `client/project.godot`（注册 autoload）

**Interfaces:**
- Consumes: `Http.post_json/get_json`（Task 4）
- Produces: autoload `AuthApi`，异步方法 `password_login(email, password) -> Dictionary`、`invite_login(email, invite_code) -> Dictionary`、`register(email, password, invite_code) -> Dictionary`、`logout() -> Dictionary`、`me() -> Dictionary`（返回 Http 统一结构）；`class_name Validate`，静态 `valid_email(v: String) -> bool`、`valid_password(pw: String) -> bool`。

- [ ] **Step 1: 写失败测试 `client/tests/test_validate.gd`**

```gdscript
extends SceneTree
## godot --headless --path client -s res://tests/test_validate.gd

func _fail(msg: String) -> void:
	push_error("FAIL: " + msg)
	quit(1)

func _init() -> void:
	var V := load("res://scripts/ui/validate.gd")
	# 邮箱正则 ^[^@\s]+@[^@\s]+\.[^@\s]+$（先 trim）
	var good := ["a@b.c", "  a@b.c  ", "user.name+tag@sub.domain.org"]
	var bad := ["", "ab.c", "a@b", "a b@c.d", "a@b@c.d"]
	for e in good:
		if not V.valid_email(e):
			_fail("should accept email: '%s'" % e)
	for e in bad:
		if V.valid_email(e):
			_fail("should reject email: '%s'" % e)
	# 密码 >= 8 位
	if V.valid_password("1234567"):
		_fail("7-char password should be invalid")
	if not V.valid_password("12345678"):
		_fail("8-char password should be valid")

	print("test_validate OK")
	quit(0)
```

- [ ] **Step 2: 跑测试确认失败**

```bash
godot --headless --path client -s res://tests/test_validate.gd 2>&1 | tail -5
```

Expected: FAIL（`validate.gd` 不存在），退出码非 0。

- [ ] **Step 3: 写 `client/scripts/ui/validate.gd`**

```gdscript
class_name Validate
## 输入校验（照搬 src/utils/validate.ts）

static var _email_re := RegEx.create_from_string("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")

static func valid_email(v: String) -> bool:
	return _email_re.search(v.strip_edges()) != null

static func valid_password(pw: String) -> bool:
	return pw.length() >= 8
```

- [ ] **Step 4: 写 `client/scripts/api/auth_api.gd`**

```gdscript
extends Node
## 认证接口（契约照搬 src/api/auth.ts，返回 Http 统一结构）

func password_login(email: String, password: String) -> Dictionary:
	return await Http.post_json("/auth/login", {"email": email, "password": password})

func invite_login(email: String, invite_code: String) -> Dictionary:
	return await Http.post_json("/auth/invite-login", {"email": email, "invite_code": invite_code})

func register(email: String, password: String, invite_code: String) -> Dictionary:
	return await Http.post_json("/auth/register", {"email": email, "password": password, "invite_code": invite_code})

func logout() -> Dictionary:
	return await Http.post_json("/auth/logout")

func me() -> Dictionary:
	return await Http.get_json("/users/me")
```

- [ ] **Step 5: 注册 autoload 并跑全部测试**

`[autoload]` 段追加：

```ini
AuthApi="*res://scripts/api/auth_api.gd"
```

```bash
godot --headless --path client -s res://tests/test_validate.gd 2>&1 | tail -3
godot --headless --path client -s res://tests/test_session.gd 2>&1 | tail -1
godot --headless --path client -s res://tests/test_scene_manager.gd 2>&1 | tail -1
godot --headless --path client -s res://tests/test_http.gd 2>&1 | tail -1
```

Expected: 四行均 OK，退出码 0。

- [ ] **Step 6: Commit**

```bash
git add client/scripts/api/auth_api.gd client/scripts/ui/validate.gd client/tests/test_validate.gd client/project.godot
git commit -m "feat: add auth api client and input validation"
```

---

### Task 6: 登录场景（密码/邀请码双模式）

**Files:**
- Modify: `client/scenes/auth/login.gd`（整体重写占位实现；`login.tscn` 结构不变，仍为根 Control + 脚本）

**Interfaces:**
- Consumes: `Validate.valid_email/valid_password`、`AuthApi.password_login/invite_login`、`Session.set_session`、`SceneManager.goto`
- Produces: 登录功能页；`SceneManager` 场景名 `login`（Task 3 已注册）

- [ ] **Step 1: 重写 `client/scenes/auth/login.gd`**

```gdscript
extends Control
## 登录场景：密码 / 邀请码双模式（功能对齐 Vue 版 LoginView，M0 占位视觉）

var _mode := "password"  # "password" | "invite"
var _email: LineEdit
var _secret: LineEdit
var _secret_label: Label
var _error: Label
var _submit: Button
var _switch: Button

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(360, 0)
	center.add_child(box)

	var title := Label.new()
	title.text = "CTHULHU POKER"
	title.add_theme_font_size_override("font_size", 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var email_label := Label.new()
	email_label.text = "邮箱"
	box.add_child(email_label)
	_email = LineEdit.new()
	_email.placeholder_text = "you@example.com"
	box.add_child(_email)

	_secret_label = Label.new()
	_secret_label.text = "密码"
	box.add_child(_secret_label)
	_secret = LineEdit.new()
	_secret.secret = true
	box.add_child(_secret)

	_error = Label.new()
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.add_theme_color_override("font_color", Color(0.9, 0.3, 0.3))
	_error.custom_minimum_size = Vector2(360, 20)
	box.add_child(_error)

	_submit = Button.new()
	_submit.text = "登录"
	_submit.pressed.connect(_on_submit)
	box.add_child(_submit)

	_switch = Button.new()
	_switch.text = "使用邀请码登录"
	_switch.pressed.connect(_on_switch)
	box.add_child(_switch)

	var to_register := Button.new()
	to_register.text = "没有账号？注册"
	to_register.pressed.connect(func() -> void: SceneManager.goto("register"))
	box.add_child(to_register)

func _on_switch() -> void:
	_mode = "invite" if _mode == "password" else "password"
	_secret.text = ""
	_secret.secret = _mode == "password"
	_secret_label.text = "密码" if _mode == "password" else "邀请码"
	_switch.text = "使用邀请码登录" if _mode == "password" else "使用密码登录"
	_error.text = ""

func _on_submit() -> void:
	_error.text = ""
	var email := _email.text.strip_edges()
	if not Validate.valid_email(email):
		_error.text = "邮箱格式有误"
		return
	if _mode == "password" and not Validate.valid_password(_secret.text):
		_error.text = "密码至少 8 位"
		return
	if _mode == "invite" and _secret.text.strip_edges() == "":
		_error.text = "请输入邀请码"
		return
	_submit.disabled = true
	var resp: Dictionary
	if _mode == "password":
		resp = await AuthApi.password_login(email, _secret.text)
	else:
		resp = await AuthApi.invite_login(email, _secret.text.strip_edges())
	_submit.disabled = false
	if not resp.ok:
		_error.text = resp.error
		return
	Session.set_session(resp.data.token, resp.data.user)
	SceneManager.goto("home")
```

- [ ] **Step 2: 手工冒烟（无后端路径）**

```bash
godot --path client
```

Expected: 窗口显示登录表单；模式切换按钮在"密码/邀请码"间切换文案与掩码；空提交/坏邮箱出现红色提示；后端未启动时提交显示"网络异常，请稍后重试"。按 Cmd+Q 退出。

- [ ] **Step 3: Commit**

```bash
git add client/scenes/auth/login.gd
git commit -m "feat: add login scene with password and invite modes"
```

---

### Task 7: 注册场景

**Files:**
- Modify: `client/scenes/auth/register.gd`（整体重写占位实现）

**Interfaces:**
- Consumes: `Validate`、`AuthApi.register`、`Session.set_session`、`SceneManager.goto`
- Produces: 注册功能页

- [ ] **Step 1: 重写 `client/scenes/auth/register.gd`**

```gdscript
extends Control
## 注册场景：邮箱 + 密码 + 邀请码（契约同 Vue 版 RegisterForm，M0 占位视觉）

var _email: LineEdit
var _password: LineEdit
var _invite: LineEdit
var _error: Label
var _submit: Button

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(360, 0)
	center.add_child(box)

	var title := Label.new()
	title.text = "注册"
	title.add_theme_font_size_override("font_size", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	_email = _field(box, "邮箱", "you@example.com", false)
	_password = _field(box, "密码（至少 8 位）", "", true)
	_invite = _field(box, "邀请码", "", false)

	_error = Label.new()
	_error.add_theme_color_override("font_color", Color(0.9, 0.3, 0.3))
	_error.custom_minimum_size = Vector2(360, 20)
	box.add_child(_error)

	_submit = Button.new()
	_submit.text = "注册并进入"
	_submit.pressed.connect(_on_submit)
	box.add_child(_submit)

	var back := Button.new()
	back.text = "已有账号？返回登录"
	back.pressed.connect(func() -> void: SceneManager.goto("login"))
	box.add_child(back)

func _field(box: VBoxContainer, label_text: String, placeholder: String, secret: bool) -> LineEdit:
	var l := Label.new()
	l.text = label_text
	box.add_child(l)
	var e := LineEdit.new()
	e.placeholder_text = placeholder
	e.secret = secret
	box.add_child(e)
	return e

func _on_submit() -> void:
	_error.text = ""
	var email := _email.text.strip_edges()
	var invite := _invite.text.strip_edges()
	if not Validate.valid_email(email):
		_error.text = "邮箱格式有误"
		return
	if not Validate.valid_password(_password.text):
		_error.text = "密码至少 8 位"
		return
	if invite == "":
		_error.text = "请输入邀请码"
		return
	_submit.disabled = true
	var resp := await AuthApi.register(email, _password.text, invite)
	_submit.disabled = false
	if not resp.ok:
		_error.text = resp.error
		return
	Session.set_session(resp.data.token, resp.data.user)
	SceneManager.goto("home")
```

- [ ] **Step 2: 手工冒烟**

```bash
godot --path client
```

（从登录页点"没有账号？注册"进入）Expected: 三字段表单；空邀请码/短密码有红字提示；返回按钮回登录页。

- [ ] **Step 3: Commit**

```bash
git add client/scenes/auth/register.gd
git commit -m "feat: add register scene"
```

---

### Task 8: Boot 启动分流

**Files:**
- Modify: `client/scenes/boot/boot.gd`（重写占位实现）

**Interfaces:**
- Consumes: `Session.is_logged_in/load_from_disk`、`AuthApi.me`、`SceneManager.goto`
- Produces: 应用入口逻辑：有会话先验证 `me()`，通过进 home，否则进 login

- [ ] **Step 1: 重写 `client/scenes/boot/boot.gd`**

```gdscript
extends Control
## 启动场景：遮加载 + 会话分流（有 token 先 /users/me 验证，401 由 Http 层统一清会话跳登录）

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var label := Label.new()
	label.text = "CTHULHU POKER"
	label.add_theme_font_size_override("font_size", 48)
	label.set_anchors_preset(Control.PRESET_CENTER)
	add_child(label)

	# 等一帧让启动画面渲染出来，再分流
	await get_tree().process_frame
	if Session.is_logged_in():
		var resp := await AuthApi.me()
		if resp.ok:
			Session.set_user(resp.data.user)
			SceneManager.goto("home")
			return
		if resp.code == 401:
			return  # Http 层已清会话并跳转 login
	SceneManager.goto("login")
```

- [ ] **Step 2: 手工冒烟**

```bash
godot --path client
```

Expected（后端未启动时）：无 `user://session.json` → 落在登录页；若手工造过会话文件（Task 6 登录成功后重启应用）→ me() 网络失败回登录页。

- [ ] **Step 3: Commit**

```bash
git add client/scenes/boot/boot.gd
git commit -m "feat: add boot flow with session check"
```

---

### Task 9: Home 占位页（登出闭环）

**Files:**
- Modify: `client/scenes/home/home.gd`（重写占位实现）

**Interfaces:**
- Consumes: `Session.user/clear`、`AuthApi.logout`、`SceneManager.goto`
- Produces: M0 主页占位（顶栏用户邮箱 + 登出）；完整主页属 M1 计划

- [ ] **Step 1: 重写 `client/scenes/home/home.gd`**

```gdscript
extends Control
## 主页占位（M0：显示当前用户 + 登出；M1 计划做顶栏/Hero/特性卡/Footer）

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	center.add_child(box)

	var hello := Label.new()
	hello.text = "欢迎，%s" % String(Session.user.get("email", ""))
	box.add_child(hello)

	var logout := Button.new()
	logout.text = "登出"
	logout.pressed.connect(_on_logout)
	box.add_child(logout)

func _on_logout() -> void:
	await AuthApi.logout()  # 结果不敏感：本地会话必清
	Session.clear()
	SceneManager.goto("login")
```

- [ ] **Step 2: 手工冒烟**

```bash
godot --path client
```

Expected: 登录成功后落在 home，显示邮箱；登出回登录页；登出后再点浏览器式"返回"不可达（Godot 无历史栈，守卫由 goto 保证）。

- [ ] **Step 3: Commit**

```bash
git add client/scenes/home/home.gd
git commit -m "feat: add home stub with logout"
```

---

### Task 10: 联调验收 + README

**Files:**
- Modify: `README.md`

**Interfaces:**
- Consumes: 全部前序任务
- Produces: M0 验收通过的工程与文档

- [ ] **Step 1: 启动后端**

```bash
cd /Users/dn/user && make up && make run
```

有效邀请码见 `/Users/dn/user/etc/user-api.yaml` 的 `InviteCodes`。

- [ ] **Step 2: 全量跑单测**

```bash
for t in test_session test_scene_manager test_http test_validate; do
	godot --headless --path client -s res://tests/$t.gd || echo "FAILED: $t"
done
```

Expected: 无 `FAILED` 行。

- [ ] **Step 3: 手工验收清单（`godot --path client`）**

逐项确认：
1. 全新状态启动 → 登录页
2. 切到邀请码模式，用有效邀请码 + 未注册邮箱登录 → 落 home，显示邮箱（`is_new_user` 流程）
3. 登出 → 回登录页；用刚才邮箱 + 密码模式登录（若后端为邀请码用户生成过密码；否则跳过）
4. 错误密码登录 → 红字"邮箱或密码错误"（100004 映射生效）
5. 错误邀请码 → "邀请码无效"（100002）
6. 重复邮箱注册 → "该邮箱已注册"（100003）
7. 登录成功后完全退出应用重开（`godot --path client`）→ boot 验证 me() 直达 home（会话持久化生效）
8. 手工改坏 `user://session.json`（或用后端使 token 失效）→ 重开应用回登录页

- [ ] **Step 4: 更新 `README.md`**

在现有 README 适当位置追加（保持原有结构，Vue 部分注明已冻结）：

````markdown
## Godot 客户端（M0，进行中）

前端迁移至 Godot 4（设计见 `docs/superpowers/specs/2026-08-20-godot-frontend-design.md`），Vue 版冻结不再加功能。

```bash
godot --path client   # 打开/运行客户端（编辑器内 F5 运行）
```

单测（headless 断言脚本）：

```bash
for t in test_session test_scene_manager test_http test_validate; do
	godot --headless --path client -s res://tests/$t.gd
done
```
````

- [ ] **Step 5: Commit**

```bash
git add README.md
git commit -m "docs: document godot client usage"
```
