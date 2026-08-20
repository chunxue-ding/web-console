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
	var session: Node = get_node_or_null("/root/Session")
	var logged_in: bool = session != null and session.is_logged_in()
	var target := decide_target(scene_name, logged_in)
	get_tree().change_scene_to_file(SCENES[target])
	_current = target
