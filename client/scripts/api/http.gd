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
	var err := http.request(url, headers, method, payload)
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
