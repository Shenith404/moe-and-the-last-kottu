class_name Goose
extends Actor
## Sergeant Honk and any number of his friends.
var sergeant := true

func _targets() -> Dictionary:
	var t := clock
	var p := {neck = 0.0, bob = 0.0, step = 0.0, wing = 0.0, tilt = 0.0, spin = 0.0, puff = 1.0}
	match anim:
		"idle": p.merge({neck = sin(t * 2) * 3, puff = 1.0 + sin(t * 2) * 0.012}, true)
		"walk": p.merge({neck = sin(t * 10) * 9, bob = absf(sin(t * 10)) * 7, step = sin(t * 10) * 26, tilt = sin(t * 10) * 4}, true)
		"honk": p.merge({neck = 24, puff = 1.09, wing = 26}, true)
		"flap": p.merge({wing = 60 + sin(t * 26) * 50, neck = 14, bob = absf(sin(t * 13)) * 22}, true)
		"stare": p.merge({neck = 34, tilt = 6}, true)
		"sleep": p.merge({spin = -86, neck = -10, puff = 1.0 + sin(t * 1.8) * 0.03}, true)
		"salute": p.merge({wing = 122, neck = -6}, true)
		"love": p.merge({neck = 8 + sin(t * 5) * 9, tilt = sin(t * 5) * 6, wing = 18}, true)
	return p

func _tick(_dt: float) -> void:
	queue_redraw()

func head_global() -> Vector2:
	return global_transform * Vector2(facing * (64 + v("neck")), -188)

func _draw() -> void:
	shapes.clear()
	var spin := deg_to_rad(v("spin"))
	var base := Transform2D(0, Vector2(facing, 1), 0, Vector2(0, -v("bob"))) * Transform2D(spin, Vector2(0, -50)) * Transform2D(0, Vector2(0, 50))
	shapes.xf = base
	var white := tint(Pal.WHITE)
	var shade := tint(Color("d6cfe0"))
	var beak := tint(Pal.LANTERN)
	for s: float in [-1.0, 1.0]:
		var foot := Vector2(6 + s * 15 + v("step") * s, -5)
		shapes.line([Vector2(6 + s * 13, -44), foot], 9, beak)
		shapes.line([foot, foot + Vector2(20, 0)], 11, beak)
	shapes.xf = base * Transform2D(deg_to_rad(v("tilt")), Vector2(v("puff"), v("puff")), 0, Vector2.ZERO)
	shapes.poly([Vector2(-50, -92), Vector2(-112, -128), Vector2(-88, -72), Vector2(-46, -56)], white)
	shapes.ellipse(Vector2(-6, -82), Vector2(74, 50), white)
	var n := v("neck")
	var head := Vector2(62 + n, -186 + absf(n) * 0.2)
	shapes.line([Vector2(38, -92), Vector2(60 + n * 0.1, -122), Vector2(48 + n * 0.5, -154), head], 31, white)
	shapes.ellipse(Vector2(-4, -58), Vector2(58, 22), shade, false)
	shapes.circle(head, 27, white)
	var open := 3.0 + mouth_level * 24.0 + (14.0 if anim == "honk" and not talking else 0.0)
	shapes.poly([head + Vector2(18, -9), head + Vector2(72, 0 - open * 0.45), head + Vector2(20, 7)], beak)
	shapes.poly([head + Vector2(18, 5), head + Vector2(62, 7 + open), head + Vector2(16, 15)], tint(Color("d9762a")))
	draw_eyes(head + Vector2(5, -5), 9, Vector2(8, 10), Pal.WHITE if expression == "love" else tint(Color("ffe9a8")), Pal.INK, white)
	if expression in ["normal", "stern"]:
		shapes.line([head + Vector2(-12, -19), head + Vector2(24, -11)], 6, Pal.INK, false)
	if sergeant:
		shapes.poly([head + Vector2(-28, -18), head + Vector2(-32, -44), head + Vector2(8, -52), head + Vector2(30, -36), head + Vector2(26, -20)], tint(Pal.TEAL_DARK))
		shapes.poly([head + Vector2(20, -24), head + Vector2(50, -16), head + Vector2(24, -13)], tint(Pal.INK))
		shapes.circle(head + Vector2(6, -34), 7, tint(Pal.BRASS), false)
	var w := deg_to_rad(-v("wing"))
	var root := Vector2(-2, -98)
	var pts: Array = []
	for q: Vector2 in [Vector2(20, -4), Vector2(12, 34), Vector2(-34, 44), Vector2(-88, 22), Vector2(-60, 14), Vector2(-74, -2), Vector2(-20, -16)]:
		pts.append(root + q.rotated(-w))
	shapes.poly(pts, shade)
	shapes.paint(self, tint(outline), border)
