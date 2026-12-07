extends Control

# 战斗 UI 控制器（节点与 CombatUI.tscn 对齐）

onready var enemy_name = $EnemyPanel/EnemyName
onready var enemy_hp = $EnemyPanel/EnemyHP
onready var player_hp = $PlayerPanel/PlayerHP
onready var player_mp = $PlayerPanel/PlayerMP
onready var battle_log = $BattleLog
onready var action_buttons = $PlayerPanel/ActionButtons

var combat_manager = null

func _ready():
    combat_manager = get_node("/root/CombatManager")
    combat_manager.connect("battle_started", self, "_on_battle_started")
    combat_manager.connect("battle_ended", self, "_on_battle_ended")
    combat_manager.connect("turn_changed", self, "_on_turn_changed")
    combat_manager.connect("damage_dealt", self, "_on_damage_dealt")
    $PlayerPanel/ActionButtons/PhysicalBtn.connect("pressed", self, "_on_physical")
    $PlayerPanel/ActionButtons/SpiritBtn.connect("pressed", self, "_on_spirit")
    $PlayerPanel/ActionButtons/BloodBtn.connect("pressed", self, "_on_blood")
    $PlayerPanel/ActionButtons/FleeBtn.connect("pressed", self, "_on_flee")
    hide()

func _on_battle_started(enemy_id):
    enemy_name.text = str(enemy_id)
    var state = combat_manager.get_battle_state()
    enemy_hp.max_value = state["enemy_hp_max"]
    enemy_hp.value = state["enemy_hp"]
    player_hp.max_value = state["player_hp_max"]
    player_hp.value = state["player_hp"]
    player_mp.max_value = state["player_mp_max"]
    player_mp.value = state["player_mp"]
    battle_log.clear()
    battle_log.add_text("[b]战斗开始[/b]\n")
    show()

func _on_battle_ended(result):
    battle_log.add_text("\n[b]战斗结束: " + str(result) + "[/b]")
    hide()

func _on_turn_changed(is_player_turn):
    for btn in action_buttons.get_children():
        if btn is Button:
            btn.disabled = not is_player_turn

func _on_damage_dealt(target, amount, damage_type):
    if target == "enemy":
        enemy_hp.value = max(0, enemy_hp.value - amount)
    else:
        player_hp.value = max(0, player_hp.value - amount)
    battle_log.add_text("%s 受到 %d 点 %s 伤害\n" % [str(target), int(amount), str(damage_type)])

func _on_physical():
    combat_manager.player_attack("physical")

func _on_spirit():
    combat_manager.player_attack("spirit")

func _on_blood():
    combat_manager.player_attack("blood")

func _on_flee():
    combat_manager.flee()
