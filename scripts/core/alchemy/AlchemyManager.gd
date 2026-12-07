extends Node

# 炼丹管理器

signal alchemy_started(recipe_id)
signal alchemy_completed(result, quality)
signal recipe_learned(recipe_id)

# 配方数据库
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

# 玩家拥有的配方
var learned_recipes = ["healing_pill"]

# 材料库存
var materials = {
    "spirit_herb": 10,
    "moon_flower": 3,
    "dragon_blood": 1,
    "ancient_root": 0,
    "phoenix_feather": 0,
    "blood_flower": 0,
    "corpse_root": 0
}

# 丹药库存
var pills = {}

# 炼制状态
var is_alchemizing = false
var current_recipe = ""
var alchemy_progress = 0.0

func learn_recipe(recipe_id):
    if recipe_id in recipes and not (recipe_id in learned_recipes):
        learned_recipes.append(recipe_id)
        emit_signal("recipe_learned", recipe_id)
        return true
    return false

func can_craft(recipe_id):
    if not (recipe_id in learned_recipes):
        return false
    var recipe = recipes[recipe_id]
    for mat in recipe["materials"]:
        if materials.get(mat, 0) < recipe["materials"][mat]:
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
    var recipe = recipes[current_recipe]
    var speed = 0.5 + skill_level * 0.1
    alchemy_progress += delta * speed
    if alchemy_progress >= 1.0:
        _complete_alchemy(recipe)

func _complete_alchemy(recipe):
    # 消耗材料
    for mat in recipe["materials"]:
        materials[mat] -= recipe["materials"][mat]
    # 计算品质
    var quality = recipe["base_quality"] + randi() % 20 - 10
    quality = clamp(quality, 1, 100)
    # 添加丹药
    var pill_id = recipe["result"]
    pills[pill_id] = pills.get(pill_id, 0) + 1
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
        result.append({"id": rid, "name": recipes[rid]["name"], "can_craft": can_craft(rid)})
    return result
