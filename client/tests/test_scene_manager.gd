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
