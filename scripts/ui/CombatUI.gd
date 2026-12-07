extends Control

# 战斗 UI 控制器（Godot 4）

@onready var enemy_name: Label = $EnemyPanel/EnemyName
@onready var enemy_hp: ProgressBar = $EnemyPanel/EnemyHP
@onready var player_hp: ProgressBar = $PlayerPanel/PlayerHP
@onready var player_mp: ProgressBar = $PlayerPanel/PlayerMP
@onready var battle_log: RichTextLabel = $LogPanel/BattleLog
@onready var action_buttons: HBoxContainer = $PlayerPanel/ActionButtons

var combat_manager: Node

func _ready() -> void:
	combat_manager = get_node("/root/CombatManager")
	combat_manager.battle_started.connect(_on_battle_started)
	combat_manager.battle_ended.connect(_on_battle_ended)
	combat_manager.turn_changed.connect(_on_turn_changed)
	combat_manager.damage_dealt.connect(_on_damage_dealt)
	$PlayerPanel/ActionButtons/PhysicalBtn.pressed.connect(_on_physical)
	$PlayerPanel/ActionButtons/SpiritBtn.pressed.connect(_on_spirit)
	$PlayerPanel/ActionButtons/BloodBtn.pressed.connect(_on_blood)
	$PlayerPanel/ActionButtons/FleeBtn.pressed.connect(_on_flee)
	if combat_manager.in_battle:
		_on_battle_started(str(combat_manager.enemy_id))
	else:
		hide()

func _on_battle_started(id: String) -> void:
	enemy_name.text = id
	var state: Dictionary = combat_manager.get_battle_state()
	enemy_hp.max_value = state["enemy_hp_max"]
	enemy_hp.value = state["enemy_hp"]
	player_hp.max_value = state["player_hp_max"]
	player_hp.value = state["player_hp"]
	player_mp.max_value = state["player_mp_max"]
	player_mp.value = state["player_mp"]
	battle_log.clear()
	battle_log.append_text("[b]战斗开始[/b]\n")
	show()

func _on_battle_ended(result: String) -> void:
	if result == "victory":
		get_node("/root/AudioManager").play_sfx_name("victory")
	battle_log.append_text("\n[b]战斗结束: " + result + "[/b]")
	hide()

func _on_turn_changed(is_player_turn: bool) -> void:
	for btn in action_buttons.get_children():
		if btn is Button:
			btn.disabled = not is_player_turn

func _on_damage_dealt(target: String, amount: int, damage_type: String) -> void:
	get_node("/root/AudioManager").play_sfx_name("attack")
	if target == "enemy":
		enemy_hp.value = maxf(0, enemy_hp.value - amount)
	else:
		player_hp.value = maxf(0, player_hp.value - amount)
	battle_log.append_text("%s 受到 %d 点 %s 伤害\n" % [target, amount, damage_type])

func _on_physical() -> void:
	combat_manager.player_attack("physical")

func _on_spirit() -> void:
	combat_manager.player_attack("spirit")

func _on_blood() -> void:
	combat_manager.player_attack("blood")

func _on_flee() -> void:
	combat_manager.flee()
