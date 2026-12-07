extends Node

# 炼丹管理器（GDScript 3 语法）

signal alchemy_started(recipe_id)
signal alchemy_completed(pill_id, quality)
signal recipe_learned(recipe_id)

var recipes = {
    "healing_pill": {
        "name": "回春丹",
        "materials": {"spirit_herb": 3, "moon_flower": 1},
        "result": "healing_pill",
        "base_quality": 50,
        "difficulty": 1
    },
    "mana_pill": {
        "name": "聚灵丹",
        "materials": {"spirit_herb": 5, "dragon_blood": 1},
        "result": "mana_pill",
        "base_quality": 60,
        "difficulty": 2
    },
    "breakthrough_pill": {
        "name": "破境丹",
        "materials": {"ancient_root": 2, "phoenix_feather": 1, "dragon_blood": 2},
        "result": "breakthrough_pill",
        "base_quality": 80,
        "difficulty": 4
    },
    "blood_pill": {
        "name": "血煞丹",
        "materials": {"blood_flower": 3, "corpse_root": 2},
        "result": "blood_pill",
        "base_quality": 55,
        "difficulty": 3
    }
}

var learned_recipes = ["healing_pill"]

var materials = {
    "spirit_herb": 10,
    "moon_flower": 3,
    "dragon_blood": 1,
    "ancient_root": 0,
    "phoenix_feather": 0,
    "blood_flower": 0,
    "corpse_root": 0
}

var pills = {}

var is_alchemizing = false
var current_recipe = ""
var alchemy_progress = 0.0

func learn_recipe(recipe_id):
    if recipes.has(recipe_id) and not learned_recipes.has(recipe_id):
        learned_recipes.append(recipe_id)
        emit_signal("recipe_learned", recipe_id)
        return true
    return false

func can_craft(recipe_id):
    if not learned_recipes.has(recipe_id):
        return false
    if not recipes.has(recipe_id):
        return false
    var mats = recipes[recipe_id]["materials"]
    for mat in mats.keys():
        if int(materials.get(mat, 0)) < int(mats[mat]):
            return false
    return true

func start_alchemy(recipe_id):
    if is_alchemizing:
        return false
    if not can_craft(recipe_id):
        return false
    is_alchemizing = true
    current_recipe = recipe_id
    alchemy_progress = 0.0
    emit_signal("alchemy_started", recipe_id)
    return true

func update_alchemy(delta, skill_level=1):
    if not is_alchemizing:
        return
    var speed = 0.5 + skill_level * 0.1
    alchemy_progress += delta * speed
    if alchemy_progress >= 1.0:
        _complete_alchemy(recipes[current_recipe])

func _complete_alchemy(recipe):
    var mats = recipe["materials"]
    for mat in mats.keys():
        materials[mat] = int(materials.get(mat, 0)) - int(mats[mat])
    var quality = int(recipe["base_quality"]) + randi() % 20 - 10
    quality = int(clamp(quality, 1, 100))
    var pill_id = recipe["result"]
    pills[pill_id] = int(pills.get(pill_id, 0)) + 1
    get_node("/root/InventoryManager").add_item(pill_id, 1)
    is_alchemizing = false
    current_recipe = ""
    alchemy_progress = 0.0
    emit_signal("alchemy_completed", pill_id, quality)

func cancel_alchemy():
    is_alchemizing = false
    current_recipe = ""
    alchemy_progress = 0.0

func get_alchemy_state():
    return {
        "is_alchemizing": is_alchemizing,
        "current_recipe": current_recipe,
        "progress": alchemy_progress,
        "learned_recipes": learned_recipes,
        "materials": materials,
        "pills": pills
    }

func get_recipe_list():
    var result = []
    for rid in learned_recipes:
        if recipes.has(rid):
            result.append({"id": rid, "name": recipes[rid]["name"], "can_craft": can_craft(rid)})
    return result
