extends Node

# 背包/物品管理器（Godot 4）

signal item_added(item_id, count)
signal item_removed(item_id, count)
signal inventory_full

var items: Dictionary = {
	"spirit_herb": {"name": "灵草", "type": "material", "stack": 99},
	"moon_flower": {"name": "月光花", "type": "material", "stack": 99},
	"dragon_blood": {"name": "龙血", "type": "material", "stack": 99},
	"ancient_root": {"name": "古根", "type": "material", "stack": 99},
	"phoenix_feather": {"name": "凤羽", "type": "material", "stack": 99},
	"blood_flower": {"name": "血花", "type": "material", "stack": 99},
	"corpse_root": {"name": "尸根", "type": "material", "stack": 99},
	"healing_pill": {"name": "回春丹", "type": "pill", "stack": 99, "effect": {"hp": 50}},
	"mana_pill": {"name": "聚灵丹", "type": "pill", "stack": 99, "effect": {"mp": 30}},
	"breakthrough_pill": {"name": "破境丹", "type": "pill", "stack": 99, "effect": {"breakthrough": 1}},
	"blood_pill": {"name": "血煞丹", "type": "pill", "stack": 99, "effect": {"blood_power": 20}},
	"iron_sword": {"name": "铁剑", "type": "weapon", "stack": 1, "stats": {"attack": 10}},
	"spirit_robe": {"name": "灵袍", "type": "armor", "stack": 1, "stats": {"defense": 8}},
	"basic_manual": {"name": "基础功法", "type": "quest", "stack": 1},
	"ancient_map": {"name": "古地图", "type": "quest", "stack": 1},
}

var inventory: Dictionary = {}
var max_slots: int = 50
var equipment: Dictionary = {"weapon": null, "armor": null, "accessory": null}

func add_item(item_id: String, count: int = 1) -> bool:
	if not items.has(item_id):
		return false
	var max_stack: int = int(items[item_id].get("stack", 99))
	var remaining := count
	if inventory.has(item_id):
		var current: int = int(inventory[item_id])
		var space := max_stack - current
		if space <= 0:
			inventory_full.emit()
			return false
		var add := mini(remaining, space)
		inventory[item_id] = current + add
		remaining -= add
	else:
		if inventory.size() >= max_slots:
			inventory_full.emit()
			return false
		var add := mini(remaining, max_stack)
		inventory[item_id] = add
		remaining -= add
	item_added.emit(item_id, count - remaining)
	if remaining > 0:
		return add_item(item_id, remaining)
	return true

func remove_item(item_id: String, count: int = 1) -> bool:
	if not inventory.has(item_id):
		return false
	if int(inventory[item_id]) < count:
		return false
	inventory[item_id] = int(inventory[item_id]) - count
	if int(inventory[item_id]) <= 0:
		inventory.erase(item_id)
	item_removed.emit(item_id, count)
	return true

func has_item(item_id: String, count: int = 1) -> bool:
	return int(inventory.get(item_id, 0)) >= count

func get_item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))

func equip(item_id: String) -> bool:
	if not items.has(item_id):
		return false
	var t: String = str(items[item_id]["type"])
	if t != "weapon" and t != "armor" and t != "accessory":
		return false
	equipment[t] = item_id
	remove_item(item_id, 1)
	return true

func unequip(slot: String) -> bool:
	if not equipment.has(slot) or equipment[slot] == null:
		return false
	var item_id: String = str(equipment[slot])
	equipment[slot] = null
	add_item(item_id, 1)
	return true

func use_item(item_id: String) -> bool:
	if not has_item(item_id):
		return false
	if str(items[item_id]["type"]) != "pill":
		return false
	var effect: Dictionary = items[item_id].get("effect", {})
	var gs := get_node("/root/GameState")
	if effect.has("hp"):
		gs.set_hp(gs.player_hp + int(effect["hp"]))
	if effect.has("mp"):
		gs.set_mp(gs.player_mp + int(effect["mp"]))
	if effect.has("blood_power"):
		gs.blood_power = minf(gs.blood_power + float(effect["blood_power"]), 100.0)
	remove_item(item_id, 1)
	return true

func get_inventory_list() -> Array:
	var result: Array = []
	for item_id in inventory.keys():
		result.append({
			"id": item_id,
			"name": items[item_id]["name"],
			"count": inventory[item_id],
			"type": items[item_id]["type"],
		})
	return result
