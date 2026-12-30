extends SceneTree
## Saves a picture of every prop, to check the drawings.
func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	var src := FileAccess.get_file_as_string("res://scripts/stage/prop.gd")
	var names: Array = []
	for m in RegEx.create_from_string("func _p_(\\w+)").search_all(src): names.append(m.get_string(1))
	var bgc := ColorRect.new()
	bgc.color = Pal.PLUM_MID
	bgc.size = Vector2(1920, 1080)
	root.add_child(bgc)
	for i in names.size():
		var q: Node2D = load("res://scripts/stage/prop.gd").new()
		q.kind = names[i]
		var big: bool = names[i].begins_with("big_") or names[i] in ["bags", "curtain", "lunchboxes", "goosecrowd", "building", "plane", "banner", "box", "spot", "chair", "bubblewrap", "ticket", "rope", "wraps"]
		q.scale = Vector2.ONE * (0.32 if big else 0.62)
		q.level = 0.5
		q.position = Vector2(70 + (i % 17) * 113, 75 + (i / 17) * 125 + (45 if big else 0))
		root.add_child(q)
	for i in 20: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://builds/shots/props.png")
	print("props: ", names.size())
	quit()
