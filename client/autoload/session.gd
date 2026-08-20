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
