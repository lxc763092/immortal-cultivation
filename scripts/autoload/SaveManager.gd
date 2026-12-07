extends Node

# 存档管理器（带版本迁移）

const SAVE_PATH = "user://save_game.json"
const SAVE_VERSION = 2

signal save_completed(ok)
signal load_completed(ok)

func has_save():
    var file = File.new()
    return file.file_exists(SAVE_PATH)

func save_game():
    var gs = get_node("/root/GameState")
    var data = gs.to_dict()
    data["version"] = SAVE_VERSION
    data["timestamp"] = OS.get_unix_time()
    var file = File.new()
    var ok = false
    if file.open(SAVE_PATH, File.WRITE) == OK:
        file.store_string(to_json(data))
        file.close()
        ok = true
    emit_signal("save_completed", ok)
    return ok

func load_game():
    var file = File.new()
    if not file.file_exists(SAVE_PATH):
        emit_signal("load_completed", false)
        return false
    if file.open(SAVE_PATH, File.READ) != OK:
        emit_signal("load_completed", false)
        return false
    var text = file.get_as_text()
    file.close()
    var json = JSON.parse(text)
    if json.error != OK:
        emit_signal("load_completed", false)
        return false
    var data = json.result
    if typeof(data) != TYPE_DICTIONARY:
        emit_signal("load_completed", false)
        return false
    data = _migrate(data)
    get_node("/root/GameState").from_dict(data)
    emit_signal("load_completed", true)
    return true

func delete_save():
    var dir = Directory.new()
    if dir.file_exists(SAVE_PATH):
        dir.remove(SAVE_PATH)

func _migrate(data):
    var v = int(data.get("version", 1))
    if v < 2:
        # v1 无战斗/经济字段，补默认值
        data["player_hp"] = data.get("player_hp", 100)
        data["player_hp_max"] = data.get("player_hp_max", 100)
        data["player_mp"] = data.get("player_mp", 50)
        data["player_mp_max"] = data.get("player_mp_max", 50)
        data["spirit_stones"] = data.get("spirit_stones", 500)
        data["exp"] = data.get("exp", 0)
        data["version"] = 2
    return data
