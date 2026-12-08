extends Control

# 战斗 UI 控制器（Godot 4）— 含反馈三件套

@onready var enemy_name: Label = $EnemyPanel/EnemyName
@onready var enemy_hp: ProgressBar = $EnemyPanel/EnemyHP
@onready var player_hp: ProgressBar = $PlayerPanel/PlayerHP
@onready var player_mp: ProgressBar = $PlayerPanel/PlayerMP
@onready var battle_log: RichTextLabel = $LogPanel/BattleLog
@onready var action_buttons: HBoxContainer = $PlayerPanel/ActionButtons
@onready var player_sprite: TextureRect = $PlayerSprite
@onready var enemy_sprite: TextureRect = $EnemySprite

var combat_manager: Node

# 飘字模板（运行时克隆）
var _dmg_label_scene: Label = null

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

	# 1) 血条更新
	if target == "enemy":
		enemy_hp.value = maxf(0, enemy_hp.value - amount)
	else:
		player_hp.value = maxf(0, player_hp.value - amount)

	# 2) 闪白：被攻击方精灵 modulate 闪白 80ms 后恢复
	var sprite: TextureRect = enemy_sprite if target == "enemy" else player_sprite
	_flash_sprite(sprite)

	# 3) 顿帧：暂停 60ms
	_hitstop(0.06)

	# 4) 飘字：伤害数字从被攻击方位置上浮
	_spawn_damage_number(target, amount, damage_type)

	# 5) 镜头轻震
	_shake_camera(6.0, 0.15)

	battle_log.append_text("%s 受到 %d 点 %s 伤害\n" % [target, amount, damage_type])

func _flash_sprite(sprite: TextureRect) -> void:
	var original: Color = sprite.modulate
	sprite.modulate = Color(2.0, 2.0, 2.0, 1.0)  # 过曝白
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", original, 0.08)

func _hitstop(duration: float) -> void:
	Engine.time_scale = 0.0
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func _spawn_damage_number(target: String, amount: int, damage_type: String) -> void:
	var lbl := Label.new()
	lbl.text = "-%d" % amount
	lbl.add_theme_font_size_override("font_size", 28)
	var color := Color(1.0, 0.3, 0.3, 1.0)  # 红色伤害
	match damage_type:
		"spirit":
			color = Color(0.4, 0.7, 1.0, 1.0)
		"blood":
			color = Color(0.9, 0.2, 0.5, 1.0)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	lbl.add_theme_constant_override("outline_size", 4)
	add_child(lbl)

	# 起始位置：被攻击方精灵中心
	var sprite: TextureRect = enemy_sprite if target == "enemy" else player_sprite
	var start_pos := sprite.position + sprite.size * sprite.scale * 0.5
	lbl.position = start_pos - Vector2(20, 20)

	# Tween 上浮 + 淡出
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 60, 0.6).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tw.chain().tween_callback(lbl.queue_free)

func _shake_camera(intensity: float, duration: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var original_offset := cam.offset
	var tw := create_tween()
	var steps := 6
	for i in range(steps):
		var ox := randf_range(-intensity, intensity)
		var oy := randf_range(-intensity, intensity)
		tw.tween_property(cam, "offset", original_offset + Vector2(ox, oy), duration / steps)
	tw.tween_property(cam, "offset", original_offset, duration / steps)

func _on_physical() -> void:
	combat_manager.player_attack("physical")

func _on_spirit() -> void:
	combat_manager.player_attack("spirit")

func _on_blood() -> void:
	combat_manager.player_attack("blood")

func _on_flee() -> void:
	combat_manager.flee()