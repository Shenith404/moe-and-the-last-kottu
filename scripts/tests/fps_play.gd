extends SceneTree
## Plays results in real time at 1920x1080 and measures every frame. Run alone, with --disable-vsync.
## Usage: -- list=m1_s7_share,m2_s8_spicy
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var list := "m1_s1_phones,m1_s7_tuktuk,m2_s4_foodfight"
	for x in OS.get_cmdline_user_args(): if x.begins_with("list="): list = x.trim_prefix("list=")
	root.borderless = true
	root.size = Vector2i(1920, 1080)
	var save: Node = root.get_node("Save")
	save.path = "user://test_fps_%d.json" % OS.get_process_id()
	save.data = save.DEFAULT.duplicate(true)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 30: await process_frame
	for id: String in list.split(","):
		main.start_scene(root.get_node("Story").owner_scene[id], false)
		for i in 30: await process_frame
		main.choose(id)
		var times: Array[float] = []
		var spikes := ""
		var start := Time.get_ticks_usec()
		var last := start
		while main.state == main.RESULT:
			await process_frame
			var now := Time.get_ticks_usec()
			var ms := (now - last) / 1000.0
			times.append(ms)
			if ms > 25.0: spikes += " %.1fs:%.0fms" % [(now - start) / 1e6, ms]
			last = now
		var total: float = times.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
		var slow := times.filter(func(m: float) -> bool: return m > 16.7).size()
		times.sort()
		print("%-20s average %.0f fps, 99%% of frames under %.1f ms, over 16.7 ms: %d of %d |%s" % [id, times.size() / total * 1000.0, times[int(times.size() * 0.99)], slow, times.size(), spikes])
	main.stop_show()
	for f: String in [save.path, save.path + ".bak"]: DirAccess.remove_absolute(f)
	await root.get_node("Sound").hush()
	quit()
