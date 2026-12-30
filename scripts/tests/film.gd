extends SceneTree
## Plays results in the real game and saves pictures along the way.
## Run with --fixed-fps 30 --disable-vsync.
## Usage: --script res://scripts/tests/film.gd -- id=m1_s1_umbrella every=1.0 [speed=1] [size=1280x720]
## id can also be intro:m1_s1, open:sneak, menu, cards:m1_s1, gallery, settings, missions, credits, pause
var args := {every = "1.0", speed = "1", size = "1280x720"}

func _initialize() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	_run.call_deferred()

func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func _grab() -> Image:
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	if im.get_width() > im.get_height() * 2:      # ultrawide: keep its shape inside the small picture
		im.resize(480, int(480.0 * im.get_height() / im.get_width()), Image.INTERPOLATE_BILINEAR)
		var tall := Image.create(480, 270, false, Image.FORMAT_RGB8)
		tall.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(0, 30))
		return tall
	im.resize(480, 270, Image.INTERPOLATE_BILINEAR)
	return im

## Joins the small pictures into one sheet, four across.
func _sheet(pics: Array, path: String) -> void:
	if pics.is_empty(): return
	var rows := ceili(pics.size() / 4.0)
	var sheet := Image.create(4 * 484, rows * 274, false, Image.FORMAT_RGB8)
	for i in pics.size(): sheet.blit_rect(pics[i], Rect2i(0, 0, 480, 270), Vector2i(i % 4 * 484, i / 4 * 274))
	sheet.save_png(path)

func _run() -> void:
	var sz: PackedStringArray = args.size.split("x")
	root.size = Vector2i(int(sz[0]), int(sz[1]))
	var save: Node = root.get_node("Save")
	save.path = "user://test_film_%d.json" % OS.get_process_id()
	save.data = save.DEFAULT.duplicate(true)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.show_speed = float(args.speed)
	DirAccess.make_dir_recursive_absolute("res://builds/shots/film")
	for id: String in args.id.split(","):
		var name_ := id.replace(":", "_")
		var ticks := 0
		var parts := id.split(":")
		if id.begins_with("m"):
			if id in ["menu", "missions"]: parts = ["page", id]
			elif not root.get_node("Story").owner_scene.has(id):
				print("UNKNOWN RESULT: ", id)
				continue
			else:
				main.replaying = false
				main.start_scene(root.get_node("Story").owner_scene[id], false)
				main.choose(id)
		if id in ["gallery", "settings", "credits"]: parts = ["page", id]
		match parts[0]:
			"intro": main.start_scene(parts[1], true)
			"cards": main.start_scene(parts[1], false)
			"open":
				save.data.last_m1_ending = "m1_s7_" + parts[1]
				main.start_mission("m2")
			"page":
				main.go_menu()
				if parts[1] != "menu": main.menus.call("open_" + parts[1])
		if parts[0] in ["cards", "page"]:
			for i in 45: await process_frame
			await _shot("res://builds/shots/film/%s%s.png" % [name_, "" if args.size == "1280x720" else "_" + args.size])
			continue
		var start_state: int = main.state
		var next := 0.4
		var pics: Array = []
		while main.state == start_state and pics.size() < 60:
			await process_frame
			ticks += 1
			if ticks / 30.0 >= next:
				next += float(args.every)
				pics.append(await _grab())
		_sheet(pics, "res://builds/shots/film/%s%s.png" % [name_, "" if args.size == "1280x720" else "_" + args.size])
		print("%s: %.1f s, %d pictures" % [id, ticks / 30.0, pics.size()])
	for f in [save.path, save.path + ".bak", save.path + ".tmp"]:
		if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
	if main.current: main.stop_show()
	for f: String in [save.path, save.path + ".bak"]: DirAccess.remove_absolute(f)
	await root.get_node("Sound").hush()
	quit()
