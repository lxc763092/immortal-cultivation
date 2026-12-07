extends Node

# 道德管理器（Godot 4，与 GameState.morality 同步）

signal morality_changed(new_value)

func add_morality(delta: int) -> void:
	var gs := get_node("/root/GameState")
	gs.set_morality(gs.morality + delta)
	morality_changed.emit(gs.morality)

func get_morality_level() -> String:
	var m := int(get_node("/root/GameState").morality)
	if m >= 80:
		return "纯善"
	if m >= 60:
		return "善良"
	if m >= 40:
		return "中立"
	if m >= 20:
		return "邪修"
	return "魔修"
