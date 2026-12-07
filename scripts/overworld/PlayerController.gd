extends CharacterBody2D

# 玩家控制器（Godot 4）：移动 + 奇遇触发

@export var speed: float = 200.0
@export var world_bounds_min := Vector2(24, 24)
@export var world_bounds_max := Vector2(1000, 680)

var steps_moved: int = 0

func _physics_process(_delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left"):
		dir.x -= 1
	if Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right"):
		dir.x += 1
	if Input.is_action_pressed("move_up") or Input.is_action_pressed("ui_up"):
		dir.y -= 1
	if Input.is_action_pressed("move_down") or Input.is_action_pressed("ui_down"):
		dir.y += 1

	if dir == Vector2.ZERO:
		return

	velocity = dir.normalized() * speed
	move_and_slide()
	var sprite := get_node_or_null("Sprite")
	if sprite != null and dir.x != 0:
		sprite.flip_h = dir.x < 0
	position.x = clampf(position.x, world_bounds_min.x, world_bounds_max.x)
	position.y = clampf(position.y, world_bounds_min.y, world_bounds_max.y)
	steps_moved += 1
	var gs := get_node("/root/GameState")
	gs.steps_moved = steps_moved
	var encounter: Dictionary = get_node("/root/EncounterManager").check_encounter(
		steps_moved, gs.current_location, gs.time_of_day, gs.blood_power)
	if not encounter.is_empty():
		get_node("/root/EventBus").encounter_triggered.emit(encounter)
