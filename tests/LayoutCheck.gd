extends Node

# 布局体检：无渲染环境下检查控件是否越界/重叠/文字溢出
# 运行: godot4 --headless --path . tests/LayoutCheck.tscn

const VIEW := Vector2(1280, 720)
const SCENES := [
	"res://scenes/menus/MainMenu.tscn",
	"res://scenes/overworld/Overworld.tscn",
	"res://scenes/ui/HUD.tscn",
	"res://scenes/ui/CombatUI.tscn",
	"res://scenes/ui/DialogueUI.tscn",
]

var issues: Array[String] = []
var checked := 0

var _viewport: SubViewport

func _ready() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(int(VIEW.x), int(VIEW.y))
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	for path in SCENES:
		await _check_scene(path)
	print("=== 布局体检 ===")
	print("控件数: %d，问题: %d" % [checked, issues.size()])
	if issues.is_empty():
		print("LAYOUT_PASS")
	else:
		for i in issues:
			print("LAYOUT: " + i)
		print("LAYOUT_FAIL")
	get_tree().quit(0 if issues.is_empty() else 1)

func _check_scene(path: String) -> void:
	var packed := load(path)
	if packed == null:
		issues.append(path + ": 无法加载")
		return
	var inst: Node = packed.instantiate()
	_viewport.add_child(inst)
	if inst is CanvasItem:
		(inst as CanvasItem).show()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	if inst is Control:
		(inst as Control).position = Vector2.ZERO
	_scan(inst, path)
	inst.queue_free()

func _scan(node: Node, scene: String) -> void:
	for child in node.get_children():
		if child is Control and (child as Control).is_visible_in_tree():
			_judge(child as Control, scene)
		_scan(child, scene)

func _judge(c: Control, scene: String) -> void:
	checked += 1
	var r := c.get_global_rect()
	var name := scene.get_file() + ":" + str(c.get_path())
	# 越界（允许 2px 误差）
	if r.position.x < -2 or r.position.y < -2:
		issues.append("%s 位置为负 %s" % [name, str(r.position)])
	if (r.size.x <= 0 or r.size.y <= 0) and c.get_child_count() > 0:
		issues.append("%s 尺寸为零 %s" % [name, str(r.size)])
	if r.end.x > VIEW.x + 2 or r.end.y > VIEW.y + 2:
		# 主世界背景允许大于视口
		if not (c is ColorRect and scene.ends_with("Overworld.tscn") and c.name == "Backdrop"):
			issues.append("%s 超出视口 %s" % [name, str(r.end)])
	# 文本溢出
	if c is Label:
		var label := c as Label
		if label.text != "" and label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var font := label.get_theme_font("font")
			var size := int(label.get_theme_font_size("font_size"))
			if font != null:
				var text_w := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
				if text_w > label.size.x + 4:
					issues.append("%s 文字溢出(需要 %.0f px, 可用 %.0f px): %s" % [name, text_w, label.size.x, label.text])
	# 按钮文字溢出
	if c is Button:
		var btn := c as Button
		var font := btn.get_theme_font("font")
		var size := int(btn.get_theme_font_size("font_size"))
		if font != null and btn.text != "":
			var text_w := font.get_string_size(btn.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			if text_w > btn.size.x - 8:
				issues.append("%s 按钮文字溢出(需要 %.0f, 可用 %.0f): %s" % [name, text_w, btn.size.x, btn.text])
	# 子控件互相重叠（仅检查非容器布局的兄弟，背景层除外）
	if c.get_parent() is Container:
		return
	if c is ColorRect and c.anchor_right >= 0.99 and c.anchor_bottom >= 0.99:
		return
	var siblings: Array[Control] = []
	for s in c.get_parent().get_children():
		if s is Control and (s as Control).is_visible_in_tree():
			var sc := s as Control
			if sc is ColorRect and sc.anchor_right >= 0.99 and sc.anchor_bottom >= 0.99:
				continue
			if not (sc is Label or sc is Button or sc is ProgressBar):
				continue
			siblings.append(sc)
	var interactive := func(cc: Control) -> bool:
		return cc is Label or cc is Button or cc is ProgressBar
	if not interactive.call(c):
		return
	if siblings.size() > 1 and siblings[0] == c:
		for i in range(siblings.size()):
			for j in range(i + 1, siblings.size()):
				var a := siblings[i].get_global_rect()
				var b := siblings[j].get_global_rect()
				var inter := a.intersection(b)
				if inter.size.x > 4 and inter.size.y > 4:
					issues.append("%s 兄弟控件重叠: %s / %s" % [scene.get_file(), siblings[i].name, siblings[j].name])
