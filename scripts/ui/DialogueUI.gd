extends Control

# 对话 UI 控制器

onready var npc_name_label = $Panel/NPCName
onready var dialogue_text = $Panel/DialogueText
onready var choices_container = $Panel/ChoicesContainer

var dialogue_manager = null

func _ready():
    dialogue_manager = get_node("/root/DialogueManager")
    dialogue_manager.connect("dialogue_started", self, "_on_dialogue_started")
    dialogue_manager.connect("dialogue_ended", self, "_on_dialogue_ended")
    dialogue_manager.connect("choice_made", self, "_on_choice_made")
    hide()

func _on_dialogue_started(npc_id):
    var npc_list = dialogue_manager.get_npc_list()
    for npc in npc_list:
        if npc["id"] == npc_id:
            npc_name_label.text = npc["name"] + " - " + npc["title"]
            break
    _update_dialogue()
    show()

func _on_dialogue_ended():
    hide()

func _on_choice_made(choice_id):
    _update_dialogue()

func _update_dialogue():
    dialogue_text.text = dialogue_manager.get_current_text()
    # 清空旧选项
    for child in choices_container.get_children():
        child.queue_free()
    # 添加新选项
    var choices = dialogue_manager.get_current_choices()
    for choice in choices:
        var btn = Button.new()
        btn.text = choice["text"]
        btn.connect("pressed", self, "_on_choice_pressed", [choice["id"]])
        choices_container.add_child(btn)

func _on_choice_pressed(choice_id):
    dialogue_manager.make_choice(choice_id)
