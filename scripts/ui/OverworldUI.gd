extends Node2D

# 主世界场景控制器

onready var player = $Player
onready var ui_layer = $UILayer
onready var encounter_popup = $UILayer/EncounterPopup

var encounter_manager = null
var dialogue_manager = null
var inventory_manager = null

func _ready():
    encounter_manager = get_node("/root/EncounterManager")
    dialogue_manager = get_node("/root/DialogueManager")
    inventory_manager = get_node("/root/InventoryManager")
    
    # 连接信号
    encounter_manager.connect("encounter_triggered", self, "_on_encounter_triggered")
    dialogue_manager.connect("dialogue_started", self, "_on_dialogue_started")
    
    # 初始化玩家位置
    player.position = Vector2(400, 300)

func _on_encounter_triggered(encounter_id):
    encounter_popup.show_encounter(encounter_id)

func _on_dialogue_started(npc_id):
    # 显示对话 UI
    var dialogue_ui = preload("res://scenes/ui/DialogueUI.tscn").instance()
    ui_layer.add_child(dialogue_ui)

func _process(delta):
    # 玩家移动
    var input_dir = Vector2.ZERO
    if Input.is_action_pressed("ui_right"):
        input_dir.x += 1
    if Input.is_action_pressed("ui_left"):
        input_dir.x -= 1
    if Input.is_action_pressed("ui_down"):
        input_dir.y += 1
    if Input.is_action_pressed("ui_up"):
        input_dir.y -= 1
    if input_dir != Vector2.ZERO:
        player.position += input_dir.normalized() * 200 * delta
        # 边界限制
        player.position.x = clamp(player.position.x, 32, 768)
        player.position.y = clamp(player.position.y, 32, 568)

func _input(event):
    if event.is_action_pressed("ui_accept"):
        # 检查附近 NPC
        _check_nearby_npc()

func _check_nearby_npc():
    # 简单的 NPC 检测
    pass
