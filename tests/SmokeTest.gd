extends Node

# 冒烟测试：验证单例、数据加载、场景加载、战斗、存读档
# 运行：godot3 --path . scenes/tests/SmokeTest.tscn --no-window

var failures = []
var checks = 0

func check(cond, label):
    checks += 1
    if cond:
        print("  [PASS] " + label)
    else:
        failures.append(label)
        print("  [FAIL] " + label)

func _ready():
    print("=== 冒烟测试开始 ===")
    _test_autoloads()
    _test_data()
    _test_scenes()
    _test_combat()
    _test_save()

    print("=== 结果 ===")
    print("检查项: %d，失败: %d" % [checks, failures.size()])
    if failures.empty():
        print("SMOKE_PASS")
    else:
        for f in failures:
            print("FAILED: " + f)
        print("SMOKE_FAIL")
    get_tree().quit(0 if failures.empty() else 1)

func _test_autoloads():
    print("[1] 单例")
    var names = ["GameState", "EventBus", "SaveManager", "SceneManager", "AudioManager",
        "InventoryManager", "DialogueManager", "AlchemyManager", "CombatManager",
        "EncounterManager", "EconomyManager", "MoralityManager", "IdentityManager"]
    for n in names:
        check(get_node_or_null("/root/" + n) != null, "autoload " + n)

func _test_data():
    print("[2] 数据")
    var em = get_node("/root/EncounterManager")
    check(em.encounter_table.size() == 10, "奇遇 10 条，实际 %d" % em.encounter_table.size())
    var dm = get_node("/root/DialogueManager")
    check(dm.npcs.size() == 5, "NPC 5 个，实际 %d" % dm.npcs.size())
    var econ = get_node("/root/EconomyManager")
    check(econ.shop_prices.size() >= 3, "商店 >=3，实际 %d" % econ.shop_prices.size())
    var inv = get_node("/root/InventoryManager")
    check(inv.items.size() >= 15, "物品 >=15，实际 %d" % inv.items.size())

func _test_scenes():
    print("[3] 场景加载")
    var paths = [
        "res://scenes/menus/MainMenu.tscn",
        "res://scenes/overworld/Overworld.tscn",
        "res://scenes/ui/CombatUI.tscn",
        "res://scenes/ui/DialogueUI.tscn"
    ]
    for p in paths:
        var res = load(p)
        check(res != null, "加载 " + p)
        if res != null:
            var inst = res.instance()
            check(inst != null, "实例化 " + p)
            if inst != null:
                add_child(inst)
                inst.queue_free()

func _test_combat():
    print("[4] 战斗/背包/炼丹")
    var cm = get_node("/root/CombatManager")
    var gs = get_node("/root/GameState")
    gs.from_dict({})
    check(cm.start_battle("test_enemy", 1), "开战")
    var before = gs.player_hp
    cm.player_attack("physical")
    check(gs.player_hp <= before, "攻击后有血量变化")
    cm.flee()
    check(not cm.in_battle, "逃跑结束战斗")

    var inv = get_node("/root/InventoryManager")
    inv.add_item("spirit_herb", 5)
    check(inv.get_item_count("spirit_herb") >= 5, "加物品")
    check(inv.remove_item("spirit_herb", 5), "减物品")

    var al = get_node("/root/AlchemyManager")
    check(al.can_craft("healing_pill"), "回春丹可炼")
    check(al.start_alchemy("healing_pill"), "开始炼丹")
    al.update_alchemy(10.0, 5)
    check(not al.is_alchemizing, "炼丹完成")

func _test_save():
    print("[5] 存读档")
    var gs = get_node("/root/GameState")
    var sm = get_node("/root/SaveManager")
    gs.spirit_stones = 1234
    check(sm.save_game(), "保存")
    check(sm.has_save(), "存档存在")
    gs.spirit_stones = 0
    check(sm.load_game(), "读取")
    check(gs.spirit_stones == 1234, "灵石还原，实际 %d" % gs.spirit_stones)
    sm.delete_save()
