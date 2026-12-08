extends Node

# 战斗管理器（数据驱动：skills.json + enemies.json，Godot 4）

signal battle_started(enemy_id)
signal battle_ended(result)
signal turn_changed(is_player_turn)
signal damage_dealt(target, amount, damage_type)

var in_battle: bool = false
var player_turn: bool = true
var enemy_id: String = ""
var enemy_level: int = 1
var enemy_hp: int = 0
var enemy_hp_max: int = 0
var enemy_attack: int = 0
var enemy_defense: int = 0
var enemy_skills: Array = []
var battle_log: Array[String] = []

var skills: Dictionary = {}
var enemies: Dictionary = {}

func _ready() -> void:
	_load_data()

func _load_data() -> void:
	var f := FileAccess.open("res://data/skills.json", FileAccess.READ)
	if f:
		var json := JSON.new()
		json.parse(f.get_as_text())
		f.close()
		for s in json.data.get("skills", []):
			skills[s["id"]] = s
	var f2 := FileAccess.open("res://data/enemies.json", FileAccess.READ)
	if f2:
		var json := JSON.new()
		json.parse(f2.get_as_text())
		f2.close()
		for e in json.data.get("enemies", []):
			enemies[e["id"]] = e

func get_skill_data(id: String) -> Dictionary:
	return skills.get(id, {})

func start_battle(id: String, level: int = 1) -> bool:
	if in_battle:
		return false
	if not enemies.has(id):
		push_error("Unknown enemy: %s" % id)
		return false
	var ed: Dictionary = enemies[id]
	in_battle = true
	player_turn = true
	enemy_id = id
	enemy_level = level
	enemy_hp_max = ed.get("hp", 50) + level * 30
	enemy_hp = enemy_hp_max
	enemy_attack = ed.get("attack", 10) + level * 5
	enemy_defense = ed.get("defense", 5) + level * 3
	enemy_skills = ed.get("skills", ["physical"])
	battle_log.clear()
	battle_log.append("遭遇 " + enemy_id)
	battle_started.emit(enemy_id)
	turn_changed.emit(true)
	return true

func player_attack(skill_type: String = "physical") -> void:
	if not in_battle or not player_turn:
		return
	var gs := get_node("/root/GameState")
	var skill: Dictionary = skills.get(skill_type, {})
	if skill.is_empty():
		push_error("Unknown skill: %s" % skill_type)
		return
	var mp_cost: int = skill.get("mp_cost", 0)
	var hp_cost: int = skill.get("hp_cost", 0)
	if mp_cost > 0 and gs.player_mp < mp_cost:
		battle_log.append("灵力不足！")
		return
	if hp_cost > 0 and gs.player_hp <= hp_cost:
		battle_log.append("血量不足，无法催动血能！")
		return
	if mp_cost > 0:
		gs.set_mp(gs.player_mp - mp_cost)
	if hp_cost > 0:
		gs.set_hp(gs.player_hp - hp_cost)
	var damage: int = skill.get("damage", 15)
	damage = maxi(1, damage - enemy_defense)
	enemy_hp -= damage
	damage_dealt.emit("enemy", damage, skill_type)
	battle_log.append("玩家造成 %d 点伤害" % damage)
	if skill_type == "blood":
		var gs2 := get_node("/root/GameState")
		gs2.blood_power = minf(gs2.blood_power + skill.get("blood_power_gain", 2.0), 100.0)
	if _check_end():
		return
	_enemy_turn()

func _enemy_turn() -> void:
	player_turn = false
	turn_changed.emit(false)
	var gs := get_node("/root/GameState")
	var skill_id: String = enemy_skills[0] if enemy_skills.size() > 0 else "physical"
	var skill: Dictionary = skills.get(skill_id, {})
	var damage: int = skill.get("damage", enemy_attack)
	damage = maxi(1, damage - 5)
	gs.set_hp(gs.player_hp - damage)
	damage_dealt.emit("player", damage, skill_id)
	battle_log.append("敌人造成 %d 点伤害" % damage)
	if _check_end():
		return
	player_turn = true
	turn_changed.emit(true)

func _check_end() -> bool:
	if enemy_hp <= 0:
		in_battle = false
		battle_log.append("战斗胜利！")
		_grant_rewards()
		battle_ended.emit("victory")
		return true
	var gs := get_node("/root/GameState")
	if gs.player_hp <= 0:
		in_battle = false
		battle_log.append("战斗失败...")
		battle_ended.emit("defeat")
		return true
	return false

func _grant_rewards() -> void:
	var gs := get_node("/root/GameState")
	var ed: Dictionary = enemies.get(enemy_id, {})
	gs.add_exp(ed.get("drop_exp", 20) * enemy_level)
	gs.spirit_stones += ed.get("drop_stones", 10) * enemy_level

func flee() -> void:
	if not in_battle:
		return
	in_battle = false
	battle_log.append("成功逃跑！")
	battle_ended.emit("fled")

func get_battle_state() -> Dictionary:
	var gs := get_node("/root/GameState")
	return {
		"in_battle": in_battle,
		"player_turn": player_turn,
		"player_hp": gs.player_hp,
		"player_hp_max": gs.player_hp_max,
		"player_mp": gs.player_mp,
		"player_mp_max": gs.player_mp_max,
		"enemy_hp": enemy_hp,
		"enemy_hp_max": enemy_hp_max,
		"log": battle_log,
	}
