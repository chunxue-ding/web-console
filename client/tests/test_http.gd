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
