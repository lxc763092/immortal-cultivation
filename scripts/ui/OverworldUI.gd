extends Node2D

# 主世界控制器：UI 编排（移动交给 PlayerController）

onready var player = $Player
onready var ui_layer = $UILayer

var encounter_manager = null
var dialogue_manager = null

var popup = null

func _ready():
    encounter_manager = get_node("/root/EncounterManager")
    dialogue_manager = get_node("/root/DialogueManager")
    get_node("/root/EventBus").connect("encounter_triggered", self, "_on_encounter_triggered")
    dialogue_manager.connect("dialogue_started", self, "_on_dialogue_started")
    player.position = Vector2(400, 300)

func _on_encounter_triggered(encounter):
    _show_encounter(encounter)

func _show_encounter(encounter):
    if popup != null:
        return
    popup = ColorRect.new()
    popup.color = Color(0, 0, 0, 0.72)
    popup.set_anchors_preset(Control.PRESET_WIDE)
    ui_layer.add_child(popup)

    var panel = PanelContainer.new()
    panel.rect_min_size = Vector2(560, 320)
    panel.rect_position = Vector2(360, 200)
    popup.add_child(panel)

    var box = VBoxContainer.new()
    box.add_constant_override("separation", 12)
    panel.add_child(box)

    var title = Label.new()
    title.text = "【奇遇】" + str(encounter.get("name", "未知"))
    title.add_color_override("font_color", Color(1, 0.85, 0.4))
    box.add_child(title)

    var desc = Label.new()
    desc.text = str(encounter.get("description", ""))
    desc.autowrap = true
    desc.rect_min_size = Vector2(520, 80)
    box.add_child(desc)

    var choices = encounter.get("choices", [])
    for i in range(choices.size()):
        var btn = Button.new()
        btn.text = str(choices[i].get("text", "选择"))
        btn.connect("pressed", self, "_on_choice_pressed", [encounter, i])
        box.add_child(btn)

    get_tree().paused = false

func _on_choice_pressed(encounter, index):
    var result = encounter_manager.resolve_choice(encounter, index)
    _close_popup()
    _show_result(result)

func _show_result(result):
    var reward = result.get("reward", {})
    var lines = ["选择：" + str(result.get("choice", ""))]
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

    var toast = Label.new()
    toast.text = PoolStringArray(lines).join("\n")
    toast.rect_position = Vector2(40, 600)
    toast.add_color_override("font_color", Color(0.85, 1, 0.85))
    ui_layer.add_child(toast)
    yield(get_tree().create_timer(2.5), "timeout")
    if is_instance_valid(toast):
        toast.queue_free()

func _close_popup():
    if popup != null and is_instance_valid(popup):
        popup.queue_free()
    popup = null

func _on_dialogue_started(npc_id):
    var dialogue_ui = preload("res://scenes/ui/DialogueUI.tscn").instance()
    ui_layer.add_child(dialogue_ui)

func _unhandled_input(event):
    if event.is_action_pressed("interact"):
        var gs = get_node("/root/GameState")
        var npc_id = "master_yunxiao"
        if gs.current_location == "seven_mysteries":
            npc_id = "master_yunxiao"
        dialogue_manager.start_dialogue(npc_id)

    if event.is_action_pressed("ui_cancel"):
        get_node("/root/SaveManager").save_game()
