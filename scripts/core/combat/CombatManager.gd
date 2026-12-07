extends Node

# 战斗管理器（灵力 vs 血能互斥，Godot 4）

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
var battle_log: Array[String] = []

func start_battle(id: String, level: int = 1) -> bool:
	if in_battle:
		return false
	in_battle = true
	player_turn = true
	enemy_id = id
	enemy_level = level
	enemy_hp_max = 50 + level * 30
	enemy_hp = enemy_hp_max
	enemy_attack = 10 + level * 5
	enemy_defense = 5 + level * 3
	battle_log.clear()
	battle_log.append("遭遇 " + enemy_id)
	battle_started.emit(enemy_id)
	turn_changed.emit(true)
	return true

func player_attack(skill_type: String = "physical") -> void:
	if not in_battle or not player_turn:
		return
	var gs := get_node("/root/GameState")
	var damage := 15
	match skill_type:
		"spirit":
			if gs.player_mp < 10:
				battle_log.append("灵力不足！")
				return
			gs.set_mp(gs.player_mp - 10)
			damage = 30
		"blood":
			if gs.player_hp <= 5:
				battle_log.append("血量不足，无法催动血能！")
				return
			gs.set_hp(gs.player_hp - 5)
			damage = 37
			gs.blood_power = minf(gs.blood_power + 2.0, 100.0)
		_:
			damage = 15
	damage = maxi(1, damage - enemy_defense)
	enemy_hp -= damage
	damage_dealt.emit("enemy", damage, skill_type)
	battle_log.append("玩家造成 %d 点伤害" % damage)
	if _check_end():
		return
	_enemy_turn()

func _enemy_turn() -> void:
	player_turn = false
	turn_changed.emit(false)
	var gs := get_node("/root/GameState")
	var damage := maxi(1, enemy_attack - 5)
	gs.set_hp(gs.player_hp - damage)
	damage_dealt.emit("player", damage, "physical")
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
	gs.add_exp(20 * enemy_level)
	gs.spirit_stones += 10 * enemy_level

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
