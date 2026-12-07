extends Control

# 主菜单 UI 控制器

onready var title_label = $VBoxContainer/TitleLabel
onready var new_game_btn = $VBoxContainer/NewGameBtn
onready var continue_btn = $VBoxContainer/ContinueBtn
onready var settings_btn = $VBoxContainer/SettingsBtn
onready var quit_btn = $VBoxContainer/QuitBtn

func _ready():
    title_label.text = "了不起的修仙模拟器"
    new_game_btn.connect("pressed", self, "_on_new_game")
    continue_btn.connect("pressed", self, "_on_continue")
    settings_btn.connect("pressed", self, "_on_settings")
    quit_btn.connect("pressed", self, "_on_quit")
    
    # 检查存档
    var save_manager = get_node("/root/SaveManager")
    continue_btn.disabled = not save_manager.has_save()

func _on_new_game():
    get_node("/root/SceneManager").change_scene("res://scenes/overworld/Overworld.tscn")

func _on_continue():
    var save_manager = get_node("/root/SaveManager")
    if save_manager.load_game():
        get_node("/root/SceneManager").change_scene("res://scenes/overworld/Overworld.tscn")

func _on_settings():
    pass  # 打开设置面板

func _on_quit():
    get_tree().quit()
