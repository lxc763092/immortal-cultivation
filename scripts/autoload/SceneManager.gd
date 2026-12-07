extends Node

# 场景切换（Godot 4）

func change_scene(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
