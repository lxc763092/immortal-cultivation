extends CharacterBody2D

# 玩家控制器（Godot 4）：AnimationTree 状态机 + 四向行走动画 + 奇遇触发

@export var speed: float = 200.0
@export var world_bounds_min := Vector2(24, 24)
@export var world_bounds_max := Vector2(1000, 680)

var steps_moved: int = 0
var _facing: String = "down"
var _moving: bool = false
var _anim_tree: AnimationTree = null
var _state_machine: AnimationNodeStateMachinePlayback = null
var _anim_player: AnimationPlayer = null
var _sprite: AnimatedSprite2D = null

func _ready() -> void:
	_anim_player = get_node_or_null("AnimationPlayer")
	_sprite = get_node_or_null("Sprite")
	_anim_tree = get_node_or_null("AnimationTree")
	if _anim_tree:
		_anim_tree.active = true
		_state_machine = _anim_tree.get("parameters/playback")
	_setup_animations()

func _setup_animations() -> void:
	# 用 AnimatedSprite2D 的 SpriteFrames 作为数据源，配合 AnimationTree
	if _anim_player and _sprite and _sprite.sprite_frames:
		var frames = _sprite.sprite_frames
		# 为每个方向创建动画
		for anim_name in frames.get_animation_list():
			if anim_name == "default":
				continue
			_anim_player.add_animation(anim_name, frames.get_animation(anim_name))
		# 添加 idle 动画（走路第 0 帧）
		for d in ["down", "up", "walk_side", "walk_left"]:
			if frames.has_animation(d) and frames.get_frame_count(d) > 0:
				var idle_name = d + "_idle"
				var anim = Animation.new()
				anim.length = 0.1
				anim.loop_mode = Animation.LOOP_LINEAR
				var t = anim.add_track(Animation.TYPE_VALUE)
				anim.track_set_path(t, "Sprite:frame")
				anim.track_insert_key(t, 0.0, 0)
				_anim_player.add_animation(idle_name, anim)

func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left"):
		dir.x -= 1
	if Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right"):
		dir.x += 1
	if Input.is_action_pressed("move_up") or Input.is_action_pressed("ui_up"):
		dir.y -= 1
	if Input.is_action_pressed("move_down") or Input.is_action_pressed("ui_down"):
		dir.y += 1

	_moving = dir != Vector2.ZERO
	if not _moving:
		velocity = Vector2.ZERO
		move_and_slide()
		_transition_to_idle()
		return

	velocity = dir.normalized() * speed
	move_and_slide()
	position.x = clampf(position.x, world_bounds_min.x, world_bounds_max.x)
	position.y = clampf(position.y, world_bounds_min.y, world_bounds_max.y)

	if absf(dir.x) > absf(dir.y):
		_facing = "walk_side" if dir.x > 0 else "walk_left"
	elif dir.y > 0:
		_facing = "down"
	else:
		_facing = "up"

	# Play walk animation when moving
	if _moving:
		_sprite.play(_facing)
	else:
		idle_name = _facing.replace("walk_", "")
		_sprite.play(idle_name)

	_transition_to_walk()

	steps_moved += 1
	var gs := get_node("/root/GameState")
	gs.steps_moved = steps_moved
	var encounter: Dictionary = get_node("/root/EncounterManager").check_encounter(
		steps_moved, gs.current_location, gs.time_of_day, gs.blood_power)
	if not encounter.is_empty():
		get_node("/root/EventBus").encounter_triggered.emit(encounter)

func _transition_to_walk() -> void:
	if _state_machine:
		_state_machine.travel(_facing)

func _transition_to_idle() -> void:
	if _state_machine:
		_state_machine.travel(_facing + "_idle")