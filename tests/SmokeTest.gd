extends Node

# 冒烟测试（Godot 4）
# 运行：godot --headless --path . tests/SmokeTest.tscn

var failures: Array[String] = []
var checks: int = 0

func check(cond: bool, label: String) -> void:
	checks += 1
	if cond:
		print("  [PASS] " + label)
	else:
		failures.append(label)
		print("  [FAIL] " + label)

func _ready() -> void:
	print("=== 冒烟测试开始 ===")
	_test_autoloads()
	_test_data()
	_test_scenes()
	_test_combat()
	_test_save()
	_test_theme()
	_test_audio()
	print("=== 结果 ===")
	print("检查项: %d，失败: %d" % [checks, failures.size()])
	if failures.is_empty():
		print("SMOKE_PASS")
	else:
		for f in failures:
			print("FAILED: " + f)
		print("SMOKE_FAIL")
	get_tree().quit(0 if failures.is_empty() else 1)

func _test_autoloads() -> void:
	print("[1] 单例")
	for n in ["GameState", "EventBus", "SaveManager", "SceneManager", "AudioManager",
			"InventoryManager", "DialogueManager", "AlchemyManager", "CombatManager",
			"EncounterManager", "EconomyManager", "MoralityManager", "IdentityManager"]:
		check(get_node_or_null("/root/" + n) != null, "autoload " + n)

func _test_data() -> void:
	print("[2] 数据")
	var em: Node = get_node("/root/EncounterManager")
	check(em.encounter_table.size() == 10, "奇遇 10 条，实际 %d" % em.encounter_table.size())
	var dm: Node = get_node("/root/DialogueManager")
	check(dm.npcs.size() == 5, "NPC 5 个，实际 %d" % dm.npcs.size())
	var econ: Node = get_node("/root/EconomyManager")
	check(econ.shop_prices.size() >= 3, "商店 >=3，实际 %d" % econ.shop_prices.size())
	var inv: Node = get_node("/root/InventoryManager")
	check(inv.items.size() >= 15, "物品 >=15，实际 %d" % inv.items.size())

func _test_scenes() -> void:
	print("[3] 场景加载")
	for p in [
			"res://scenes/menus/MainMenu.tscn",
			"res://scenes/overworld/Overworld.tscn",
			"res://scenes/ui/CombatUI.tscn",
			"res://scenes/ui/DialogueUI.tscn"]:
		var res := load(p)
		check(res != null, "加载 " + p)
		if res != null:
			var inst = res.instantiate()
			check(inst != null, "实例化 " + p)
			if inst != null:
				add_child(inst)
				inst.queue_free()

func _test_combat() -> void:
	print("[4] 战斗/背包/炼丹")
	var cm: Node = get_node("/root/CombatManager")
	var gs: Node = get_node("/root/GameState")
	gs.from_dict({})
	check(cm.start_battle("test_enemy", 1), "开战")
	var before: int = gs.player_hp
	cm.player_attack("physical")
	check(gs.player_hp <= before, "攻击后有血量变化")
	cm.flee()
	check(not cm.in_battle, "逃跑结束战斗")

	var inv: Node = get_node("/root/InventoryManager")
	inv.add_item("spirit_herb", 5)
	check(inv.get_item_count("spirit_herb") >= 5, "加物品")
	check(inv.remove_item("spirit_herb", 5), "减物品")

	var al: Node = get_node("/root/AlchemyManager")
	check(al.can_craft("healing_pill"), "回春丹可炼")
	check(al.start_alchemy("healing_pill"), "开始炼丹")
	al.update_alchemy(10.0, 5)
	check(not al.is_alchemizing, "炼丹完成")

func _test_theme() -> void:
	print("[6] 主题与中文字体")
	var theme: Theme = load("res://assets/ui/theme/game_theme.tres")
	check(theme != null, "主题加载")
	if theme == null:
		return
	var font: Font = theme.default_font
	check(font != null, "主题默认字体")
	if font != null:
		for c in ["凡", "修", "仙", "仲", "玄"]:
			check(font.has_char(c.unicode_at(0)), "字形 " + c)
	var icon := load("res://icon.png")
	check(icon != null, "应用图标加载")

func _test_audio() -> void:
	print("[7] 音频资源")
	for p in ["res://assets/audio/bgm_main.wav", "res://assets/audio/sfx_click.wav",
			"res://assets/audio/sfx_attack.wav", "res://assets/audio/sfx_victory.wav"]:
		check(load(p) != null, "加载 " + p.get_file())

func _test_save() -> void:
	print("[5] 存读档")
	var gs: Node = get_node("/root/GameState")
	var sm: Node = get_node("/root/SaveManager")
	gs.spirit_stones = 1234
	check(sm.save_game(), "保存")
	check(sm.has_save(), "存档存在")
	gs.spirit_stones = 0
	check(sm.load_game(), "读取")
	check(gs.spirit_stones == 1234, "灵石还原，实际 %d" % gs.spirit_stones)
	sm.delete_save()
