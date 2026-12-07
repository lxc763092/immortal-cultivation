extends KinematicBody2D

# 玩家控制器：移动 + 奇遇触发

export var speed = 200.0
export var world_bounds_min = Vector2(32, 32)
export var world_bounds_max = Vector2(768, 568)

var steps_moved = 0

func _physics_process(delta):
    var velocity = Vector2.ZERO
    if Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left"):
        velocity.x -= 1
    if Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right"):
        velocity.x += 1
    if Input.is_action_pressed("move_up") or Input.is_action_pressed("ui_up"):
        velocity.y -= 1
    if Input.is_action_pressed("move_down") or Input.is_action_pressed("ui_down"):
        velocity.y += 1

    if velocity != Vector2.ZERO:
        velocity = velocity.normalized() * speed
        move_and_slide(velocity)
        position.x = clamp(position.x, world_bounds_min.x, world_bounds_max.x)
        position.y = clamp(position.y, world_bounds_min.y, world_bounds_max.y)
        steps_moved += 1
        var gs = get_node("/root/GameState")
        gs.steps_moved = steps_moved
        var encounter = get_node("/root/EncounterManager").check_encounter(
            steps_moved, gs.current_location, gs.time_of_day, gs.blood_power)
        if not encounter.empty():
            get_node("/root/EventBus").emit_signal("encounter_triggered", encounter)
