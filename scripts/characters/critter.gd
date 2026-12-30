class_name Critter
extends Actor
## Cats, the parrot, the penguin and Spoon-Bot. Small bodies, so each is redrawn as one mesh.
var kind := "cat"
var coat := Color("ff9f3f")
var prop_hat := ""

func _targets() -> Dictionary:
	var t := clock
	var p := {bob = 0.0, tilt = 0.0, arm = 10.0, sx = 1.0, sy = 1.0, step = 0.0, head = 0.0, spin = 0.0}
	match anim:
		"idle": p.merge({sy = 1.0 + sin(t * 2.4) * 0.018, head = sin(t * 1.3) * 3}, true)
		"walk": p.merge({bob = absf(sin(t * 9)) * 7, step = sin(t * 9) * 16, tilt = sin(t * 9) * 3}, true)
		"run": p.merge({bob = absf(sin(t * 15)) * 13, step = sin(t * 15) * 27, tilt = 7}, true)
		"offer", "point": p.merge({arm = 84}, true)
		"hold_up": p.merge({arm = 150}, true)
		"pounce": p.merge({arm = 122, tilt = 22, sx = 1.12, sy = 0.92}, true)
		"stamp": p.merge({arm = 60 + absf(sin(t * 10)) * 50}, true)
		"flap": p.merge({arm = 80 + sin(t * 24) * 46, bob = absf(sin(t * 12)) * 13}, true)
		"stir": p.merge({arm = 62 + sin(t * 5) * 9, tilt = sin(t * 5) * 2}, true)
		"tilt": p.merge({head = 19}, true)
		"shake": p.merge({head = sin(t * 22) * 5, bob = absf(sin(t * 22)) * 4}, true)
		"folded": p.merge({sy = 0.34, sx = 1.1, arm = 0}, true)
	return p

func _tick(_dt: float) -> void:
	queue_redraw()

func _m() -> Transform2D:
	return Transform2D(deg_to_rad(v("tilt")) * facing, Vector2(v("sx") * facing, v("sy")), 0, Vector2(0, -v("bob")))

func head_global() -> Vector2:
	return global_transform * (_m() * Vector2(0, {"cat": -118.0, "parrot": -120.0, "penguin": -128.0, "spoonbot": -250.0}[kind]))

func hand_global(_side := "r") -> Vector2:
	if kind == "spoonbot": return global_transform * (_m() * (Vector2(70, -170) + Vector2(sin(deg_to_rad(v("arm"))), cos(deg_to_rad(v("arm")))) * 185))
	return global_transform * (_m() * (Vector2(24, -62) + Vector2(sin(deg_to_rad(v("arm"))), cos(deg_to_rad(v("arm")))) * 46))

func _draw() -> void:
	shapes.clear()
	shapes.xf = _m()
	call("_" + kind)
	shapes.paint(self, tint(outline), border)

func _arm(from: Vector2, len_: float, w: float, c: Color, back := 0.0) -> Vector2:
	var a := deg_to_rad(v("arm") + back)
	var end := from + Vector2(sin(a), cos(a)) * len_
	shapes.line([from, end], w, c)
	return end

func _cat() -> void:
	var c := tint(coat)
	var dark := tint(coat.darkened(0.25))
	var sway := sin(clock * 2.6) * 17
	shapes.line([Vector2(-26, -20), Vector2(-60, -28), Vector2(-74 + sway * 0.4, -66), Vector2(-62 + sway, -98)], 15, c)
	for s: float in [-1.0, 1.0]: shapes.line([Vector2(12 * s, -30), Vector2(12 * s + v("step") * s, -6), Vector2(12 * s + v("step") * s + 9, -6)], 13, c)
	_arm(Vector2(-18, -66), 42, 12, dark, -v("arm") * 1.6 if anim != "pounce" else 9.0)
	shapes.ellipse(Vector2(0, -50), Vector2(33, 40), c)
	shapes.poly([Vector2(-31, -72), Vector2(31, -72), Vector2(33, -36), Vector2(6, -26), Vector2(0, -50), Vector2(-6, -26), Vector2(-33, -36)], tint(Pal.PLUM_LIGHT))
	for i in 2: shapes.circle(Vector2(8, -56 + i * 15), 3.5, tint(Pal.BRASS), false)
	var keep := shapes.xf
	shapes.xf = keep * Transform2D(deg_to_rad(v("head")), Vector2(0, -90)) * Transform2D(0, Vector2(0, 90))
	for s: float in [-1.0, 1.0]:
		shapes.poly([Vector2(33 * s, -128), Vector2(37 * s, -172), Vector2(7 * s, -148)], c)
		shapes.poly([Vector2(29 * s, -136), Vector2(32 * s, -159), Vector2(15 * s, -147)], tint(Color("f7b7a8")), false)
	shapes.ellipse(Vector2(0, -118), Vector2(41, 34), c)
	for i in 3: shapes.line([Vector2(-9 + i * 9, -148), Vector2(-7 + i * 7, -138)], 5, dark, false)
	draw_eyes(Vector2(5, -122), 16, Vector2(10, 12), tint(Color("f4f7a8")), Pal.INK, c)
	shapes.poly([Vector2(0, -108), Vector2(10, -108), Vector2(5, -102)], tint(Color("f7b7a8")), false)
	draw_mouth(Vector2(5, -96), 11, Pal.INK)
	for s: float in [-1.0, 1.0]:
		for i in 2: shapes.line([Vector2(5 + 21 * s, -106 + i * 7), Vector2(5 + 52 * s, -110 + i * 13)], 2.5, tint(Pal.WHITE), false)
	if prop_hat == "glasses":
		for s: float in [-1.0, 1.0]: shapes.arc(Vector2(5 + 16 * s, -122), 14, 0, TAU, 4, tint(Pal.BRASS))
	elif prop_hat == "cap":
		shapes.poly([Vector2(-35, -138), Vector2(-26, -168), Vector2(26, -168), Vector2(35, -138)], tint(Pal.INK))
		shapes.line([Vector2(-22, -140), Vector2(54, -138)], 7, tint(Pal.INK))
		shapes.circle(Vector2(4, -153), 6, tint(Pal.BRASS), false)
	shapes.xf = keep
	_arm(Vector2(22, -66), 46, 13, c)

