extends Node2D

# 主世界控制器（Godot 4）：UI 编排，移动交给 PlayerController

@onready var player: CharacterBody2D = $Player
@onready var ui_layer: CanvasLayer = $UILayer

var encounter_manager: Node
var dialogue_manager: Node
var popup: ColorRect = null

func _ready() -> void:
	encounter_manager = get_node("/root/EncounterManager")
	dialogue_manager = get_node("/root/DialogueManager")
	get_node("/root/EventBus").encounter_triggered.connect(_on_encounter_triggered)
	dialogue_manager.dialogue_started.connect(_on_dialogue_started)
	player.position = Vector2(400, 300)

func _on_encounter_triggered(encounter: Dictionary) -> void:
	_show_encounter(encounter)

func _show_encounter(encounter: Dictionary) -> void:
	if popup != null:
		return
	popup = ColorRect.new()
	popup.color = Color(0, 0, 0, 0.72)
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(popup)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 320)
	panel.position = Vector2(360, 200)
	popup.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "【奇遇】" + str(encounter.get("name", "未知"))
	title.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	box.add_child(title)

	var desc := Label.new()
	desc.text = str(encounter.get("description", ""))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(520, 80)
	box.add_child(desc)

	var choices: Array = encounter.get("choices", [])
	for i in range(choices.size()):
		var btn := Button.new()
		btn.text = str(choices[i].get("text", "选择"))
		btn.pressed.connect(_on_choice_pressed.bind(encounter, i))
		box.add_child(btn)

func _on_choice_pressed(encounter: Dictionary, index: int) -> void:
	get_node("/root/AudioManager").play_sfx_name("click")
	var result: Dictionary = encounter_manager.resolve_choice(encounter, index)
	_close_popup()
	_show_result(result)

func _show_result(result: Dictionary) -> void:
	var reward: Dictionary = result.get("reward", {})
	var lines: Array[String] = ["选择：" + str(result.get("choice", ""))]
	if reward.has("item"):
		lines.append("获得物品：" + str(reward["item"]) + " x" + str(reward.get("count", 1)))
	if reward.has("exp"):
		lines.append("获得修为：" + str(reward["exp"]))
	if reward.has("morality"):
		lines.append("道德变化：" + str(reward["morality"]))
	if reward.has("hp"):
		lines.append("恢复气血：" + str(reward["hp"]))
	if reward.has("mp"):
		lines.append("恢复灵力：" + str(reward["mp"]))
	if lines.size() == 1:
		lines.append("什么也没有发生。")

	var toast := Label.new()
	toast.text = "\n".join(lines)
	toast.position = Vector2(40, 600)
	toast.add_theme_color_override("font_color", Color(0.85, 1, 0.85))
	ui_layer.add_child(toast)
	await get_tree().create_timer(2.5).timeout
	if is_instance_valid(toast):
		toast.queue_free()

func _close_popup() -> void:
	if popup != null and is_instance_valid(popup):
		popup.queue_free()
	popup = null

func _on_dialogue_started(_npc_id: String) -> void:
	var dialogue_ui: Control = preload("res://scenes/ui/DialogueUI.tscn").instantiate()
	ui_layer.add_child(dialogue_ui)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		dialogue_manager.start_dialogue("master_yunxiao")
	if event.is_action_pressed("ui_cancel"):
		get_node("/root/SaveManager").save_game()
