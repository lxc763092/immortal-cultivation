extends Control

func _on_start_button_pressed():
    var sm = get_node("/root/SceneManager")
    sm.change_scene("res://scenes/overworld/Overworld.tscn")

func _on_load_button_pressed():
    var sm = get_node("/root/SaveManager")
    if sm.load_game():
        var scm = get_node("/root/SceneManager")
        scm.change_scene("res://scenes/overworld/Overworld.tscn")

func _on_quit_button_pressed():
    get_tree().quit()
