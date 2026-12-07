extends Control

# 对话 UI 控制器（Godot 4）

@onready var npc_name_label: Label = $Panel/Margin/VBox/NPCName
@onready var dialogue_text: Label = $Panel/Margin/VBox/DialogueText
@onready var choices_container: VBoxContainer = $Panel/Margin/VBox/ChoicesContainer

var dialogue_manager: Node

func _ready() -> void:
	dialogue_manager = get_node("/root/DialogueManager")
	dialogue_manager.dialogue_started.connect(_on_dialogue_started)
	dialogue_manager.dialogue_ended.connect(_on_dialogue_ended)
	dialogue_manager.choice_made.connect(_on_choice_made)
	hide()

func _on_dialogue_started(npc_id: String) -> void:
	for npc in dialogue_manager.get_npc_list():
		if ncpid_matches(npc, npc_id):
			npc_name_label.text = str(npc["name"]) + " - " + str(npc["title"])
			break
	_update_dialogue()
	show()

func ncpid_matches(npc: Dictionary, npc_id: String) -> bool:
	return str(npc.get("id", "")) == npc_id

func _on_dialogue_ended() -> void:
	hide()

func _on_choice_made(_choice_id: String) -> void:
	_update_dialogue()

func _update_dialogue() -> void:
	dialogue_text.text = dialogue_manager.get_current_text()
	for child in choices_container.get_children():
		child.queue_free()
	for choice in dialogue_manager.get_current_choices():
		var btn := Button.new()
		btn.text = str(choice["text"])
		btn.pressed.connect(_on_choice_pressed.bind(str(choice["id"])))
		choices_container.add_child(btn)

func _on_choice_pressed(choice_id: String) -> void:
	dialogue_manager.make_choice(choice_id)
