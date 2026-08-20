extends Control
## 登录场景（占位，Task 6 实现）

func _ready() -> void:
	var label := Label.new()
	label.text = "LOGIN (stub)"
	label.set_anchors_preset(Control.PRESET_CENTER)
	add_child(label)
