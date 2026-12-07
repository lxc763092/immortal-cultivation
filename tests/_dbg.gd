extends Node
func _ready() -> void:
	print("viewport:", get_viewport().size)
	var packed := load("res://scenes/ui/HUD.tscn")
	print("packed:", packed)
	var inst = packed.instantiate()
	add_child(inst)
	print("inst:", inst, " is Control:", inst is Control, " children:", inst.get_child_count(), " in_tree:", inst.is_inside_tree())
	await get_tree().process_frame
	print("after frame children:", inst.get_child_count())
	for c in inst.get_children():
		print("  child:", c.name, c.get_class(), " rect:", (c as Control).get_global_rect())
	get_tree().quit()