func _parrot() -> void:
	shapes.poly([Vector2(-14, -40), Vector2(-46, 14), Vector2(4, -14)], tint(Pal.TEAL))
	shapes.ellipse(Vector2(0, -58), Vector2(34, 48), tint(Pal.CHILLI))
	for s: float in [-1.0, 1.0]: shapes.line([Vector2(9 * s, -14), Vector2(9 * s, 0), Vector2(9 * s + 12, 0)], 6, tint(Pal.BRASS))
	shapes.circle(Vector2(8, -120), 32, tint(Pal.CHILLI))
	for i in 3: shapes.line([Vector2(-6 + i * 6, -148), Vector2(-22 + i * 9, -180 + absf(i - 1) * 8)], 10, tint(Pal.LANTERN))
	var o := mouth_level * 17
	shapes.poly([Vector2(32, -138), Vector2(66, -120 - o * 0.4), Vector2(58, -108), Vector2(32, -118)], tint(Pal.BRASS))
	shapes.poly([Vector2(32, -112), Vector2(54, -102 + o), Vector2(30, -98)], tint(Pal.BRASS_DARK))
	draw_eyes(Vector2(12, -126), 10, Vector2(9, 11), tint(Pal.WHITE), Pal.INK, tint(Pal.CHILLI))
	_arm(Vector2(-6, -84), 58, 24, tint(Pal.TEAL))

func _penguin() -> void:
	for s: float in [-1.0, 1.0]: shapes.ellipse(Vector2(20 * s + 5 + v("step") * s * 0.5, -5), Vector2(19, 9), tint(Pal.LANTERN))
	shapes.ellipse(Vector2(0, -78), Vector2(52, 76), tint(Pal.INK))
	shapes.ellipse(Vector2(11, -64), Vector2(36, 56), tint(Pal.WHITE), false)
	draw_eyes(Vector2(13, -122), 13, Vector2(9, 10), tint(Pal.WHITE), Pal.INK, tint(Pal.INK))
	shapes.poly([Vector2(8, -112), Vector2(47, -103 + mouth_level * 7), Vector2(8, -96)], tint(Pal.LANTERN))
	shapes.poly([Vector2(-34, -142), Vector2(-28, -166), Vector2(28, -166), Vector2(34, -142)], tint(Color("37506b")))
	shapes.line([Vector2(-30, -142), Vector2(50, -140)], 7, tint(Pal.INK))
	_arm(Vector2(38, -92), 50, 17, tint(Pal.INK))

func _spoonbot() -> void:
	var st := tint(Pal.STEEL)
	var sd := tint(Pal.STEEL_DARK)
	for s: float in [-1.0, 1.0]:
		shapes.line([Vector2(34 * s, -62), Vector2(34 * s + v("step") * s, -18)], 21, sd)
		shapes.rect(Rect2(34 * s - 28 + v("step") * s, -23, 58, 23), st, true, 6)
	shapes.line([Vector2(-72, -166), Vector2(-104, -118), Vector2(-88, -76)], 17, sd)
	shapes.circle(Vector2(-88, -70), 15, st)
	shapes.rect(Rect2(-76, -200, 152, 142), st, true, 15)
	shapes.rect(Rect2(34, -200, 42, 142), tint(Color("98a4b1")), false, 13)
	shapes.rect(Rect2(-48, -172, 80, 53), tint(Pal.INK), false, 7)
	var lights: Array[Color] = [Pal.CHILLI, Pal.GLOW, Pal.TEAL]
	for i in 3: shapes.circle(Vector2(-31 + i * 24, -145), 8, tint(lights[i] if (int(clock * 3) + i) % 3 else Pal.STEEL_DARK), false)
	var keep := shapes.xf
	shapes.xf = keep * Transform2D(deg_to_rad(v("head")), Vector2(0, -205)) * Transform2D(0, Vector2(0, 205))
	shapes.line([Vector2(0, -200), Vector2(0, -224)], 27, sd)
	shapes.line([Vector2(0, -300), Vector2(0, -330)], 6, sd)
	shapes.circle(Vector2(0, -334), 10, tint(Pal.CHILLI if int(clock * 2) % 2 else Pal.GLOW))
	shapes.rect(Rect2(-60, -304, 120, 86), st, true, 13)
	shapes.rect(Rect2(-46, -291, 98, 58), tint(Pal.INK), false, 9)
	draw_eyes(Vector2(6, -266), 22, Vector2(13, 15), tint(Color("8ff0e0")), Pal.INK, Pal.INK)
	shapes.line([Vector2(-12, -242), Vector2(24, -242)], 4 + mouth_level * 11, tint(Color("8ff0e0")), false)
	shapes.xf = keep
	var a := deg_to_rad(v("arm"))
	var d := Vector2(sin(a), cos(a))
	var root := Vector2(70, -170)
	shapes.line([root, root + d * 128], 19, tint(Pal.BRASS))
	shapes.circle(root, 21, sd)
	shapes.ellipse(root + d * 175, Vector2(41, 59), tint(Pal.BRASS), true, -a)
	shapes.ellipse(root + d * 175, Vector2(27, 43), tint(Pal.BRASS_DARK), false, -a)
