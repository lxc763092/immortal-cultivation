extends SceneTree

# 截图工具（用于可视化验收）
# 用法: godot4 --path . --script tools/shot.gd -- <scene> <out.png> [frames]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		print("用法: -- <scene> <out.png> [frames]")
		quit(2)
		return
	var scene_path: String = args[0]
	var out_path: String = args[1]
	var frames: int = int(args[2]) if args.size() > 2 else 40
	var action: String = args[3] if args.size() > 3 else ""
	var packed := load(scene_path)
	if packed == null:
		print("SHOT_FAIL 无法加载 ", scene_path)
		quit(1)
		return
	var inst = packed.instantiate()
	root.add_child(inst)
	if action == "battle":
		await process_frame
		root.get_node("/root/CombatManager").start_battle("山野妖兽", 1)
	for i in range(frames):
		await process_frame
	var img := root.get_texture().get_image()
	var err := img.save_png(out_path)
	print("SHOT_%s %s -> %s (%dx%d)" % ["OK" if err == OK else "FAIL", scene_path, out_path, img.get_width(), img.get_height()])
	quit(0 if err == OK else 1)
