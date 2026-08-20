extends Control
## 主页场景（占位，Task 9 实现）

func _ready() -> void:
	var label := Label.new()
	label.text = "HOME (stub)"
	label.set_anchors_preset(Control.PRESET_CENTER)
	add_child(label)
