class_name MenuArt
extends Control
## The living picture behind the menus: Moe at the market with the last plate.
const LOOK := Vector2(-330, -250)
var world := Node2D.new()

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = -60

func _ready() -> void:
	add_child(world)
	resized.connect(_fit)
	_fit()
	var bg := Backdrop.make("market")
	world.add_child(bg)
	bg.follow(LOOK)
	var moe := Humanoid.new()
	moe.position = Vector2(110, 90)
	moe.scale = Vector2.ONE * 1.6
	moe.set_anim("hold_up", true)
	moe.expression = "happy"
	world.add_child(moe)
	var dish := Prop.new()
	dish.kind = "plate"
	dish.scale = Vector2.ONE * 0.95
	world.add_child(dish)
	_moe = moe
	_dish = dish
	var g := Goose.new()
	g.position = Vector2(450, 90)
	g.facing = -1
	g.scale = Vector2.ONE * 1.2
	g.expression = "stern"
	world.add_child(g)

var _moe: Humanoid
var _dish: Prop

func _fit() -> void:
	world.position = size / 2.0 - LOOK

func _process(_dt: float) -> void:
	_dish.position = _moe.position + (_moe.hand_global("r") - _moe.global_position) + Vector2(26, -34)
