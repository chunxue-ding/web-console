extends Control
## 注册场景（占位，Task 7 实现）

func _ready() -> void:
	var label := Label.new()
	label.text = "REGISTER (stub)"
	label.set_anchors_preset(Control.PRESET_CENTER)
	add_child(label)
