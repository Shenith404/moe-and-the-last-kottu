extends SceneTree
## Measures drawing cost. Usage: -- scene=m1_s1 [secs=4]
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var args := {scene = "m1_s1", secs = "4"}
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=")
		args[kv[0]] = kv[1]
	root.size = Vector2i(1920, 1080)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	for id: String in args.scene.split(","):
		var show: Node2D = load("res://scripts/stage/shows/%s.gd" % id).new()
		root.add_child(show)
		show.set_stage()
		for i in 20: await process_frame
		var t0 := Time.get_ticks_usec()
		var n := 0
		var worst := 0.0
		var last := t0
		var proc := 0.0
		var rc := 0.0
		var rg := 0.0
		while Time.get_ticks_usec() - t0 < float(args.secs) * 1e6:
			await process_frame
			var now := Time.get_ticks_usec()
			worst = maxf(worst, (now - last) / 1000.0)
			last = now
			n += 1
			proc += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			rc += RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())
			rg += RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
		print("%s: %.0f fps, worst %.1f ms | script %.1f ms, render cpu %.1f ms, gpu %.1f ms, draw calls %d" % [id, n / float(args.secs), worst, proc / n, rc / n, rg / n, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		show.free()
	quit()
