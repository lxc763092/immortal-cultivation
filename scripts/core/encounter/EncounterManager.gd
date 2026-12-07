extends Node

# 奇遇管理器（GDScript 3 语法，数据来自 data/encounters.json）

signal encounter_triggered(encounter)

const ENCOUNTER_DATA_PATH = "res://data/encounters.json"
const CAVE_LOCATIONS = ["cave", "ruins", "ancient_site"]

var encounter_table = []
var cooldown = 0

func _ready():
    load_encounters()

func load_encounters():
    var file = File.new()
    if not file.file_exists(ENCOUNTER_DATA_PATH):
        push_error("缺少奇遇数据: " + ENCOUNTER_DATA_PATH)
        return
    if file.open(ENCOUNTER_DATA_PATH, File.READ) != OK:
        push_error("无法打开奇遇数据")
        return
    var text = file.get_as_text()
    file.close()
    var json = JSON.parse(text)
    if json.error != OK:
        push_error("奇遇 JSON 解析失败: " + str(json.error_line))
        return
    var data = json.result
    if typeof(data) != TYPE_DICTIONARY or not data.has("encounters"):
        push_error("奇遇数据顶层必须是 {encounters:[...]}")
        return
    encounter_table = data["encounters"]

func check_encounter(steps_moved, location, time_of_day, blood_power):
    if cooldown > 0:
        cooldown -= 1
        return {}
    var chance = 0.05
    if CAVE_LOCATIONS.has(location):
        chance = 0.20
    if time_of_day == "night" and blood_power > 50.0:
        chance += 0.50
    if randf() < chance:
        cooldown = 10
        return pick_encounter(location, blood_power)
    return {}

func pick_encounter(location, blood_power):
    var gs = get_node("/root/GameState")
    var valid = []
    for enc in encounter_table:
        var cond = enc.get("trigger_conditions", {})
        if int(cond.get("min_realm", 0)) > int(gs.realm):
            continue
        if cond.has("blood_power") and blood_power < float(cond["blood_power"]):
            continue
        if cond.has("location") and cond["location"] != "" and cond["location"] != location:
            continue
        valid.append(enc)
    if valid.empty():
        return {}
    var picked = valid[randi() % valid.size()]
    emit_signal("encounter_triggered", picked)
    return picked

func resolve_choice(encounter, choice_index):
    if typeof(encounter) != TYPE_DICTIONARY:
        return {}
    var choices = encounter.get("choices", [])
    if choice_index < 0 or choice_index >= choices.size():
        return {}
    var choice = choices[choice_index]
    var result_key = choice.get("result", "nothing")
    var rewards = encounter.get("rewards", {})
    var reward = rewards.get(result_key, {})
    _apply_reward(reward)
    return {"choice": choice.get("text", ""), "result": result_key, "reward": reward}

func _apply_reward(reward):
    if typeof(reward) != TYPE_DICTIONARY:
        return
    var gs = get_node("/root/GameState")
    var inv = get_node("/root/InventoryManager")
    if reward.has("item"):
        inv.add_item(reward["item"], int(reward.get("count", 1)))
    if reward.has("exp"):
        gs.add_exp(int(reward["exp"]))
    if reward.has("morality"):
        gs.set_morality(int(gs.morality) + int(reward["morality"]))
    if reward.has("hp"):
        gs.player_hp = int(min(gs.player_hp + int(reward["hp"]), gs.player_hp_max))
    if reward.has("mp"):
        gs.player_mp = int(min(gs.player_mp + int(reward["mp"]), gs.player_mp_max))
    if reward.has("blood_power"):
        gs.blood_power = min(gs.blood_power + float(reward["blood_power"]), 100.0)
