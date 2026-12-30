extends SceneTree
## A very impatient player: random clicks, keys, pauses, restarts, skips and replays, as fast as possible.
## Run headless with --fixed-fps 60.   Usage: -- seed=1 secs=40
var main: Node
var save: Node
var bad := 0
var entered := {}          ## how often RESULT began since the last choice screen
var chosen_since := 0
var counts := {}

func _initialize() -> void: _run.call_deferred()

func fail(msg: String) -> void:
	bad += 1
	if bad < 12: print("FAIL  ", msg)

func _key(code: Key, down := true) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)

func _tally(k: String) -> void: counts[k] = counts.get(k, 0) + 1

func _on_state(s: int) -> void:
	if s == main.CHOOSE: chosen_since = 0
	if s == main.RESULT and not main.replaying:
		chosen_since += 1
		if chosen_since > 1: fail("two results from one choice in " + str(main.scene.get("id")))

func _button() -> void:
	var list: Array = []
	for b: BaseButton in main.find_children("*", "BaseButton", true, false):
		if b.is_visible_in_tree() and not b.disabled and not b.is_queued_for_deletion() and b.get("text") != "Quit" and b.get("text") != "Fullscreen": list.append(b)
	if list.is_empty(): return
	var b: BaseButton = list.pick_random()
	b.pressed.emit()
	_tally("click")

func _run() -> void:
	var a := {seed = 1, secs = 40}
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=")
		if kv.size() == 2: a[kv[0]] = int(kv[1])
	seed(a.seed)
	var story: Node = root.get_node("Story")
	save = root.get_node("Save")
	save.path = "user://test_mash_%d.json" % OS.get_process_id()
	save.data = save.DEFAULT.duplicate(true)
	# Everything already seen and found, so skipping and replaying are possible.
	for id: String in story.results: save.data.seen.append(id)
	for id: String in story.scenes: save.data.seen.append(id + "_intro")
	for id: String in story.gallery: if randf() < 0.6: save.data.found.append(id)
	save.data.last_m1_ending = "m1_s7_share"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.state_changed.connect(_on_state)
	await process_frame
	var ids: Array = story.scenes.keys()
	var end := Time.get_ticks_msec() + int(a.secs) * 1000
	var n := 0
	while Time.get_ticks_msec() < end:
		n += 1
		for i in randi_range(1, 4):
			match randi() % 16:
				0, 1, 2, 3: _button()
				4, 5, 6, 7:
					_key(KEY_1 + randi() % 5)
					_tally("number key")
				8:
					_key(KEY_ESCAPE)
					_tally("escape")
				9: _key(KEY_ENTER); _key(KEY_ENTER, false)
				10: _key(KEY_SPACE, randf() < 0.7)
				11:
					if randf() < 0.3:
						main.restart_scene()
						_tally("restart")
				12:
					if randf() < 0.4:
						main.start_scene(ids.pick_random(), randf() < 0.5)
						_tally("jump")
				13:
					if main.state == main.CHOOSE:
						for o: Dictionary in main.scene.options: main.choose(o.id)
						_tally("all cards at once")
				14:
					if main.state == main.CHOOSE and main.scene.timer > 0:
						main.time_left = 0.001
						_key(KEY_1 + randi() % 3)
						_tally("last instant")
				15: if randf() < 0.1: main.start_mission("m2")
		for i in [1, 1, 1, 2, 2, 5, 12, 40].pick_random(): await process_frame
		if main.stage.get_child_count() > 1: fail("%d shows on stage" % main.stage.get_child_count())
		if main.state == main.MENU and main.current != null: fail("a show is running behind the menu")
		if main.state == main.CHOOSE and not is_instance_valid(main.hud._cards): fail("no cards on the choice screen")
		if main.state == main.PANEL and not is_instance_valid(main.hud._panel): fail("no result panel")
		if paused and main.menus.page == "": fail("paused without a pause menu")
		if main.state != main.RESULT and main.state != main.INTRO and Engine.time_scale != 1.0: fail("slow motion left on")
		if main.state == main.MENU and main.menus.page == "": fail("empty menu")
		if root.get_node("Sound").get_child_count() > 4: fail("sounds left behind")
	print("rounds %d  actions %s" % [n, counts])
	print("MASH seed %d: PROBLEMS %d" % [a.seed, bad])
	for f: String in [save.path, save.path + ".bak"]: DirAccess.remove_absolute(f)
	if main.current: main.stop_show()
	await root.get_node("Sound").hush()
	quit(1 if bad else 0)
