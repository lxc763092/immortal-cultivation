extends KinematicBody2D

export var speed = 200.0
var steps_moved = 0

func _physics_process(delta):
    var velocity = Vector2()
    if Input.is_action_pressed("move_left"):
        velocity.x -= 1
    if Input.is_action_pressed("move_right"):
        velocity.x += 1
    if Input.is_action_pressed("move_up"):
        velocity.y -= 1
    if Input.is_action_pressed("move_down"):
        velocity.y += 1

    if velocity != Vector2():
        velocity = velocity.normalized() * speed
        steps_moved += 1
        var gs = get_node("/root/GameState")
        gs.steps_moved = steps_moved

        var encounter = EncounterManager.check_encounter(
            steps_moved,
            gs.current_location,
            gs.time_of_day,
            gs.blood_power
        )
        if not encounter.empty():
            var eb = get_node("/root/EventBus")
            eb.emit_signal("encounter_triggered", encounter)

    move_and_slide(velocity)
