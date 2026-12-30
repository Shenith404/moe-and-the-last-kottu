extends SceneTree
## Saves full size 1920x1080 store pictures. Run with --fixed-fps 30 --disable-vsync.
## Usage: -- list=m1_s4_bike@3.0,m2_s8_spicy@14   (result @ seconds, or cards:scene, or menu)   fails=12 (how often Moe has failed)
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var list := ""
	for x in OS.get_cmdline_user_args(): if x.begins_with("list="): list = x.trim_prefix("list=")
	root.borderless = true
	root.size = Vector2i(1920, 1080)
	var save: Node = root.get_node("Save")
	save.path = "user://test_shots_%d.json" % OS.get_process_id()
	save.data = save.DEFAULT.duplicate(true)
	for x in OS.get_cmdline_user_args(): if x.begins_with("fails="): save.data.fails = int(x.trim_prefix("fails="))
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	DirAccess.make_dir_recursive_absolute("res://publishing/screenshots")
	for item: String in list.split(","):
		var q := item.split("@")
		var id := q[0]
		var secs := float(q[1]) if q.size() > 1 else 1.4
		if id == "menu": main.go_menu()
		elif id.begins_with("cards:"): main.start_scene(id.trim_prefix("cards:"), false)
		else:
			main.start_scene(root.get_node("Story").owner_scene[id], false)
			main.choose(id)
		for i in int(secs * 30.0): await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://publishing/screenshots/%s.png" % id.replace("cards:", "choice_"))
		print("shot ", id)
	main.stop_show()
	for f: String in [save.path, save.path + ".bak"]: DirAccess.remove_absolute(f)
	await root.get_node("Sound").hush()
	quit()
