extends Node

# 战斗管理器 - 灵力 vs 血能互斥战斗

signal battle_started(enemy_id)
signal battle_ended(result)
signal turn_changed(is_player_turn)
signal damage_dealt(target, amount, damage_type)

var in_battle = false
var player_turn = true
var enemy_data = {}
var battle_log = []

# 战斗属性
var player_hp = 100
var player_mp = 50   # 灵力
var player_hp_max = 100
var player_mp_max = 50

var enemy_hp = 0
var enemy_hp_max = 0
var enemy_attack = 0
var enemy_defense = 0

func start_battle(enemy_id, enemy_level=1):
    in_battle = true
    player_turn = true
    enemy_data = {"id": enemy_id, "level": enemy_level}
    # 根据等级生成敌人
    enemy_hp_max = 50 + enemy_level * 30
    enemy_hp = enemy_hp_max
    enemy_attack = 10 + enemy_level * 5
    enemy_defense = 5 + enemy_level * 3
    battle_log.clear()
    emit_signal("battle_started", enemy_id)
    emit_signal("turn_changed", true)

func player_attack(skill_type="physical"):
    if not in_battle or not player_turn:
        return
    # 计算伤害
    var base_damage = 15
    var damage = base_damage
    if skill_type == "spirit":
        # 灵力攻击消耗灵力
        if player_mp < 10:
            battle_log.append("灵力不足！")
            return
        player_mp -= 10
        damage = base_damage * 2
    elif skill_type == "blood":
        # 血能攻击消耗血量
        if player_hp < 5:
            battle_log.append("血量不足！")
            return
        player_hp -= 5
        damage = base_damage * 2.5
    # 敌人防御减伤
    damage = max(1, damage - enemy_defense)
    enemy_hp -= damage
    emit_signal("damage_dealt", "enemy", damage, skill_type)
    battle_log.append("玩家造成 %d 伤害" % damage)
    _check_battle_end()
    if in_battle:
        _enemy_turn()

func _enemy_turn():
    player_turn = false
    emit_signal("turn_changed", false)
    # 敌人攻击
    var damage = max(1, enemy_attack - 5)
    player_hp -= damage
    emit_signal("damage_dealt", "player", damage, "physical")
    battle_log.append("敌人造成 %d 伤害" % damage)
    _check_battle_end()
    if in_battle:
        player_turn = true
        emit_signal("turn_changed", true)

func _check_battle_end():
    if enemy_hp <= 0:
        in_battle = false
        emit_signal("battle_ended", "victory")
        battle_log.append("战斗胜利！")
    elif player_hp <= 0:
        in_battle = false
        emit_signal("battle_ended", "defeat")
        battle_log.append("战斗失败...")

func flee():
    if not in_battle:
        return
    in_battle = false
    emit_signal("battle_ended", "fled")
    battle_log.append("成功逃跑！")

func get_battle_state():
    return {
        "in_battle": in_battle,
        "player_turn": player_turn,
        "player_hp": player_hp,
        "player_mp": player_mp,
        "enemy_hp": enemy_hp,
        "enemy_hp_max": enemy_hp_max,
        "log": battle_log
    }
