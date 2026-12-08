extends Control

# 主菜单控制器（Godot 4）

@onready var title_label: Label = $Center/VBox/TitleLabel
@onready var start_button: Button = $Center/VBox/StartButton
@onready var load_button: Button = $Center/VBox/LoadButton
@onready var quit_button: Button = $Center/VBox/QuitButton

func _ready() -> void:
	title_label.text = "凡人修仙传：掌天瓶"
	start_button.pressed.connect(_on_start_button_pressed)
	load_button.pressed.connect(_on_load_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	load_button.disabled = not get_node("/root/SaveManager").has_save()
	start_button.grab_focus()
	get_node("/root/AudioManager").play_bgm("menu")

func _on_start_button_pressed() -> void:
	get_node("/root/AudioManager").play_sfx_name("click")
	get_node("/root/GameState").from_dict({})
	get_node("/root/SceneManager").change_scene("res://scenes/overworld/Overworld.tscn")

func _on_load_button_pressed() -> void:
	get_node("/root/AudioManager").play_sfx_name("click")
	if get_node("/root/SaveManager").load_game():
		get_node("/root/SceneManager").change_scene("res://scenes/overworld/Overworld.tscn")

func _on_quit_button_pressed() -> void:
	get_node("/root/AudioManager").play_sfx_name("click")
	get_tree().quit()
