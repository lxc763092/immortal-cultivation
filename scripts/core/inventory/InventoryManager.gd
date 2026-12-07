extends Node

# 背包/物品管理器

signal item_added(item_id, count)
signal item_removed(item_id, count)
signal inventory_full()

# 物品数据库
var items = {
    # 材料
    "spirit_herb": {"name": "灵草", "type": "material", "stack": 99, "icon": "res://assets/ui/spirit_herb.png"},
    "moon_flower": {"name": "月光花", "type": "material", "stack": 99, "icon": "res://assets/ui/moon_flower.png"},
    "dragon_blood": {"name": "龙血", "type": "material", "stack": 99, "icon": "res://assets/ui/dragon_blood.png"},
    "ancient_root": {"name": "古根", "type": "material", "stack": 99, "icon": "res://assets/ui/ancient_root.png"},
    "phoenix_feather": {"name": "凤羽", "type": "material", "stack": 99, "icon": "res://assets/ui/phoenix_feather.png"},
    "blood_flower": {"name": "血花", "type": "material", "stack": 99, "icon": "res://assets/ui/blood_flower.png"},
    "corpse_root": {"name": "尸根", "type": "material", "stack": 99, "icon": "res://assets/ui/corpse_root.png"},
    # 丹药
    "healing_pill": {"name": "回春丹", "type": "pill", "stack": 99, "icon": "res://assets/ui/healing_pill.png", "effect": {"hp": 50}},
    "mana_pill": {"name": "聚灵丹", "type": "pill", "stack": 99, "icon": "res://assets/ui/mana_pill.png", "effect": {"mp": 30}},
    "breakthrough_pill": {"name": "破境丹", "type": "pill", "stack": 99, "icon": "res://assets/ui/breakthrough_pill.png", "effect": {"breakthrough": 1}},
    "blood_pill": {"name": "血煞丹", "type": "pill", "stack": 99, "icon": "res://assets/ui/blood_pill.png", "effect": {"blood_power": 20}},
    # 装备
    "iron_sword": {"name": "铁剑", "type": "weapon", "stack": 1, "icon": "res://assets/ui/iron_sword.png", "stats": {"attack": 10}},
    "spirit_robe": {"name": "灵袍", "type": "armor", "stack": 1, "icon": "res://assets/ui/spirit_robe.png", "stats": {"defense": 8}},
    # 任务物品
    "basic_manual": {"name": "基础功法", "type": "quest", "stack": 1, "icon": "res://assets/ui/basic_manual.png"},
    "ancient_map": {"name": "古地图", "type": "quest", "stack": 1, "icon": "res://assets/ui/ancient_map.png"},
}

# 背包存储 {item_id: count}
var inventory = {}
var max_slots = 50

# 装备槽
var equipment = {
    "weapon": null,
    "armor": null,
    "accessory": null
}

func add_item(item_id, count=1):
    if not (item_id in items):
        return false
    var item = items[item_id]
    var max_stack = item.get("stack", 99)
    
    if item_id in inventory:
        var current = inventory[item_id]
        var space = max_stack - current
        if space <= 0:
            emit_signal("inventory_full")
            return false
        var add = min(count, space)
        inventory[item_id] += add
        count -= add
        if count > 0:
            return add_item(item_id, count)
    else:
        if len(inventory) >= max_slots:
            emit_signal("inventory_full")
            return false
        var add = min(count, max_stack)
        inventory[item_id] = add
        count -= add
        if count > 0:
            return add_item(item_id, count)
    
    emit_signal("item_added", item_id, count)
    return true

func remove_item(item_id, count=1):
    if not (item_id in inventory):
        return false
    if inventory[item_id] < count:
        return false
    inventory[item_id] -= count
    if inventory[item_id] <= 0:
        del inventory[item_id]
    emit_signal("item_removed", item_id, count)
    return true

func has_item(item_id, count=1):
    return inventory.get(item_id, 0) >= count

func get_item_count(item_id):
    return inventory.get(item_id, 0)

func equip(item_id):
    if not (item_id in items):
        return false
    var item = items[item_id]
    if item["type"] == "weapon":
        equipment["weapon"] = item_id
    elif item["type"] == "armor":
        equipment["armor"] = item_id
    elif item["type"] == "accessory":
        equipment["accessory"] = item_id
    else:
        return false
    remove_item(item_id, 1)
    return true

func unequip(slot):
    if equipment.get(slot) == null:
        return false
    var item_id = equipment[slot]
    equipment[slot] = null
    add_item(item_id, 1)
    return true

func use_item(item_id):
    if not has_item(item_id):
        return false
    var item = items[item_id]
    if item["type"] != "pill":
        return false
    # 应用效果
    var effect = item.get("effect", {})
    if "hp" in effect:
        get_node("/root/GameState").player_hp = min(get_node("/root/GameState").player_hp + effect["hp"], get_node("/root/GameState").player_hp_max)
    if "mp" in effect:
        get_node("/root/GameState").player_mp = min(get_node("/root/GameState").player_mp + effect["mp"], get_node("/root/GameState").player_mp_max)
    remove_item(item_id, 1)
    return true

func get_inventory_list():
    var result = []
    for item_id in inventory:
        result.append({
            "id": item_id,
            "name": items[item_id]["name"],
            "count": inventory[item_id],
            "type": items[item_id]["type"],
            "icon": items[item_id].get("icon", "")
        })
    return result

func get_equipment():
    return equipment
