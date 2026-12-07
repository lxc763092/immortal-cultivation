extends Node

# NPC 对话管理器（GDScript 3 语法，数据来自 data/npcs.json）

signal dialogue_started(npc_id)
signal dialogue_ended
signal choice_made(choice_id)
signal npc_relationship_changed(npc_id, delta)

const NPC_DATA_PATH = "res://data/npcs.json"

# NPC 数据库 {npc_id: {...}}
var npcs = {}

var current_npc = ""
var current_dialogue_id = ""
var dialogue_history = []

func _ready():
    load_npcs()

func load_npcs():
    var file = File.new()
    if not file.file_exists(NPC_DATA_PATH):
        push_error("缺少 NPC 数据文件: " + NPC_DATA_PATH)
        return
    if file.open(NPC_DATA_PATH, File.READ) != OK:
        push_error("无法打开 NPC 数据文件")
        return
    var text = file.get_as_text()
    file.close()
    var json = JSON.parse(text)
    if json.error != OK:
        push_error("NPC 数据 JSON 解析失败: " + str(json.error_line))
        return
    var data = json.result
    if typeof(data) != TYPE_DICTIONARY or not data.has("npcs"):
        push_error("NPC 数据顶层必须是 {npcs:[...]}")
        return
    npcs.clear()
    for npc in data["npcs"]:
        if npc.has("id"):
            npcs[npc["id"]] = npc

func start_dialogue(npc_id):
    if not npcs.has(npc_id):
        return false
    current_npc = npc_id
    current_dialogue_id = npcs[npc_id].get("default_dialogue", "greeting")
    dialogue_history.clear()
    emit_signal("dialogue_started", npc_id)
    return true

func get_current_text():
    if current_npc == "" or current_dialogue_id == "":
        return ""
    var d = npcs[current_npc].get("dialogues", {})
    if not d.has(current_dialogue_id):
        return ""
    return d[current_dialogue_id].get("text", "")

func get_current_choices():
    if current_npc == "" or current_dialogue_id == "":
        return []
    var d = npcs[current_npc].get("dialogues", {})
    if not d.has(current_dialogue_id):
        return []
    return d[current_dialogue_id].get("choices", [])

func make_choice(choice_id):
    var choices = get_current_choices()
    var selected = null
    for c in choices:
        if c.get("id", "") == choice_id:
            selected = c
            break
    if selected == null:
        return false

    if selected.has("rel_delta"):
        change_relationship(current_npc, int(selected["rel_delta"]))
    if selected.has("reward"):
        _give_reward(selected["reward"])
    if selected.has("gain"):
        _give_items(selected["gain"])
    if selected.has("trigger_battle") and selected["trigger_battle"]:
        _trigger_battle(current_npc)

    emit_signal("choice_made", choice_id)
    dialogue_history.append({"npc": current_npc, "choice": choice_id})

    var next_id = selected.get("next", "end")
    if next_id == "end":
        end_dialogue()
    else:
        if npcs[current_npc].get("dialogues", {}).has(next_id):
            current_dialogue_id = next_id
        else:
            end_dialogue()
    return true

func change_relationship(npc_id, delta):
    if npcs.has(npc_id):
        var cur = int(npcs[npc_id].get("relationship", 0))
        npcs[npc_id]["relationship"] = int(clamp(cur + delta, -100, 100))
        emit_signal("npc_relationship_changed", npc_id, delta)

func get_relationship(npc_id):
    if npcs.has(npc_id):
        return int(npcs[npc_id].get("relationship", 0))
    return 0

func get_relationship_tier(npc_id):
    var r = get_relationship(npc_id)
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

func end_dialogue():
    current_npc = ""
    current_dialogue_id = ""
    emit_signal("dialogue_ended")

func _give_reward(reward):
    if typeof(reward) != TYPE_DICTIONARY:
        return
    if reward.has("item"):
        get_node("/root/InventoryManager").add_item(reward["item"], int(reward.get("count", 1)))
    if reward.has("exp"):
        get_node("/root/GameState").add_exp(int(reward["exp"]))
    if reward.has("morality"):
        get_node("/root/GameState").set_morality(get_node("/root/GameState").morality + int(reward["morality"]))

func _give_items(gain):
    if typeof(gain) != TYPE_DICTIONARY:
        return
    var inv = get_node("/root/InventoryManager")
    for item_id in gain.keys():
        inv.add_item(item_id, int(gain[item_id]))

func _trigger_battle(npc_id):
    get_node("/root/CombatManager").start_battle(npc_id, 1)

func get_npc_list():
    var result = []
    for nid in npcs.keys():
        result.append({
            "id": nid,
            "name": npcs[nid].get("name", nid),
            "title": npcs[nid].get("title", ""),
            "relationship": get_relationship(nid),
            "tier": get_relationship_tier(nid)
        })
    return result
