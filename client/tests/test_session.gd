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
