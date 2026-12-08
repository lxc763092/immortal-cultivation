extends Node

# 存档管理器（Godot 4：FileAccess / JSON，带版本迁移 + 音频设置）

const SAVE_PATH := "user://save_game.json"
const AUDIO_SETTINGS_PATH := "user://audio_settings.json"
const SAVE_VERSION := 2

signal save_completed(ok)
signal load_completed(ok)

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> bool:
	var data: Dictionary = get_node("/root/GameState").to_dict()
	data["version"] = SAVE_VERSION
	data["timestamp"] = Time.get_unix_time_from_system()
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		save_completed.emit(false)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	save_completed.emit(true)
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		load_completed.emit(false)
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		load_completed.emit(false)
		return false
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		load_completed.emit(false)
		return false
	get_node("/root/GameState").from_dict(_migrate(parsed))
	load_completed.emit(true)
	return true

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

func get_audio_settings() -> Dictionary:
	var file := FileAccess.open(AUDIO_SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return {"master": 1.0, "music": 0.7, "sfx": 0.8}
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {"master": 1.0, "music": 0.7, "sfx": 0.8}

func set_audio_settings(data: Dictionary) -> void:
	var file := FileAccess.open(AUDIO_SETTINGS_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func _migrate(data: Dictionary) -> Dictionary:
	var v := int(data.get("version", 1))
	if v < 2:
		data["player_hp"] = data.get("player_hp", 100)
		data["player_hp_max"] = data.get("player_hp_max", 100)
		data["player_mp"] = data.get("player_mp", 50)
		data["player_mp_max"] = data.get("player_mp_max", 50)
		data["spirit_stones"] = data.get("spirit_stones", 500)
		data["exp"] = data.get("exp", 0)
		data["version"] = 2
	return data
