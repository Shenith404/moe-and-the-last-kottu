extends SceneTree
## Saves style pictures into builds/shots. Run: godot --path . --script res://scripts/tests/style_sheet.gd

var _world: Node2D
var _bg: Backdrop
var _cam: Camera2D

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://builds/shots")
	_run()

func _person(who: String, x: float, anim: String, expr := "normal", face := 1.0, extra := "") -> Humanoid:
	var h := Humanoid.new()
	h.who = who
	h.extra = extra
	h.position = Vector2(x, 40)
	h.facing = face
	h.expression = expr
	h.set_anim(anim)
	_world.add_child(h)
	return h

func _fresh(cam := Vector2(0, -330), zoom := 1.0) -> void:
	if _world: _world.free()
	_world = Node2D.new()
	root.add_child(_world)
	_bg = Backdrop.make("market")
	_world.add_child(_bg)
	_cam = Camera2D.new()
	_cam.position = cam
	_cam.zoom = Vector2(zoom, zoom)
	_world.add_child(_cam)
	_bg.follow(cam)

func _shot(n: String) -> void:
	for i in 50: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://builds/shots/%s.png" % n)

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	_fresh()
	_person("moe", -560, "point", "happy")
	var c := _person("clang", 90, "shout", "angry", -1)
	c.talking = true
	c.mouth_level = 0.8
	var g := Goose.new()
	g.position = Vector2(610, 40)
	g.facing = -1
	g.expression = "stern"
	_world.add_child(g)
	await _shot("style_main")
	_fresh(Vector2(0, -300), 0.92)
	var x := -860.0
	for a: Array in [["idle", "normal"], ["walk", "happy"], ["run", "worried"], ["jump", "happy"], ["fall", "panic"], ["panic", "panic"], ["celebrate", "happy"], ["think", "sly"], ["hide", "worried"], ["squashed", "squash"], ["dizzy", "dizzy"]]:
		_person("moe", x, a[0], a[1])
		x += 172
	await _shot("style_poses")
	_fresh(Vector2(0, -300), 0.86)
	x = -900
	for a: Array in [["moe", "hips", "sly"], ["clang", "chop", "angry"], ["amma", "offer", "happy"], ["mild", "write", "bored"], ["bland", "idle", "tired"], ["person", "idle", "normal"], ["granny", "walk", "happy"], ["giant", "idle", "sleep"]]:
		_person(a[0], x, a[1], a[2])
		x += 255
	await _shot("style_cast")
	quit()
