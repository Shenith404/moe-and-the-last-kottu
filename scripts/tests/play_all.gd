extends SceneTree
## Plays intros and results to the end and checks where they lead.
## Run headless with --fixed-fps 60, so it uses simulated time and runs much faster than real time.
## Usage: -- scenes=m1_s1,m1_s2   (default: all, plus the Mission 2 openings)
var main: Node
var story: Node
var save: Node
var bad := 0
var frames := 0

func _initialize() -> void: _run.call_deferred()

func fail(msg: String) -> void:
	bad += 1
	print("FAIL  ", msg)

func _until_leaves(state: int, limit: float) -> float:
	var n := 0
	var show: Node = main.current
	while main.state == state and main.current == show and n < limit * 60.0:
		await process_frame
		n += 1
	return n / 60.0

func _run() -> void:
	var want: Array = []
	for x in OS.get_cmdline_user_args():
		if x.begins_with("scenes="): want = Array(x.trim_prefix("scenes=").split(","))
	story = root.get_node("Story")
	save = root.get_node("Save")
	save.path = "user://test_play_%d.json" % OS.get_process_id()
	save.data = save.DEFAULT.duplicate(true)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var all := want.is_empty()
	if all: want = story.scenes.keys()
	if all or "open" in want:
		want.erase("open")
		for how: String in ["", "sneak", "tuktuk", "share"]:
			save.data.last_m1_ending = "m1_s7_" + how if how != "" else ""
			main.start_mission("m2")
			var expect: String = {"": "m2_open_a", "sneak": "m2_open_a", "tuktuk": "m2_open_b", "share": "m2_open_c"}[how]
			if main._seen_id != expect: fail("ending '%s' opened %s" % [how, main._seen_id])
			var s := await _until_leaves(main.INTRO, 60)
			if main.scene.get("id") != "m2_s1": fail("opening %s did not lead to m2_s1" % expect)
			print("ok    opening %-10s %5.1f s" % [how, s])
	var played := 0
	for id: String in want:
		var sc: Dictionary = story.scenes[id]
		main.start_scene(id, true)
		var t := await _until_leaves(main.INTRO, 60)
		if main.state != main.CHOOSE: fail(id + " intro did not reach the choice")
		print("ok    %-22s %5.1f s intro" % [id, t])
		if t > 14.0: print("LONG  ", id, " intro")
		var list: Array = sc.options.duplicate()
		if sc.too_slow: list.append(sc.too_slow)
		for o: Dictionary in list:
			main.start_scene(id, false)
			if o.result == "slow":
				var waited := await _until_leaves(main.CHOOSE, 12)
				if absf(waited - 8.0) > 0.2: fail("%s timer ran %.2f s" % [id, waited])
				if main.result.get("id") != o.id: fail("timeout did not play " + o.id)
			else: main.choose(o.id)
			var left: Array = main.current.queue.duplicate()
			t = await _until_leaves(main.RESULT, 90)
			var ok := true
			if o.result == "works": ok = main.state == main.INTRO and main.scene.id == sc.next
			else: ok = main.state == main.PANEL and save.has(o.id)
			if not ok: fail("%s went to state %d" % [o.id, main.state])
			var low := 20.0 if o.result == "ending" else 6.0
			var high := 40.0 if o.result == "ending" else 15.5
			print("%s %-22s %5.1f s %s" % ["ok   " if ok else "BAD  ", o.id, t, "" if t >= low and t <= high else "<-- LENGTH"])
			played += 1
	print("RESULTS PLAYED: %d   PROBLEMS: %d" % [played, bad])
	for f in [save.path, save.path + ".bak", save.path + ".tmp"]:
		if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
	if main.current: main.stop_show()
	await root.get_node("Sound").hush()
	quit(1 if bad else 0)
