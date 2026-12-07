extends Node

# 奇遇管理器（Godot 4，数据来自 data/encounters.json）

signal encounter_triggered(encounter)

const ENCOUNTER_DATA_PATH := "res://data/encounters.json"
const CAVE_LOCATIONS := ["cave", "ruins", "ancient_site"]

var encounter_table: Array = []
var cooldown: int = 0

func _ready() -> void:
	load_encounters()

func load_encounters() -> void:
	if not FileAccess.file_exists(ENCOUNTER_DATA_PATH):
		push_error("缺少奇遇数据: " + ENCOUNTER_DATA_PATH)
		return
	var file := FileAccess.open(ENCOUNTER_DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("无法打开奇遇数据")
		return
	var text := file.get_as_text()
	file.close()
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY or not data.has("encounters"):
		push_error("奇遇数据顶层必须是 {encounters:[...]}")
		return
	encounter_table = data["encounters"]

func check_encounter(_steps_moved: int, location: String, time_of_day: String, blood_power: float) -> Dictionary:
	if cooldown > 0:
		cooldown -= 1
		return {}
	var chance := 0.05
	if CAVE_LOCATIONS.has(location):
		chance = 0.20
	if time_of_day == "night" and blood_power > 50.0:
		chance += 0.50
	if randf() < chance:
		cooldown = 10
		return pick_encounter(location, blood_power)
	return {}

func pick_encounter(location: String, blood_power: float) -> Dictionary:
	var gs := get_node("/root/GameState")
	var valid: Array = []
	for enc in encounter_table:
		var cond: Dictionary = enc.get("trigger_conditions", {})
		if int(cond.get("min_realm", 0)) > int(gs.realm):
			continue
		if cond.has("blood_power") and blood_power < float(cond["blood_power"]):
			continue
		if cond.has("location") and str(cond["location"]) != "" and str(cond["location"]) != location:
			continue
		valid.append(enc)
	if valid.is_empty():
		return {}
	var picked: Dictionary = valid[randi() % valid.size()]
	encounter_triggered.emit(picked)
	return picked

func resolve_choice(encounter: Dictionary, choice_index: int) -> Dictionary:
	var choices: Array = encounter.get("choices", [])
	if choice_index < 0 or choice_index >= choices.size():
		return {}
	var choice: Dictionary = choices[choice_index]
	var result_key := str(choice.get("result", "nothing"))
	var rewards: Dictionary = encounter.get("rewards", {})
	var reward: Dictionary = rewards.get(result_key, {})
	_apply_reward(reward)
	return {"choice": choice.get("text", ""), "result": result_key, "reward": reward}

func _apply_reward(reward: Dictionary) -> void:
	if reward.is_empty():
		return
	var gs := get_node("/root/GameState")
	var inv := get_node("/root/InventoryManager")
	if reward.has("item"):
		inv.add_item(str(reward["item"]), int(reward.get("count", 1)))
	if reward.has("exp"):
		gs.add_exp(int(reward["exp"]))
	if reward.has("morality"):
		gs.set_morality(gs.morality + int(reward["morality"]))
	if reward.has("hp"):
		gs.set_hp(gs.player_hp + int(reward["hp"]))
	if reward.has("mp"):
		gs.set_mp(gs.player_mp + int(reward["mp"]))
	if reward.has("blood_power"):
		gs.blood_power = minf(gs.blood_power + float(reward["blood_power"]), 100.0)
