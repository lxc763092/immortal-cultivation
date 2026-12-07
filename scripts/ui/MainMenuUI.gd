extends Control

# 主菜单控制器（节点与 MainMenu.tscn 对齐）

onready var title_label = $Center/VBox/TitleLabel
onready var start_button = $Center/VBox/StartButton
onready var load_button = $Center/VBox/LoadButton
onready var quit_button = $Center/VBox/QuitButton

func _ready():
    title_label.text = "凡人修仙传：掌天瓶"
    start_button.connect("pressed", self, "_on_start_button_pressed")
    load_button.connect("pressed", self, "_on_load_button_pressed")
    quit_button.connect("pressed", self, "_on_quit_button_pressed")
    var save_manager = get_node("/root/SaveManager")
    load_button.disabled = not save_manager.has_save()
    start_button.grab_focus()

func _on_start_button_pressed():
    get_node("/root/GameState").from_dict({})
    get_node("/root/SceneManager").change_scene("res://scenes/overworld/Overworld.tscn")

func _on_load_button_pressed():
    var save_manager = get_node("/root/SaveManager")
    if save_manager.load_game():
        get_node("/root/SceneManager").change_scene("res://scenes/overworld/Overworld.tscn")

func _on_quit_button_pressed():
    get_tree().quit()
