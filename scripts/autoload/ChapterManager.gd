extends Node

# 章节管理器（Godot 4）— 单场景 + 按章加载

signal chapter_loaded(chapter_id: String)
signal chapter_unloaded(chapter_id: String)
signal load_progress(progress: float)

var current_chapter_id: String = ""
var chapters_data: Dictionary = {}
var chapter_root: Node = null  # ChapterRoot 节点引用

func _ready() -> void:
	_load_chapters_data()

func _load_chapters_data() -> void:
	var file := FileAccess.open("res://data/chapters.json", FileAccess.READ)
	if file == null:
		push_error("无法打开 chapters.json")
		return
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		push_error("chapters.json 解析失败: %s" % json.get_error_message())
		return
	chapters_data = json.data

func get_chapter(id: String) -> Dictionary:
	for ch in chapters_data.get("chapters", []):
		if ch["id"] == id:
			return ch
	return {}

func get_all_chapters() -> Array:
	return chapters_data.get("chapters", [])

func is_unlocked(chapter_id: String) -> bool:
	var ch := get_chapter(chapter_id)
	if ch.is_empty():
		return false
	var cond: String = ch.get("unlock_condition", "none")
	if cond == "none":
		return true
	# 检查前置章节是否已完成（通过 SaveManager）
	var sm := get_node_or_null("/root/SaveManager")
	if sm and sm.has_method("is_chapter_completed"):
		return sm.is_chapter_completed(cond)
	return true

func load_chapter(chapter_id: String) -> void:
	if not is_unlocked(chapter_id):
		push_warning("章节未解锁: %s" % chapter_id)
		return
	# 卸载当前章节
	if current_chapter_id != "":
		unload_current()
	# 加载 pck（如果存在）
	var ch := get_chapter(chapter_id)
	var pck_path: String = ch.get("pck", "")
	if pck_path != "" and ResourceLoader.exists(pck_path):
		var ok := ProjectSettings.load_resource_pack(pck_path)
		if not ok:
			push_error("pck 加载失败: %s" % pck_path)
			return
	# 实例化章节场景
	var scene_path: String = ch.get("scene", "")
	if scene_path == "" or not ResourceLoader.exists(scene_path):
		push_error("章节场景不存在: %s" % scene_path)
		return
	var scene := load(scene_path) as PackedScene
	if scene == null:
		push_error("无法加载章节场景: %s" % scene_path)
		return
	var instance := scene.instantiate()
	if chapter_root:
		chapter_root.add_child(instance)
	current_chapter_id = chapter_id
	chapter_loaded.emit(chapter_id)

func unload_current() -> void:
	if current_chapter_id == "":
		return
	if chapter_root:
		for child in chapter_root.get_children():
			child.queue_free()
	chapter_unloaded.emit(current_chapter_id)
	current_chapter_id = ""

func get_spawn_point() -> Vector2:
	var ch := get_chapter(current_chapter_id)
	var sp: Dictionary = ch.get("spawn_point", {"x": 480, "y": 360})
	return Vector2(sp["x"], sp["y"])
