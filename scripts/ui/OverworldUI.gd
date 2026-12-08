extends Node2D

# 主世界控制器：HUD、NPC 交互、奇遇弹窗

@onready var player: CharacterBody2D = $Player
@onready var ui_layer: CanvasLayer = $UILayer
@onready var npcs_root: Node2D = $NPCs

const INTERACT_RANGE := 96.0

var encounter_manager: Node
var dialogue_manager: Node
var hud: Control = null
var popup: ColorRect = null
var _near_npc_id: String = ""
var _combat_ui: Control = null
var _near_npc_name: String = ""

func _ready() -> void:
	encounter_manager = get_node("/root/EncounterManager")
	dialogue_manager = get_node("/root/DialogueManager")
	get_node("/root/EventBus").encounter_triggered.connect(_on_encounter_triggered)
	dialogue_manager.dialogue_started.connect(_on_dialogue_started)
	get_node("/root/CombatManager").battle_started.connect(_on_battle_started)
	get_node("/root/CombatManager").battle_ended.connect(_on_battle_ended)
	player.position = Vector2(480, 360)
	hud = preload("res://scenes/ui/HUD.tscn").instantiate()
	ui_layer.add_child(hud)
	# 章节管理：加载默认章节
	var cm := get_node("/root/ChapterManager")
	cm.chapter_root = $ChapterRoot
	cm.chapter_loaded.connect(_on_chapter_loaded)
	cm.load_chapter("ch01_blackwind")
	hud.show_objective("目标：走近 NPC，按 E 交谈；漫步荒野可能触发奇遇", 14.0)

func _process(_delta: float) -> void:
	_update_nearby_npc()

func _update_nearby_npc() -> void:
	var best_id := ""
	var best_name := ""
	var best_dist := INTERACT_RANGE
	for npc in npcs_root.get_children():
		if not (npc is Node2D):
			continue
		var dist := player.position.distance_to(npc.position)
		if dist < best_dist:
			best_dist = dist
			best_id = str(npc.get_meta("npc_id", ""))
			var name_label := npc.get_node_or_null("Name")
			best_name = name_label.text if name_label != null else best_id
	if best_id == _near_npc_id and best_name == _near_npc_name:
		return
	_near_npc_id = best_id
	_near_npc_name = best_name
	if hud == null:
		return
	if _near_npc_id == "":
		hud.set_prompt("")
	else:
		hud.set_prompt("[E] 与 %s 交谈" % _near_npc_name)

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
	panel.position = Vector2(360, 190)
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

func _on_battle_started(enemy_id: String) -> void:
	if _combat_ui != null:
		return
	_combat_ui = preload("res://scenes/ui/CombatUI.tscn").instantiate()
	ui_layer.add_child(_combat_ui)
	if hud != null:
		hud.set_prompt("")

func _on_battle_ended(result: String) -> void:
	if _combat_ui != null and is_instance_valid(_combat_ui):
		_combat_ui.queue_free()
	_combat_ui = null
	if hud != null:
		hud.show_objective("战斗结束：%s" % result, 3.0)

func _on_chapter_loaded(chapter_id: String) -> void:
	var cm := get_node("/root/ChapterManager")
	var ch: Dictionary = cm.get_chapter(chapter_id)
	var sp: Vector2 = cm.get_spawn_point()
	player.position = sp
	if hud != null:
		hud.show_objective("进入章节：" + str(ch.get("name", chapter_id)), 3.0)

func _on_dialogue_started(_npc_id: String) -> void:
	if hud != null:
		hud.set_prompt("")
	var dialogue_ui: Control = preload("res://scenes/ui/DialogueUI.tscn").instantiate()
	ui_layer.add_child(dialogue_ui)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _near_npc_id != "":
		dialogue_manager.start_dialogue(_near_npc_id)
	if event.is_action_pressed("ui_accept") and _near_npc_id == "" and _combat_ui == null:
		get_node("/root/CombatManager").start_battle("山野妖兽", 1)
	if event.is_action_pressed("ui_cancel"):
		get_node("/root/SaveManager").save_game()
		if hud != null:
			hud.show_objective("已保存", 2.0)
	# Tab 切换章节（调试用）
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		var cm := get_node("/root/ChapterManager")
		var chapters: Array = cm.get_all_chapters()
		var idx := 0
		for i in range(chapters.size()):
			if chapters[i]["id"] == cm.current_chapter_id:
				idx = (i + 1) % chapters.size()
				break
		if cm.is_unlocked(chapters[idx]["id"]):
			cm.load_chapter(chapters[idx]["id"])
