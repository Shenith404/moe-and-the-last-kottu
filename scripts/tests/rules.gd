extends SceneTree
## Checks saves, the last instant of the timer, "No timer", skipping, unlocking and the data files.
var main: Node
var story: Node
var save: Node
var bad := 0
var good := 0

func _initialize() -> void: _run.call_deferred()

func ok(cond: bool, msg: String) -> void:
	if cond: good += 1
	else:
		bad += 1
		print("FAIL  ", msg)

func _write(p: String, text: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _clean(p: String) -> void:
	for f in DirAccess.get_files_at("user://"):
		if f.begins_with(p.get_file().get_basename()): DirAccess.remove_absolute("user://" + f)

func _fresh(p: String) -> Node:
	var s: Node = load("res://scripts/core/save_game.gd").new()
	s.path = p
	s.load_game()
	return s

func _saves() -> void:
	var p := "user://test_rules_%d.json" % OS.get_process_id()
	_clean(p)
	var s := _fresh(p)
	ok(s.notice == "" and s.data.found.is_empty(), "missing save starts fresh and quietly")
	s.find_result("m1_s1_slippers")
	s.data.last_m1_ending = "m1_s7_tuktuk"
	s.set_setting("music", 0.25)
	s.set_setting("subtitle_size", 2)
	s.free()
	s = _fresh(p)
	ok(s.has("m1_s1_slippers") and s.data.last_m1_ending == "m1_s7_tuktuk", "progress is kept after closing")
	ok(is_equal_approx(s.setting("music"), 0.25) and int(s.setting("subtitle_size")) == 2, "settings are kept after closing")
	s.free()
	var whole := FileAccess.get_file_as_string(p)
	_write(p, whole.left(whole.length() / 2))
	s = _fresh(p)
	ok(s.notice != "" and s.has("m1_s1_slippers"), "half a save: the backup is used and the player is told")
	s.free()
	var kept := Array(DirAccess.get_files_at("user://")).filter(func(f: String) -> bool: return f.begins_with(p.get_file().get_basename() + "_damaged"))
	ok(kept.size() >= 1, "a copy of the damaged save is kept")
	s = _fresh(p)
	ok(s.notice == "", "the message is shown only once")
	s.free()
	for junk: String in ["", "hello", "[]", "{}", "{\"found\":5}", "{\"found\":[1,null,{}],\"seen\":[],\"settings\":{\"music\":\"loud\",\"subtitles\":7,\"subtitle_size\":99}}"]:
		_write(p, junk)
		_write(p + ".bak", junk)
		s = _fresh(p)
		ok(s.data.settings.has("music") and s.setting("music") is float and int(s.setting("subtitle_size")) in [0, 1, 2], "junk save handled: " + junk.left(20))
		s.find_result("m2_s1_hook")
		s.free()
		s = _fresh(p)
		ok(s.has("m2_s1_hook"), "saving works again after junk: " + junk.left(20))
		s.free()
	_clean(p)

func _until(cond: Callable, secs: float) -> bool:
	for i in int(secs * 60.0):
		if cond.call(): return true
		await process_frame
	return cond.call()

func _run() -> void:
	story = root.get_node("Story")
	save = root.get_node("Save")
	save.path = "user://test_flow_%d.json" % OS.get_process_id()
	save.data = save.DEFAULT.duplicate(true)
	_saves()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	# Mission 2 stays locked until any Mission 1 ending.
	ok(not save.mission_open("m2"), "Mission 2 starts locked")
	# The last instant: a click in the same frame that the timer ends, before and after.
	var log_: Array = []
	main.state_changed.connect(func(s: int) -> void: if s == main.RESULT: log_.append(main.result.get("id")))
	var timed: Array = story.scenes.values().filter(func(s: Dictionary) -> bool: return s.timer > 0)
	ok(timed.size() == 5, "five timed scenes")
	for sc: Dictionary in timed:
		ok(int(sc.timer) == 8, sc.id + " has 8 seconds")
		for order in 4:
			main.start_scene(sc.id, false)
			log_.clear()
			main.time_left = 0.0001
			if order == 0: main.choose(sc.options[0].id)
			main._process(0.02)
			if order == 1: main.choose(sc.options[0].id)
			if order == 2:
				for o: Dictionary in sc.options: main.hud.chosen.emit(o.id)
			for i in 5: await process_frame
			ok(log_.size() == 1, "%s order %d gave %d results" % [sc.id, order, log_.size()])
			ok(main.state == main.RESULT and main.stage.get_child_count() == 1, sc.id + " plays exactly one result")
	save.data.settings.no_timer = true
	main.start_scene(timed[0].id, false)
	for i in 60 * 10: await process_frame
	ok(main.state == main.CHOOSE and not main.hud._timer.visible, "No timer: still waiting after 10 seconds")
	save.data.settings.no_timer = false
	# Pausing stops the timer.
	main.start_scene(timed[0].id, false)
	main.menus.toggle_pause()
	for i in 60 * 10: await process_frame
	ok(main.state == main.CHOOSE and main.time_left > 7.5, "the timer waits while paused")
	main.menus.toggle_pause()
	# Restart in the Mission 2 opening stays in the opening.
	save.data.last_m1_ending = "m1_s7_share"
	main.start_mission("m2")
	main.menus.toggle_pause()
	main.restart_scene()
	ok(main.state == main.INTRO and main._seen_id == "m2_open_c", "restart in the opening replays the opening")
	# Every fail: panel, saved, "Try again" goes to the cards without the intro.
	save.data.found.clear()
	main.start_scene("m1_s1", false)
	main.choose("m1_s1_slippers")
	main.skip()
	ok(main.state == main.PANEL and save.has("m1_s1_slippers"), "a fail is saved to the gallery")
	for b: Button in main.hud._panel.find_children("*", "Button", true, false): if b.text == "Try again": b.pressed.emit()
	ok(main.state == main.CHOOSE and main.scene.id == "m1_s1", "Try again goes straight to the cards")
	# Every ending: Mission 2 opens, and the gallery count is right.
	for id: String in story.gallery:
		var sc: String = story.owner_scene[id]
		main.start_scene(sc, false)
		main.choose(id)
		main.skip()
		ok(main.state == main.PANEL and save.has(id), id + " unlocks")
	ok(save.data.found.size() == 41 and story.gallery.size() == 41, "all 41 gallery entries")
	ok(save.mission_open("m2"), "Mission 2 is open")
	main.replay("m1_s7_share")
	main.skip()
	ok(main.state == main.MENU and main.menus.page == "gallery", "a replay returns to the gallery")
	# Data files: each line has a subtitle; count the ones that have a voice file.
	var no_voice := 0
	var no_text := 0
	for id: String in story.lines:
		var l: Dictionary = story.lines[id]
		if str(l.text).strip_edges() == "": no_text += 1
		if not ResourceLoader.exists("res://audio/voice/%s.ogg" % id): no_voice += 1
	ok(no_text == 0, "every line has a subtitle")
	print("VOICE lines %d, without a voice file %d" % [story.lines.size(), no_voice])
	print("RULES passed %d, PROBLEMS %d" % [good, bad])
	for f: String in [save.path, save.path + ".bak"]: DirAccess.remove_absolute(f)
	if main.current: main.stop_show()
	await root.get_node("Sound").hush()
	quit(1 if bad else 0)
