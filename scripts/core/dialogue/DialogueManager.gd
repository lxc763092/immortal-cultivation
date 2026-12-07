extends Node

# NPC 对话管理器（Godot 4，数据来自 data/npcs.json）

signal dialogue_started(npc_id)
signal dialogue_ended
signal choice_made(choice_id)
signal npc_relationship_changed(npc_id, delta)

const NPC_DATA_PATH := "res://data/npcs.json"

var npcs: Dictionary = {}
var current_npc: String = ""
var current_dialogue_id: String = ""
var dialogue_history: Array = []

func _ready() -> void:
	load_npcs()

func load_npcs() -> void:
	if not FileAccess.file_exists(NPC_DATA_PATH):
		push_error("缺少 NPC 数据文件: " + NPC_DATA_PATH)
		return
	var file := FileAccess.open(NPC_DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("无法打开 NPC 数据文件")
		return
	var text := file.get_as_text()
	file.close()
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY or not data.has("npcs"):
		push_error("NPC 数据顶层必须是 {npcs:[...]}")
		return
	npcs.clear()
	for npc in data["npcs"]:
		if npc.has("id"):
			npcs[npc["id"]] = npc

func start_dialogue(npc_id: String) -> bool:
	if not npcs.has(npc_id):
		return false
	current_npc = npc_id
	current_dialogue_id = str(npcs[npc_id].get("default_dialogue", "greeting"))
	dialogue_history.clear()
	dialogue_started.emit(npc_id)
	return true

func get_current_text() -> String:
	if current_npc == "" or current_dialogue_id == "":
		return ""
	var d: Dictionary = npcs[current_npc].get("dialogues", {})
	if not d.has(current_dialogue_id):
		return ""
	return str(d[current_dialogue_id].get("text", ""))

func get_current_choices() -> Array:
	if current_npc == "" or current_dialogue_id == "":
		return []
	var d: Dictionary = npcs[current_npc].get("dialogues", {})
	if not d.has(current_dialogue_id):
		return []
	return d[current_dialogue_id].get("choices", [])

func make_choice(choice_id: String) -> bool:
	var selected: Dictionary = {}
	for c in get_current_choices():
		if str(c.get("id", "")) == choice_id:
			selected = c
			break
	if selected.is_empty():
		return false
	if selected.has("rel_delta"):
		change_relationship(current_npc, int(selected["rel_delta"]))
	if selected.has("reward"):
		_give_reward(selected["reward"])
	if selected.has("gain"):
		_give_items(selected["gain"])
	if bool(selected.get("trigger_battle", false)):
		_trigger_battle(current_npc)
	choice_made.emit(choice_id)
	dialogue_history.append({"npc": current_npc, "choice": choice_id})
	var next_id := str(selected.get("next", "end"))
	if next_id == "end":
		end_dialogue()
	elif npcs[current_npc].get("dialogues", {}).has(next_id):
		current_dialogue_id = next_id
	else:
		end_dialogue()
	return true

func change_relationship(npc_id: String, delta: int) -> void:
	if not npcs.has(npc_id):
		return
	var cur := int(npcs[npc_id].get("relationship", 0))
	npcs[npc_id]["relationship"] = clampi(cur + delta, -100, 100)
	npc_relationship_changed.emit(npc_id, delta)

func get_relationship(npc_id: String) -> int:
	if npcs.has(npc_id):
		return int(npcs[npc_id].get("relationship", 0))
	return 0

func get_relationship_tier(npc_id: String) -> String:
	var r := get_relationship(npc_id)
	if r <= -50:
		return "死敌"
	elif r < 0:
		return "冷淡"
	elif r < 30:
		return "陌生"
	elif r < 60:
		return "熟悉"
	elif r < 85:
		return "友好"
	return "挚友"

func end_dialogue() -> void:
	current_npc = ""
	current_dialogue_id = ""
	dialogue_ended.emit()

func _give_reward(reward: Dictionary) -> void:
	if reward.has("item"):
		get_node("/root/InventoryManager").add_item(str(reward["item"]), int(reward.get("count", 1)))
	if reward.has("exp"):
		get_node("/root/GameState").add_exp(int(reward["exp"]))
	if reward.has("morality"):
		var gs := get_node("/root/GameState")
		gs.set_morality(gs.morality + int(reward["morality"]))

func _give_items(gain: Dictionary) -> void:
	var inv := get_node("/root/InventoryManager")
	for item_id in gain.keys():
		inv.add_item(str(item_id), int(gain[item_id]))

func _trigger_battle(npc_id: String) -> void:
	get_node("/root/CombatManager").start_battle(npc_id, 1)

func get_npc_list() -> Array:
	var result: Array = []
	for nid in npcs.keys():
		result.append({
			"id": nid,
			"name": npcs[nid].get("name", nid),
			"title": npcs[nid].get("title", ""),
			"relationship": get_relationship(nid),
			"tier": get_relationship_tier(nid),
		})
	return result
