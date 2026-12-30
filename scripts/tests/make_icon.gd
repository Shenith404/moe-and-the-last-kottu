extends SceneTree
## Draws the game icon (Moe's head on a plum tile) into art/exported/icon.png.
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	root.size = Vector2i(512, 512)
	root.content_scale_size = Vector2i(512, 512)
	root.transparent_bg = true
	var bg := Node2D.new()
	var tile := StyleBoxFlat.new()
	tile.bg_color = Pal.PLUM_LIGHT
	tile.border_color = Pal.GLOW
	tile.set_border_width_all(20)
	tile.set_corner_radius_all(110)
	tile.corner_detail = 16
	bg.draw.connect(func() -> void: bg.draw_style_box(tile, Rect2(8, 8, 496, 496)))
	root.add_child(bg)
	var clip := Control.new()
	clip.position = Vector2(34, 0)
	clip.size = Vector2(444, 476)
	clip.clip_contents = true
	root.add_child(clip)
	var moe := Humanoid.new()
	moe.scale = Vector2.ONE * 2.55
	moe.position = Vector2(214, 850)
	moe.expression = "happy"
	moe.set_anim("stiff", true)
	clip.add_child(moe)
	for i in 40: await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	im.save_png("res://art/exported/icon.png")
	quit()
