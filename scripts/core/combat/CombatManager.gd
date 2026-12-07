extends Node

# 战斗管理器（灵力 vs 血能互斥，GDScript 3 语法）

signal battle_started(enemy_id)
signal battle_ended(result)
signal turn_changed(is_player_turn)
signal damage_dealt(target, amount, damage_type)

var in_battle = false
var player_turn = true
var enemy_id = ""
var enemy_level = 1
var enemy_hp = 0
var enemy_hp_max = 0
var enemy_attack = 0
var enemy_defense = 0
var battle_log = []

func start_battle(id, level=1):
    if in_battle:
        return false
    in_battle = true
    player_turn = true
    enemy_id = str(id)
    enemy_level = int(level)
    enemy_hp_max = 50 + enemy_level * 30
    enemy_hp = enemy_hp_max
    enemy_attack = 10 + enemy_level * 5
    enemy_defense = 5 + enemy_level * 3
    battle_log.clear()
    battle_log.append("遭遇 " + enemy_id)
    emit_signal("battle_started", enemy_id)
    emit_signal("turn_changed", true)
    return true

func player_attack(skill_type="physical"):
    if not in_battle or not player_turn:
        return
    var gs = get_node("/root/GameState")
    var base_damage = 15
    var damage = base_damage
    if skill_type == "spirit":
        if gs.player_mp < 10:
            battle_log.append("灵力不足！")
            return
        gs.set_mp(gs.player_mp - 10)
        damage = int(base_damage * 2.0)
    elif skill_type == "blood":
        if gs.player_hp <= 5:
            battle_log.append("血量不足，无法催动血能！")
            return
        gs.set_hp(gs.player_hp - 5)
        damage = int(base_damage * 2.5)
        gs.blood_power = min(gs.blood_power + 2.0, 100.0)
    damage = int(max(1, damage - enemy_defense))
    enemy_hp -= damage
    emit_signal("damage_dealt", "enemy", damage, skill_type)
    battle_log.append("玩家造成 %d 点伤害" % damage)
    if _check_end():
        return
    _enemy_turn()

func _enemy_turn():
    player_turn = false
    emit_signal("turn_changed", false)
    var gs = get_node("/root/GameState")
    var damage = int(max(1, enemy_attack - 5))
    gs.set_hp(gs.player_hp - damage)
    emit_signal("damage_dealt", "player", damage, "physical")
    battle_log.append("敌人造成 %d 点伤害" % damage)
    if _check_end():
        return
    player_turn = true
    emit_signal("turn_changed", true)

func _check_end():
    if enemy_hp <= 0:
        in_battle = false
        battle_log.append("战斗胜利！")
        _grant_rewards()
        emit_signal("battle_ended", "victory")
        return true
    var gs = get_node("/root/GameState")
    if gs.player_hp <= 0:
        in_battle = false
        battle_log.append("战斗失败...")
        emit_signal("battle_ended", "defeat")
        return true
    return false

func _grant_rewards():
    var gs = get_node("/root/GameState")
    gs.add_exp(20 * enemy_level)
    gs.spirit_stones += 10 * enemy_level

func flee():
    if not in_battle:
        return
    in_battle = false
    battle_log.append("成功逃跑！")
    emit_signal("battle_ended", "fled")

func get_battle_state():
    var gs = get_node("/root/GameState")
    return {
        "in_battle": in_battle,
        "player_turn": player_turn,
        "player_hp": gs.player_hp,
        "player_hp_max": gs.player_hp_max,
        "player_mp": gs.player_mp,
        "player_mp_max": gs.player_mp_max,
        "enemy_hp": enemy_hp,
        "enemy_hp_max": enemy_hp_max,
        "log": battle_log
    }
