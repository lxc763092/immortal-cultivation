extends Node

const SAVE_PATH = "user://save_game.json"

func save_game():
    var gs = get_node("/root/GameState")
    var data = {
        "realm": gs.realm,
        "sub_realm": gs.sub_realm,
        "identity_level": gs.identity_level,
        "morality": gs.morality,
        "ling_power": gs.ling_power,
        "blood_power": gs.blood_power,
        "current_location": gs.current_location,
        "timestamp": OS.get_unix_time()
    }
    var file = File.new()
    file.open(SAVE_PATH, File.WRITE)
    if file.is_open():
        file.store_string(to_json(data))
        file.close()

func load_game():
    var gs = get_node("/root/GameState")
    var file = File.new()
    if not file.file_exists(SAVE_PATH):
        return false
    file.open(SAVE_PATH, File.READ)
    if file.is_open():
        var json = JSON.new()
        var err = json.parse(file.get_as_text())
        if err == OK:
            var data = json.data
            gs.realm = data.get("realm", 0)
            gs.sub_realm = data.get("sub_realm", 0)
            gs.identity_level = data.get("identity_level", 0)
            gs.morality = data.get("morality", 100)
            gs.ling_power = data.get("ling_power", 100.0)
            gs.blood_power = data.get("blood_power", 0.0)
            gs.current_location = data.get("current_location", "seven_mysteries")
            return true
    return false
