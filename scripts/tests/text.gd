extends SceneTree
## Looks for text that is cut off or off screen, on every page, for one window size.
## Usage: -- size=1280x720   (needs a window, not headless)
var main: Node
var save: Node
var bad := 0
var looked := 0

func _initialize() -> void: _run.call_deferred()

func _check(where: String) -> void:
	for i in 3: await process_frame
	var screen := Rect2(Vector2.ZERO, main.hud.size).grow(1.0)
	for c: Control in main.find_children("*", "Control", true, false):
		if not (c is Label or c is Button or c is RichTextLabel) or not c.is_visible_in_tree() or c.is_queued_for_deletion(): continue
		if c.text == "": continue
		looked += 1
		var scroll := c.get_parent()
		while scroll and not scroll is ScrollContainer: scroll = scroll.get_parent()
		var r := c.get_global_rect()
		var why := ""
		if scroll:
			var s: Rect2 = scroll.get_global_rect().grow(1.0)
			if r.position.x < s.position.x or r.end.x > s.end.x: why = "sticks out sideways"
		elif not screen.encloses(r): why = "off screen %s" % r
		if c is Label:
			if c.get_visible_line_count() < c.get_line_count(): why = "lines hidden"
			var f: Font = c.get_theme_font("font")
			var fs: int = c.get_theme_font_size("font_size")
			for word: String in c.text.split(" "):
				for w2: String in word.split("\n"):
					if c.autowrap_mode != TextServer.AUTOWRAP_OFF and f.get_string_size(w2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > c.size.x + 1.0: why = "the word %s is too wide" % w2
			var p := c.get_parent()
			if c.text.length() == 1 and c.text.is_valid_int(): p = null     # the number badge sits on the card corner on purpose
			while p and not p is ScrollContainer and p is Control:
				if (p is Button or p is PanelContainer) and not p.get_global_rect().grow(1.0).encloses(r): why = "bigger than its box"
				p = p.get_parent()
		if c.get_combined_minimum_size().x > c.size.x + 1.0 or c.get_combined_minimum_size().y > c.size.y + 1.0: why = "too small for its text"
		if why != "":
			bad += 1
			if bad < 14: print("FAIL  %s: '%s' %s" % [where, str(c.text).left(40).replace("\n", " "), why])

func _run() -> void:
	var a := {size = "1280x720"}
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=")
		if kv.size() == 2: a[kv[0]] = kv[1]
	var sz: PackedStringArray = a.size.split("x")
	var story: Node = root.get_node("Story")
	save = root.get_node("Save")
	save.path = "user://test_text_%d.json" % OS.get_process_id()
	save.data = save.DEFAULT.duplicate(true)
	save.notice = "Your save file was damaged. A copy was kept, and the game has started fresh."
	save.data.resume = "m1_s3"
	# A borderless picture of any size, also bigger than the real screen.
	root.borderless = true
	root.size = Vector2i(int(sz[0]), int(sz[1]))
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	print("window %s, game picture %s" % [root.size, main.hud.size])
	await _check("main menu")
	var dir := "res://builds/shots/sizes"
	DirAccess.make_dir_recursive_absolute(dir)
	await _shot("%s/menu_%s.png" % [dir, a.size])
	for all in 2:
		if all == 1:
			for id: String in story.gallery: save.data.found.append(id)
			save.data.last_m1_ending = "m1_s7_share"
		for page: String in ["missions", "gallery", "settings", "credits"]:
			main.menus.call("open_" + page)
			await _check(page)
			if all == 1: await _shot("%s/%s_%s.png" % [dir, page, a.size])
	for id: String in story.scenes:
		main.start_scene(id, false)
		await _check("cards " + id)
		if id == "m2_s4": await _shot("%s/cards_%s.png" % [dir, a.size])
	main.menus.toggle_pause()
	await _check("pause")
	main.menus.toggle_pause()
	for id: String in story.gallery:
		main.start_scene(story.owner_scene[id], false)
		main.choose(id)
		main.skip()
		for i in 6: await process_frame
		await _check("panel " + id)
	await _shot("%s/panel_%s.png" % [dir, a.size])
	# Every subtitle at the largest size.
	save.data.settings.subtitle_size = 2
	main.start_scene("m1_s1", false)
	main.hud.clear()
	var most := 0.0
	var longest := {}
	for id: String in story.lines:
		main.hud.show_line(story.lines[id])
		await process_frame
		await process_frame
		looked += 1
		var r: Rect2 = main.hud._sub.get_global_rect()
		if r.size.y > most:
			most = r.size.y
			longest = story.lines[id]
		if not Rect2(Vector2.ZERO, main.hud.size).encloses(r) or r.size.y > main.hud.size.y * 0.3:
			bad += 1
			print("FAIL  subtitle ", id, " ", r)
	main.hud.show_line(longest)
	for i in 3: await process_frame
	await _shot("%s/subtitle_%s.png" % [dir, a.size])
	print("TEXT %s: looked at %d texts, tallest subtitle %d, PROBLEMS %d" % [a.size, looked, most, bad])
	for f: String in [save.path, save.path + ".bak"]: DirAccess.remove_absolute(f)
	if main.current: main.stop_show()
	await root.get_node("Sound").hush()
	quit(1 if bad else 0)

func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
