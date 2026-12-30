extends SceneTree
## Checks the click-on-a-character joke and the passers-by. Run with --fixed-fps 60 (a window is needed for the picture).
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	root.borderless = true
	root.size = Vector2i(1920, 1080)
	var save: Node = root.get_node("Save")
	save.path = "user://test_poke_%d.json" % OS.get_process_id()
	save.data = save.DEFAULT.duplicate(true)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.start_scene("m1_s2", false)
	for i in 30: await process_frame
	var bad := 0
	for at: Vector2 in [Vector2(570, 480), Vector2(1180, 500), Vector2(200, 150), Vector2(570, 480)]:
		for press in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = press
			e.position = at
			e.global_position = at
			Input.parse_input_event(e)
		for i in 12: await process_frame
	print("pokes ", main.chaos._pokes, " (wanted 3: Moe, the goose, empty air, Moe)")
	if main.chaos._pokes != 3: bad += 1
	if main.state != main.CHOOSE: bad += 1
	main.chaos.visitor(0)
	for i in 150: await process_frame
	if not is_instance_valid(main.chaos._visitor): bad += 1
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute("res://builds/shots")
		root.get_texture().get_image().save_png("res://builds/shots/poke.png")
	main.choose("m1_s2_bread")
	main.chaos._visitor.free()
	main.chaos.visitor(3)
	for i in 170: await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://builds/shots/banner.png")
	main.chaos.always_goose = true
	main.chaos.judges(false)
	for i in 150: await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://builds/shots/goose.png")
	main.chaos.clear_judges()
	print("POKE: PROBLEMS ", bad)
	main.stop_show()
	for f: String in [save.path, save.path + ".bak"]: DirAccess.remove_absolute(f)
	await root.get_node("Sound").hush()
	quit()
