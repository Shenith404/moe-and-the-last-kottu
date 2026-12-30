class_name MenuArt
extends SubViewportContainer
## The living picture behind the menus: Moe at the market with the last plate.
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.size_2d_override_stretch = true
	add_child(vp)
	var fit := func() -> void: vp.size_2d_override = Vector2i(size)
	resized.connect(fit)
	fit.call()
	var world := Node2D.new()
	vp.add_child(world)
	var bg := Backdrop.make("market")
	world.add_child(bg)
	var cam := Camera2D.new()
	cam.position = Vector2(-330, -250)
	world.add_child(cam)
	bg.follow(cam.position)
	var moe := Humanoid.new()
	moe.position = Vector2(140, 70)
	moe.scale = Vector2.ONE * 1.6
	moe.set_anim("hold_up", true)
	moe.expression = "happy"
	world.add_child(moe)
	var dish := Prop.new()
	dish.kind = "plate"
	dish.position = Vector2(182, -395)
	dish.scale = Vector2.ONE * 1.15
	world.add_child(dish)
	var g := Goose.new()
	g.position = Vector2(480, 70)
	g.facing = -1
	g.scale = Vector2.ONE * 1.2
	g.expression = "stern"
	world.add_child(g)
