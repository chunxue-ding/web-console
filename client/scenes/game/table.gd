extends Control
## 游戏牌桌场景（占位，Task 9 填充）

func _ready() -> void:
	var label := Label.new()
	label.text = "GAME TABLE (stub)"
	label.set_anchors_preset(Control.PRESET_CENTER)
	add_child(label)
