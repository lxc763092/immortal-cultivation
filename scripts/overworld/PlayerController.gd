extends CharacterBody2D

# 玩家控制器（Godot 4）：四向行走动画 + 奇遇触发

@export var speed: float = 200.0
@export var world_bounds_min := Vector2(24, 24)
@export var world_bounds_max := Vector2(1000, 680)

const FRAME_TIME := 0.11
const DIRS := ["down", "up", "walk_side", "walk_left"]
const FRAME_COUNT := 4
const PREFIX := "res://assets/sprites/actor/oga/"

var steps_moved: int = 0
var _facing: String = "down"
var _anim_time: float = 0.0
var _frame: int = 0
var _moving: bool = false
var _sprite: AnimatedSprite2D = null

func _ready() -> void:
	_sprite = get_node_or_null("Sprite")
	if _sprite == null:
		return
	var frames := SpriteFrames.new()
	var mapping := {
		"down": "walk_down",
		"up": "walk_up",
		"walk_side": "walk_side",
		"walk_left": "walk_left",
	}
	for d in DIRS:
		frames.add_animation(d)
		frames.set_animation_speed(d, 9.0)
		for i in range(FRAME_COUNT):
			frames.add_frame(d, load("%s%s_%d.png" % [PREFIX, mapping[d], i]))
	frames.remove_animation("default")
	_sprite.sprite_frames = frames
	_sprite.offset = Vector2(0, -8)
	_sprite.play("down")
	_sprite.stop()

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
		_anim_time = 0.0
		_frame = 0
		if _sprite != null:
			_sprite.stop()
			_sprite.frame = 0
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

	_anim_time += delta
	if _anim_time >= FRAME_TIME:
		_anim_time = 0.0
		_frame = 1 - _frame
	if _sprite != null:
		_sprite.play(_facing)
		_sprite.frame = _frame

	steps_moved += 1
	var gs := get_node("/root/GameState")
	gs.steps_moved = steps_moved
	var encounter: Dictionary = get_node("/root/EncounterManager").check_encounter(
		steps_moved, gs.current_location, gs.time_of_day, gs.blood_power)
	if not encounter.is_empty():
		get_node("/root/EventBus").encounter_triggered.emit(encounter)
