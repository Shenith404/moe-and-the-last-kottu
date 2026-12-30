class_name Prop
extends Node2D
## Every object in the game. Small props are centred on their origin (about 120 units wide).
## Names starting with "big_" stand on their origin like characters do.
var kind := "plate"
var label := ""
var t := 0.0
var level := 0.0           ## free value used by some props (0..1)
var colour := Pal.CHILLI
var outline := Pal.CREAM
var border := 5.0
var grey := 0.0
var _sig := 0
const ANIMATED := ["rocket", "clock", "blades", "plate", "fan", "soup", "kite", "teacup", "dance", "bird", "tuktuk", "big_tuktuk", "laser", "curtain", "mirrorball", "powerlight"]
var s := Shapes.new()

func _process(dt: float) -> void:
	t += dt
	var now := hash([kind, label, level, colour, grey, int(t * 24.0) if kind in ANIMATED else 0])
	if now != _sig:
		_sig = now
		queue_redraw()

func _k(c: Color) -> Color:
	if grey <= 0.0: return c
	var l := c.get_luminance()
	return c.lerp(Color(l, l, l, c.a), grey)

func V(x: float, y: float) -> Vector2: return Vector2(x, y)
func L(pts: Array, w: float, c: Color, o := true) -> void: s.line(pts, w, _k(c), o)
func C(x: float, y: float, r: float, c: Color, o := true) -> void: s.circle(V(x, y), r, _k(c), o)
func E(x: float, y: float, rx: float, ry: float, c: Color, o := true, tilt := 0.0) -> void: s.ellipse(V(x, y), V(rx, ry), _k(c), o, tilt)
func R(x: float, y: float, w: float, h: float, c: Color, o := true, corner := 0.0) -> void: s.rect(Rect2(x, y, w, h), _k(c), o, corner)
func P(pts: Array, c: Color, o := true) -> void: s.poly(pts, _k(c), o)
func A(x: float, y: float, r: float, f: float, g: float, w: float, c: Color, o := false) -> void: s.arc(V(x, y), r, f, g, w, _k(c), o)

func _write(text: String, at: Vector2, size: int, c := Pal.INK) -> void:
	var f := UiKit.bold()
	var lines := text.split("\n")
	for i in lines.size():
		var wd := f.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(f, at + V(-wd * 0.5, size * 0.36 + (i - (lines.size() - 1) * 0.5) * size * 1.1), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

func _draw() -> void:
	s.clear()
	var m := "_p_" + kind
	if has_method(m): call(m)
	else: C(0, 0, 40, Color.MAGENTA)
	s.paint(self, _k(outline), border)
	match kind:
		"big_sign": _write(label, V(0, -205), 38)
		"banner": _write(label, V(0, 0), 46, Pal.CREAM)
		"note": _write(label, V(0, 0), 30)
		"calendar": _write(label, V(0, 14), 38)
		"label": _write(label, V(0, 0), 32)
		"big_tunnel": _write("LOW\nCLEARANCE", V(-20, -555), 44)
		"big_chute": _write("POST", V(0, -278), 32)

# ---------- card icons ----------

func _p_umbrella() -> void:
	L([V(0, -30), V(0, 74), V(10, 86), V(24, 82), V(26, 68)], 10, Pal.WOOD)
	var pts: Array = []
	for i in 17: pts.append(V(0, 10) + V(-104, 0).rotated(PI * i / 16.0) * V(1, 0.92))
	for i in 5:
		for k in range(1, 6 if i < 4 else 5): pts.append(V(104 - (i + k / 5.0) * 41.6, 10 - sin(k / 5.0 * PI) * 15))
	P(pts, Pal.CHILLI)
	for i in [1, 3]:
		P([V(0, -86), V(104 - i * 41.6, 8), V(104 - i * 41.6 - 41.6, 8)], Pal.CREAM, false)
	C(0, -88, 8, Pal.BRASS)

func _p_rocket() -> void:
	if level > 0.0:
		var f := 40.0 + sin(t * 50) * 14
		P([V(-54, 10), V(-70 - f * 1.6, 22), V(-54, 36)], Pal.LANTERN)
		P([V(-54, 15), V(-66 - f * 0.8, 22), V(-54, 31)], Pal.GLOW, false)
	E(8, 22, 74, 24, Pal.CHILLI)
	E(48, 8, 34, 27, Pal.CHILLI)
	E(-14, 6, 40, 15, Pal.INK, false)
	C(66, -14, 15, Pal.CREAM)
	P([V(-40, 8), V(-74, -26), V(-66, 24)], Pal.TEAL)
	R(-66, 14, 22, 20, Pal.STEEL, true, 5)

func _p_megaphone() -> void:
	P([V(-46, -14), V(44, -58), V(44, 50), V(-46, 20)], Pal.CHILLI)
	E(44, -4, 17, 56, Pal.CREAM)
	R(-68, -16, 28, 38, Pal.STEEL, true, 8)
	L([V(-24, 24), V(-16, 62)], 16, Pal.INK)
	for i in 3: A(56, -4, 24.0 + i * 17, -0.6, 0.6, 7, Pal.GLOW)

func _p_music() -> void:
	L([V(-30, 40), V(-30, -48), V(46, -64), V(46, 24)], 12, Pal.TEAL)
	L([V(-30, -30), V(46, -46)], 12, Pal.TEAL)
	E(-46, 42, 24, 18, Pal.TEAL, true, -0.3)
	E(30, 26, 24, 18, Pal.TEAL, true, -0.3)

func _p_mask() -> void:
	L([V(-14, 74), V(-6, 20), V(-10, -20)], 38, Pal.WHITE)
	C(-4, -34, 38, Pal.WHITE)
	P([V(24, -48), V(92, -28), V(24, -14)], Pal.LANTERN)
	C(8, -42, 8, Pal.INK, false)
	A(-4, -34, 50, PI * 1.05, PI * 1.7, 7, Pal.BRASS, true)

func _p_bread() -> void:
	P([V(-54, 54), V(-58, -14), V(-78, -34), V(-56, -64), V(0, -72), V(56, -64), V(78, -34), V(58, -14), V(54, 54)], Pal.BRASS)
	P([V(-42, 42), V(-44, -18), V(-60, -36), V(-46, -52), V(0, -58), V(46, -52), V(60, -36), V(44, -18), V(42, 42)], Pal.CREAM, false)

func _p_clock() -> void:
	C(0, 0, 68, Pal.BRASS)
	C(0, 0, 54, Pal.WHITE, false)
	L([V(0, 0), V(0, -38).rotated(t * 0.8)], 8, Pal.INK, false)
	L([V(0, 0), V(26, 0).rotated(t * 0.1)], 8, Pal.INK, false)
	C(-46, -64, 17, Pal.CHILLI)
	C(46, -64, 17, Pal.CHILLI)

func _p_fish() -> void:
	P([V(-44, 0), V(-92, -38), V(-80, 0), V(-92, 38)], Pal.TEAL_DARK)
	E(8, 0, 66, 36, Pal.TEAL)
	E(10, 14, 52, 16, Pal.CREAM, false)
	C(48, -8, 9, Pal.WHITE, false)
	C(50, -8, 5, Pal.INK, false)
	A(22, 0, 24, -1.0, 1.0, 5, Pal.TEAL_DARK)

func _p_laser() -> void:
	s.xf = Transform2D(-0.45, Vector2.ZERO)
	R(-70, -15, 96, 30, Pal.STEEL, true, 10)
	R(20, -11, 22, 22, Pal.INK, true, 4)
	C(-20, 0, 8, Pal.CHILLI, false)
	L([V(44, 0), V(100, 0)], 6, Pal.CHILLI, false)
	C(104, 0, 12, Pal.CHILLI)
	s.xf = Transform2D.IDENTITY

func _p_dog() -> void:
	C(0, 0, 50, Pal.WOOD)
	P([V(-34, -40), V(-76, -14), V(-66, 34), V(-40, 6)], Pal.WOOD_DARK)
	P([V(34, -40), V(76, -14), V(66, 34), V(40, 6)], Pal.WOOD_DARK)
	E(0, 22, 32, 24, Pal.CREAM, false)
	E(0, 10, 13, 9, Pal.INK, false)
	C(-18, -12, 7, Pal.INK, false)
	C(18, -12, 7, Pal.INK, false)
	E(0, 42, 11, 15, Pal.CHILLI, false)

func _p_hand() -> void:
	R(-34, -16, 68, 68, Pal.CREAM, true, 20)
	for i in 4: L([V(-26 + i * 17, 0), V(-26 + i * 17, -44 + absf(i - 1.5) * 7)], 16, Pal.CREAM)
	L([V(-30, 28), V(-56, 2)], 17, Pal.CREAM)
	R(-32, 52, 64, 25, Pal.TEAL, true, 5)
	for i in 3: L([V(-9 + i * 17, -10), V(-9 + i * 17, -34)], 3, Pal.CREAM_DARK, false)

func _p_key() -> void:
	A(-44, 0, 32, 0, TAU, 17, Pal.BRASS, true)
	L([V(-14, 0), V(88, 0)], 17, Pal.BRASS)
	L([V(62, 0), V(62, 32)], 15, Pal.BRASS)
	L([V(84, 0), V(84, 26)], 15, Pal.BRASS)

func _p_cannon() -> void:
	s.xf = Transform2D(-0.4, Vector2.ZERO)
	R(-52, -30, 132, 56, Pal.STEEL_DARK, true, 20)
	R(68, -36, 21, 68, Pal.STEEL, true, 5)
	s.xf = Transform2D.IDENTITY
	C(-26, 40, 35, Pal.WOOD)
	C(-26, 40, 12, Pal.BRASS, false)
	L([V(-54, 0), V(-76, -26)], 6, Pal.CREAM_DARK)

func _p_blades() -> void:
	for k: float in [-1.0, 1.0]:
		s.xf = Transform2D(0.5 * k + sin(t * 9) * 0.12 * k, Vector2.ZERO)
		R(-24, -78, 48, 92, Pal.STEEL, true, 5)
		R(8, -78, 16, 92, Pal.STEEL_DARK, false, 5)
		L([V(0, 24), V(0, 70)], 17, Pal.WOOD)
	s.xf = Transform2D.IDENTITY

func _p_chilli() -> void:
	P([V(-54, -34), V(-22, -46), V(10, -30), V(36, 6), V(78, 40), V(26, 38), V(-18, 22), V(-48, -2)], Pal.CHILLI)
	P([V(-20, 8), V(26, 26), V(62, 36), V(26, 38), V(-18, 22)], Pal.CHILLI_DARK, false)
	L([V(-46, -32), V(-66, -62)], 11, Color("5f9a3f"))
	C(-42, -28, 15, Color("5f9a3f"))

func _p_dough() -> void:
	E(0, 34, 78, 26, Pal.WOOD)
	E(0, 12, 62, 40, Pal.CREAM)
	E(22, 22, 32, 20, Pal.CREAM_DARK, false)
	E(-12, -12, 20, 9, Pal.WHITE, false)

func _p_plate() -> void:
	E(0, 24, 86, 24, Pal.TEAL)
	E(0, 18, 66, 14, Pal.TEAL_DARK, false)
	P([V(-58, 16), V(-34, -20), V(0, -40), V(32, -22), V(58, 16)], Pal.LANTERN)
	var c := [Pal.GLOW, Pal.CHILLI, Color("8fb84a"), Pal.CREAM]
	for i in 15: R(-46 + (i * 37) % 86, -14 + (i * 23) % 26 + absf((i * 37) % 86 - 43) * 0.1, 15, 7, c[i % 4], false)
	for i in 3: A(-26 + i * 26, -62 + sin(t * 3 + i) * 5, 13, PI * 0.5, PI * 1.5, 5, Color(Pal.CREAM, 0.6))

func _p_stop() -> void:
	var pts: Array = []
	for i in 8: pts.append(V(70, 0).rotated(TAU * (i + 0.5) / 8.0))
	P(pts, Pal.CHILLI)
	L([V(-28, -28), V(28, 28)], 15, Pal.CREAM, false)
	L([V(28, -28), V(-28, 28)], 15, Pal.CREAM, false)

func _p_phone() -> void:
	s.xf = Transform2D(-0.3, Vector2.ZERO)
	R(-36, -66, 72, 132, Pal.INK, true, 13)
	R(-27, -52, 54, 98, Pal.TEAL, false, 4)
	A(0, -6, 15, 0.7, 2.6, 8, Pal.CREAM)
	s.xf = Transform2D.IDENTITY

func _p_banana() -> void:
	A(0, -34, 52, PI * 0.12, PI * 0.88, 26, Pal.GLOW, true)
	C(-49, -14, 9, Pal.WOOD, false)
	C(49, -14, 9, Pal.WOOD, false)

func _p_feet() -> void:
	for k: Array in [[-32.0, 22.0, -0.2], [32.0, -22.0, 0.2]]:
		s.xf = Transform2D(k[2], V(k[0], k[1]))
		E(0, 16, 21, 36, Pal.TEAL)
		for i in 4: C(-18 + i * 12, -34 + absf(i - 1) * 4, 8.5 - i, Pal.TEAL)
	s.xf = Transform2D.IDENTITY

func _p_tuktuk() -> void:
	s.xf = Transform2D(0, V(0.56, 0.56), 0, V(0, 72))
	_tuk(Pal.CHILLI)
	s.xf = Transform2D.IDENTITY

func _p_heart() -> void:
	C(-29, -14, 36, Pal.CHILLI)
	C(29, -14, 36, Pal.CHILLI)
	P([V(-61, 2), V(61, 2), V(0, 72)], Pal.CHILLI)
	E(-36, -26, 12, 9, Color("ff8d85"), false, -0.5)

func _p_rod() -> void:
	L([V(-70, 66), V(58, -66)], 9, Pal.WOOD)
	L([V(58, -66), V(66, 20)], 3, Pal.CREAM, false)
	A(56, 24, 11, 0, PI, 6, Pal.STEEL, true)
	C(-34, 40, 15, Pal.TEAL)

func _p_fan() -> void:
	L([V(0, 0), V(0, 74)], 15, Pal.STEEL_DARK)
	L([V(-40, 78), V(40, 78)], 15, Pal.STEEL_DARK)
	A(0, -10, 65, 0, TAU, 8, Pal.STEEL, true)
	for i in 4:
		s.xf = Transform2D(t * (2 + level * 26) + i * PI * 0.5, V(0, -10))
		E(27, 0, 27, 13, Pal.TEAL, false)
	s.xf = Transform2D.IDENTITY
	C(0, -10, 12, Pal.CHILLI, false)

func _p_pogo() -> void:
	L([V(0, 46), V(0, 84)], 9, Pal.STEEL)
	for i in 4: L([V(-13, 44 + i * 9), V(13, 48 + i * 9)], 5, Pal.STEEL_DARK, false)
	L([V(0, -70), V(0, 46)], 15, Pal.TEAL)
	L([V(-36, -70), V(36, -70)], 13, Pal.CHILLI)
	L([V(-30, 38), V(30, 38)], 13, Pal.CHILLI)

func _p_hook() -> void:
	L([V(0, 70), V(0, -10)], 13, Pal.STEEL)
	for k: float in [-1.0, 0.0, 1.0]: L([V(0, -4), V(48 * k, -28), V(44 * k, -66)], 12, Pal.STEEL)
	A(0, 76, 13, 0, TAU, 7, Pal.BRASS, true)

func _p_card() -> void:
	s.xf = Transform2D(-0.12, Vector2.ZERO)
	R(-78, -50, 156, 100, Pal.CREAM, true, 12)
	R(-78, -50, 156, 24, Pal.TEAL, false, 10)
	R(-62, -12, 44, 48, Pal.INK, false, 5)
	for i in 3: R(-4, -10 + i * 17, 64 - i * 13, 7, Pal.CREAM_DARK, false)
	s.xf = Transform2D.IDENTITY

func _p_suitcase() -> void:
	A(0, -44, 22, PI, TAU, 10, Pal.WOOD_DARK, true)
	R(-74, -42, 148, 98, colour if colour != Pal.CHILLI else Pal.WOOD, true, 12)
	R(-50, -42, 13, 98, Pal.BRASS, false)
	R(37, -42, 13, 98, Pal.BRASS, false)
	R(-14, -6, 28, 16, Pal.CREAM, false, 3)

func _p_seat() -> void:
	R(-48, -76, 30, 110, Pal.CHILLI, true, 12)
	R(-48, 10, 104, 34, Pal.CHILLI, true, 12)
	R(-40, 44, 11, 34, Pal.WOOD_DARK)
	R(38, 44, 11, 34, Pal.WOOD_DARK)

func _p_peg() -> void:
	s.xf = Transform2D(0.4, Vector2.ZERO)
	P([V(-22, -72), V(-2, -66), V(-3, 66), V(-15, 72)], Pal.BRASS)
	P([V(22, -72), V(2, -66), V(3, 66), V(15, 72)], Pal.BRASS)
	A(0, -8, 14, 0, TAU, 7, Pal.STEEL, true)
	s.xf = Transform2D.IDENTITY

func _p_bubbles() -> void:
	R(-74, -54, 148, 108, Color("8fd3e8"), true, 8)
	for i in 12: C(-54 + (i % 4) * 36, -32 + (i / 4) * 32, 13, Color("c8eef7"), false)
	for i in 12: C(-58 + (i % 4) * 36, -36 + (i / 4) * 32, 4, Pal.WHITE, false)

func _p_pie() -> void:
	P([V(-72, 4), V(72, 4), V(52, 46), V(-52, 46)], Pal.STEEL)
	E(0, 2, 76, 22, Pal.BRASS)
	for i in 5: C(-40 + i * 20, -14 - (12 if i == 2 else (6 if i % 2 else 0)), 21, Pal.WHITE)
	C(0, -48, 13, Pal.CHILLI)

func _p_soup() -> void:
	P([V(-80, -8), V(80, -8), V(52, 48), V(-52, 48)], Pal.TEAL)
	E(0, -8, 82, 21, Pal.CREAM)
	E(0, -8, 70, 15, Pal.LANTERN, false)
	for i in 3: A(-26 + i * 26, -48 + sin(t * 3 + i) * 5, 13, PI * 0.5, PI * 1.5, 5, Color(Pal.CREAM, 0.7), true)

func _p_skates() -> void:
	P([V(-46, -60), V(4, -60), V(12, -12), V(62, 6), V(66, 30), V(-46, 30)], Pal.TEAL)
	L([V(-46, 34), V(64, 34)], 9, Pal.STEEL)
	for x: float in [-32.0, 48.0]:
		C(x, 52, 17, Pal.CHILLI)
		C(x, 52, 6, Pal.CREAM, false)
	for i in 3: L([V(-8, -46 + i * 15), V(14, -42 + i * 15)], 5, Pal.CREAM, false)

func _p_stamp() -> void:
	R(-52, -62, 104, 124, Pal.CREAM, true, 2)
	for i in 6:
		C(-52, -52 + i * 21, 6, Pal.CREAM_DARK, false)
		C(52, -52 + i * 21, 6, Pal.CREAM_DARK, false)
	R(-38, -48, 76, 96, Pal.CHILLI, false)
	C(0, -6, 23, Pal.GLOW, false)
	P([V(-38, 48), V(-10, 8), V(10, 30), V(38, 6), V(38, 48)], Pal.TEAL_DARK, false)

func _p_parrot() -> void:
	P([V(-26, 34), V(-54, 88), V(-10, 58)], Pal.TEAL)
	E(0, 8, 38, 52, Pal.CHILLI)
	E(-20, 16, 19, 38, Pal.TEAL, false, 0.2)
	C(10, -42, 32, Pal.CHILLI)
	E(18, -42, 15, 17, Pal.WHITE, false)
	C(22, -44, 6, Pal.INK, false)
	P([V(36, -56), V(66, -36), V(44, -22), V(34, -28)], Pal.BRASS)
	L([V(-14, -52), V(26, -58)], 6, Pal.INK, false)

func _p_boat() -> void:
	P([V(-92, -12), V(92, -12), V(66, 42), V(-66, 42)], Pal.LANTERN)
	L([V(-90, -10), V(90, -10)], 27, Pal.CHILLI)
	L([V(-54, -10), V(-30, -10)], 27, Pal.CREAM, false)
	L([V(30, -10), V(54, -10)], 27, Pal.CREAM, false)

func _p_trolley() -> void:
	R(-66, -14, 132, 12, Pal.BRASS)
	R(-66, 34, 132, 12, Pal.BRASS)
	L([V(-62, -10), V(-62, 54)], 8, Pal.BRASS)
	L([V(62, -34), V(62, 54)], 8, Pal.BRASS)
	for x: float in [-54.0, 54.0]: C(x, 62, 13, Pal.INK)
	E(-10, -36, 27, 21, Pal.TEAL)
	L([V(14, -38), V(36, -54)], 9, Pal.TEAL)
	C(-10, -60, 6, Pal.BRASS)

func _p_kite() -> void:
	P([V(0, -82), V(54, -18), V(0, 58), V(-54, -18)], Pal.TEAL)
	P([V(0, -82), V(54, -18), V(0, -18)], Pal.CHILLI, false)
	P([V(-54, -18), V(0, -18), V(0, 58)], Pal.LANTERN, false)
	L([V(0, 58), V(14, 74 + sin(t * 6) * 4), V(-4, 90), V(10, 108)], 5, Pal.CREAM, false)

func _p_glue() -> void:
	P([V(-32, -20), V(32, -20), V(40, 74), V(-40, 74)], Pal.LANTERN)
	P([V(-13, -22), V(13, -22), V(6, -76), V(-6, -76)], Pal.CHILLI)
	R(-31, 8, 62, 38, Pal.CREAM, false)
	E(0, -86, 8, 11, Pal.WHITE)

func _p_teacup() -> void:
	A(48, 4, 21, -PI * 0.5, PI * 0.5, 11, Pal.CREAM, true)
	P([V(-52, -26), V(52, -26), V(34, 38), V(-34, 38)], Pal.CREAM)
	E(0, -26, 52, 12, Pal.WOOD, false)
	L([V(-62, 48), V(62, 48)], 13, Pal.TEAL)
	A(0, -56 + sin(t * 3) * 5, 13, PI * 0.5, PI * 1.5, 5, Color(Pal.CREAM, 0.7), true)

func _p_magnet() -> void:
	A(0, 10, 44, PI, TAU, 32, Pal.CHILLI, true)
	L([V(-44, 10), V(-44, 36)], 32, Pal.CHILLI)
	L([V(44, 10), V(44, 36)], 32, Pal.CHILLI)
	R(-60, 36, 32, 25, Pal.STEEL)
	R(28, 36, 32, 25, Pal.STEEL)
	for k: float in [-1.0, 1.0]: L([V(68 * k, 74), V(56 * k, 84), V(72 * k, 94)], 5, Pal.GLOW, false)

func _p_robot() -> void:
	L([V(0, -52), V(0, -80)], 6, Pal.STEEL)
	C(0, -84, 9, Pal.CHILLI)
	R(-54, -52, 108, 86, Pal.STEEL, true, 10)
	C(-24, -16, 15, Pal.TEAL, false)
	C(24, -16, 15, Pal.TEAL, false)
	for i in 4: R(-31 + i * 16, 10, 11, 13, Pal.INK, false)
	R(-32, 40, 64, 27, Pal.STEEL_DARK, true, 4)

func _p_paper() -> void:
	s.xf = Transform2D(0.1, Vector2.ZERO)
	R(-52, -68, 104, 136, Pal.CREAM, true, 3)
	for i in 5: R(-36, -44 + i * 18, 72 - (i * 17) % 32, 7, Pal.CREAM_DARK, false)
	E(6, 48, 20, 9, Pal.LANTERN, false)
	s.xf = Transform2D.IDENTITY

func _p_lever() -> void:
	R(-54, 40, 108, 30, Pal.STEEL_DARK, true, 6)
	var d := V(0, -96).rotated(lerpf(-0.55, 0.55, level))
	L([V(0, 40), V(0, 40) + d], 13, Pal.STEEL)
	s.circle(V(0, 40) + d, 19, _k(Pal.CHILLI))

func _p_dance() -> void:
	C(0, 0, 58, Pal.STEEL)
	for y in range(-2, 3):
		for x in range(-2, 3):
			if V(x, y).length() < 2.6: R(x * 21 - 9, y * 21 - 9, 18, 18, [Pal.TEAL, Pal.CHILLI, Pal.CREAM, Pal.LANTERN][absi(x * 3 + y * 5 + int(t * 4)) % 4], false, 2)
	L([V(0, -58), V(0, -96)], 5, Pal.STEEL)

func _p_button() -> void:
	R(-74, 18, 148, 44, Pal.STEEL_DARK, true, 9)
	E(0, 16 , 58, 16, Pal.CHILLI_DARK)
	E(0, lerpf(-12, 8, level), 56, 31, Pal.CHILLI)
	E(-16, lerpf(-24, -4, level), 20, 8, Color("ff8d85"), false)

# ---------- stage objects ----------

func _tuk(c: Color) -> void:
	# Open sides: the driver stands behind this drawing and shows through the gap.
	for x: float in [-108.0, -34.0, 62.0]: L([V(x, -100), V(x + (6 if x < 0 else -12), -226)], 13, c.darkened(0.2))
	P([V(-122, -112), V(-46, -112), V(-34, -84), V(58, -84), V(74, -116), V(98, -108), V(130, -78), V(130, -36), V(-120, -36)], c)
	P([V(-132, -218), V(-112, -248), V(66, -254), V(90, -222)], Pal.CREAM)
	R(-120, -64, 250, 11, Pal.GLOW, false)
	P([V(74, -116), V(98, -108), V(130, -78), V(130, -64), V(74, -64)], c.lightened(0.12), false)
	C(122, -72, 11, Pal.GLOW)
	for x: float in [-72.0, 92.0]:
		C(x, -26, 27, Pal.INK)
		s.line([V(x, -26) - V(17, 0).rotated(t * 14 * level), V(x, -26) + V(17, 0).rotated(t * 14 * level)], 6, Pal.STEEL, false)

func _p_big_tuktuk() -> void: _tuk(colour)

func _p_plane() -> void:
	P([V(-330, -36), V(-420, -160), V(-350, -160), V(-262, -50)], Pal.TEAL)
	E(0, 0, 380, 66, Pal.WHITE)
	E(10, 30, 330, 28, Pal.STEEL, false)
	for i in 9:
		var closed := i == 5 and level > 0.0
		R(-210 + i * 52, -32, 27, 34, Color("5bb7cf"), false, 9)
		if closed: R(-210 + i * 52, -32, 27, 34 * level, Pal.CREAM_DARK, false, 5)
	E(326, -16, 23, 14, Color("5bb7cf"), false)
	P([V(-60, 26), V(90, 26), V(-60, 128), V(-140, 128)], Pal.TEAL)

func _p_cloud() -> void:
	outline = Color.TRANSPARENT
	for q: Array in [[-90, 10, 50], [-30, -18, 68], [50, -8, 60], [104, 16, 42]]: C(q[0], q[1], q[2], Color(Pal.CREAM, 0.9), false)
	R(-104, 14, 214, 46, Color(Pal.CREAM, 0.9), false, 22)

func _p_rope() -> void:
	for x: float in [-90.0, 90.0]:
		L([V(x, 0), V(x, -112)], 13, Pal.BRASS)
		C(x, -120, 13, Pal.BRASS)
	A(0, -142, 98, 0.42, PI - 0.42, 13, Pal.CHILLI, true)

func _p_big_gate() -> void:
	for i in 9: L([V(-120 + i * 30, 0), V(-120 + i * 30, -300)], 11, Pal.STEEL_DARK)
	L([V(-132, -40), V(132, -40)], 15, Pal.STEEL)
	L([V(-132, -250), V(132, -250)], 15, Pal.STEEL)

func _p_big_sign() -> void:
	L([V(0, 0), V(0, -150)], 19, Pal.WOOD_DARK)
	R(-160, -260, 320, 112, Pal.GLOW, true, 9)

func _p_banner() -> void:
	R(-430, -44, 860, 88, Pal.CHILLI, true, 14)

func _p_note() -> void:
	R(-120, -50, 240, 100, Pal.CREAM, true, 6)

func _p_calendar() -> void:
	R(-120, -90, 240, 180, Pal.CREAM, true, 9)
	R(-120, -90, 240, 52, Pal.CHILLI, false, 9)
	for x: float in [-60.0, 60.0]: L([V(x, -104), V(x, -76)], 9, Pal.STEEL, false)

func _p_dot() -> void:
	outline = Color.TRANSPARENT
	C(0, 0, 19, Color(Pal.CHILLI, 0.35), false)
	C(0, 0, 10, Color("ff5a4a"), false)

func _p_big_cake() -> void:
	R(-90, -76, 180, 76, Pal.CREAM, true, 9)
	R(-64, -138, 128, 64, Color("f7b7a8"), true, 9)
	R(-38, -190, 76, 54, Pal.CREAM, true, 9)
	for i in 6: C(-75 + i * 30, -76, 15, Color("f7b7a8"), false)
	for k: float in [-1.0, 1.0]:
		E(19 * k, -204, 17, 12, Pal.WHITE)
		L([V(26 * k * -0.2 + 12 * k, -208), V(9 * k, -230)], 7, Pal.WHITE)
		C(9 * k, -232, 7, Pal.WHITE)

func _p_big_arch() -> void:
	A(0, -190, 170, PI, TAU, 27, Pal.CREAM, true)
	L([V(-170, 0), V(-170, -190)], 27, Pal.CREAM)
	L([V(170, 0), V(170, -190)], 27, Pal.CREAM)
	for i in 13:
		var a := PI + PI * i / 12.0
		s.circle(V(0, -190) + V(170, 0).rotated(a), 21, [Pal.CHILLI, Pal.LANTERN, Color("f7b7a8")][i % 3])

func _p_magnifier() -> void:
	L([V(18, 18), V(56, 56)], 15, Pal.WOOD)
	A(0, 0, 28, 0, TAU, 9, Pal.BRASS, true)
	C(0, 0, 23, Color(0.8, 0.95, 1, 0.4), false)

func _p_big_desk() -> void:
	R(-130, -112, 260, 20, Pal.WOOD.lightened(0.15))
	R(-118, -92, 236, 92, Pal.WOOD)
	R(-90, -74, 76, 28, Pal.WOOD_DARK, false, 4)
	R(14, -74, 76, 28, Pal.WOOD_DARK, false, 4)

func _p_big_board() -> void:
	L([V(-70, 0), V(-40, -90)], 11, Pal.WOOD)
	L([V(70, 0), V(40, -90)], 11, Pal.WOOD)
	R(-130, -250, 260, 170, Pal.GREEN_MID, true, 7)
	A(-50, -165, 24, 0, TAU, 6, Pal.CREAM)
	L([V(-8, -165), V(46, -165), V(28, -182)], 6, Pal.CREAM, false)
	A(78, -165, 13, 0, TAU, 6, Pal.CREAM)

func _p_pot() -> void:
	L([V(-72, -18), V(72, -18)], 13, Pal.STEEL_DARK)
	P([V(-56, -34), V(56, -34), V(46, 40), V(-46, 40)], colour)
	E(0, -34, 58, 12, colour.lightened(0.2))
	C(0, -52, 9, Pal.BRASS)

func _p_big_table() -> void:
	R(-300, -112, 600, 23, colour)
	for x: float in [-260.0, 250.0]: L([V(x, 0), V(x, -92)], 17, Pal.WOOD_DARK)
	for i in 12: C(-275 + i * 50, -89, 25, colour, false)

func _p_dish() -> void:
	E(0, 10, 48, 13, Pal.CREAM)
	var c: Color = [Pal.CHILLI, Pal.LANTERN, Color("8fb84a"), Pal.BRASS][int(absf(position.x) / 13.0 + absf(position.y) / 31.0) % 4]
	E(0, -4, 34, 19, c)

func _p_big_spoon() -> void:
	L([V(0, 0), V(0, -170)], 13, Pal.WOOD)
	E(0, -196, 29, 40, Pal.WOOD)
	E(0, -198, 18, 27, Pal.WOOD_DARK, false)

func _p_spoon() -> void:
	L([V(-52, 0), V(20, 0)], 9, Pal.STEEL)
	E(36, 0, 25, 15, Pal.STEEL)

func _p_big_roof() -> void:
	P([V(-620, 0), V(-430, -170), V(430, -170), V(620, 0)], Pal.CHILLI_DARK)
	for i in 9: L([V(-520 + i * 130, -8), V(-370 + i * 92, -164)], 7, Pal.CHILLI, false)
	R(180, -260, 62, 100, Pal.WOOD)

func _p_big_bubble() -> void:
	C(0, 0, 60, Color(0.7, 0.95, 1, 0.35))

func _p_line() -> void:
	outline = Color.TRANSPARENT
	L([V(0, 0), V(level, colour.a)], 4, Pal.CREAM, false)

func _p_hat() -> void:
	P([V(-36, 0), V(-44, -60), V(-20, -100), V(8, -120), V(52, -128), V(66, -106), V(40, -72), V(38, 0)], Pal.WHITE)
	L([V(-38, -2), V(38, -2)], 17, Pal.CHILLI)

func _p_ticket() -> void:
	outline = Pal.INK
	R(-26, 0, 52, 40 + level * 420, Pal.CREAM, true, 2)
	for i in int(1 + level * 18): R(-17, 12 + i * 23, 34 - (i * 7) % 15, 6, Pal.CREAM_DARK, false)

func _p_wraps() -> void:
	outline = Pal.INK
	border = 3
	for i in int(level * 13): L([V(-40 + (i * 13) % 8, -20 - i * 17), V(40 - (i * 7) % 8, -29 - i * 17)], 19, Pal.CREAM)

func _p_moon() -> void:
	outline = Color.TRANSPARENT
	C(0, 0, 130, Color(Pal.GLOW, 0.15), false)
	C(0, 0, 92, Pal.CREAM, false)
	C(-30, -22, 17, Pal.CREAM_DARK, false)
	C(28, 26, 24, Pal.CREAM_DARK, false)

func _p_spot() -> void:
	outline = Color.TRANSPARENT
	P([V(-34, -900), V(34, -900), V(210, 10), V(-210, 10)], Color(Pal.GLOW, 0.2), false)
	E(0, 8, 210, 34, Color(Pal.GLOW, 0.26), false)

func _p_box() -> void:
	outline = Color.TRANSPARENT
	R(-95, -300, 190, 300, Color(0.75, 0.93, 1, 0.3), false, 13)
	L([V(-95, -300), V(95, -300)], 23, Pal.TEAL, false)
	A(-60, -230, 26, PI, PI * 1.5, 7, Color(1, 1, 1, 0.7))

func _p_sandwich() -> void:
	P([V(-60, 30), V(60, 30), V(0, -50)], Pal.CREAM)
	L([V(-50, 18), V(50, 18)], 9, Color("8fb84a"), false)
	L([V(-42, 4), V(42, 4)], 9, Pal.CHILLI, false)

func _p_chair() -> void:
	R(-44, -168, 88, 88, Pal.WOOD, true, 7)
	R(-54, -84, 108, 18, Pal.WOOD, true, 4)
	for i in 5: L([V(-44 + i * 22, -66), V(-52 + i * 26 + (14 if i == 3 else 0), 0)], 9, Pal.WOOD_DARK)

func _p_nest() -> void:
	E(0, 0, 50, 19, Pal.WOOD)
	for i in 7: L([V(-44 + i * 13, 6), V(-32 + i * 13, -9)], 5, Pal.WOOD_DARK, false)
	for i in 3: E(-20 + i * 20, -17, 11, 14, Color("8fd3e8"))

func _p_bird() -> void:
	var f := sin(t * 14) * 15
	E(0, 0, 21, 15, Color("8fd3e8"))
	P([V(-4, -6), V(-24, -22 - f), V(-20, 4)], Pal.TEAL)
	P([V(18, -5), V(34, 0), V(18, 5)], Pal.LANTERN)
	C(9, -4, 3.5, Pal.INK, false)

func _p_bubblewrap() -> void:
	var n := 30
	R(-450, -6, 900, 13, Color("8fd3e8"))
	for i in n:
		if i >= int(level * n): C(-435 + i * 30, -9, 13, Color("c8eef7"))

func _p_pea() -> void: C(0, 0, 9, Color("8fb84a"))

func _p_tray() -> void:
	E(0, 0, 96, 62, Pal.STEEL)
	E(-8, -6, 78, 47, Pal.WHITE.darkened(0.08), false)

func _p_mic() -> void:
	L([V(0, 40), V(0, -12)], 15, Pal.INK)
	C(0, -24, 21, Pal.STEEL)

func _p_big_trophy() -> void: _p_plate()

func _p_paddle() -> void:
	L([V(0, 0), V(0, 70)], 11, Pal.WOOD)
	C(0, -30, 44, Pal.CREAM)

func _p_glow() -> void:
	outline = Color.TRANSPARENT
	for i in 5: C(0, 0, 230 - i * 38, Color(colour, 0.09), false)

func _p_shockwave() -> void:
	outline = Color.TRANSPARENT
	for i in 3: A(0, 0, 60 + level * 900 + i * 50, 0, TAU, 17, Color(Pal.GLOW, clampf(1.0 - level, 0, 1) * 0.8))

func _p_big_storedoor() -> void:
	R(-215, -560, 430, 566, Pal.WOOD_DARK, true, 12)
	if level >= 1.0:
		R(-180, -525, 360, 531, Pal.INK, false)
		P([V(-180, -525), V(-290, -470), V(-290, 50), V(-180, 6)], Pal.WOOD)
		return
	R(-180, -525, 360, 531, Pal.WOOD, false)
	for i in 4: R(-180 + i * 92, -525, 6, 531, Pal.WOOD_DARK, false)
	for k: float in [-70.0, 70.0]:
		C(k, -330, 30, Pal.CREAM, false)
		C(k + 6, -326, 14, Pal.INK, false)
		if colour == Pal.CREAM: R(k - 36, -366, 72, 32, Pal.WOOD, false)
	R(-52, -250, 104, 11 + 26 * absf(sin(t * 11)) * float(label == "talk"), Pal.INK, false, 5)
	for i in int((1.0 - level) * 40.0):
		var at := V(-150 + (i % 5) * 75, -495 + (i / 5) * 64)
		if at.y > -390 and at.y < -230 and absf(at.x) < 120: at.x = 158 * signf(at.x + 0.1)
		A(at.x, at.y - 9, 9, PI, TAU, 5, Pal.STEEL)
		R(at.x - 13, at.y - 8, 26, 21, Pal.BRASS, false, 3)

func _p_big_hole() -> void:
	R(-215, -560, 430, 566, Pal.WOOD_DARK, true, 12)
	R(-180, -525, 360, 531, colour, false)
	C(0, -235, 58, Pal.INK, false)
	P([V(-46, -270), V(-34, -330), V(34, -330), V(46, -270)], Pal.INK, false)
	C(0, -340, 19, Pal.INK, false)
	L([V(0, -200), V(0, -110)], 46, Pal.INK, false)
	L([V(-104, -210), V(104, -210)], 26, Pal.INK, false)
	L([V(-38, -24), V(0, -115), V(38, -24)], 28, Pal.INK, false)

func _p_building() -> void:
	R(-330, -300, 660, 600, Color("6d3580"), true, 8)
	P([V(-370, -300), V(370, -300), V(250, -420), V(-250, -420)], Pal.CHILLI)
	for i in 6: R(-270 + (i % 3) * 205, -230 + (i / 3) * 170, 100, 112, Pal.GLOW if i != 4 else Color("301a44"), false, 4)
	R(-60, 120, 120, 180, Pal.WOOD, false, 5)
	C(36, 215, 9, Pal.BRASS, false)

func _p_big_tub() -> void:
	P([V(-210, -130), V(210, -130), V(160, 0), V(-160, 0)], Pal.WHITE)
	L([V(-222, -132), V(222, -132)], 23, Pal.CREAM_DARK)
	for i in 9: C(-170 + i * 42, -156 - (i * 17) % 22, 27, Color("dff3f7"))

func _p_roti() -> void:
	E(0, 0, 130, 40, Pal.CREAM)
	E(16, 6, 96, 25, Pal.CREAM_DARK, false)
	P([V(-46, -6), V(-34, -25), V(34, -25), V(46, -6)], Pal.TEAL, false)
	C(0, -30, 9, Pal.CREAM, false)
	for k: float in [-1.0, 1.0]:
		C(k * 19, 8, 8, Pal.WHITE, false)
		C(k * 19, 8, 4, Pal.INK, false)
	L([V(-11, 23), V(11, 23)], 4, Pal.INK, false)

func _p_goosecrowd() -> void:
	for i in 26:
		var x := -620.0 + i * 50
		var y := -absf(sin(i * 2.4)) * 34 - sin((i + 0.5) / 26.0 * PI) * 120
		E(x, y, 34, 26, Pal.WHITE)
		L([V(x + 14, y - 8), V(x + 19, y - 62)], 15, Pal.WHITE)
		C(x + 21, y - 68, 13, Pal.WHITE)
		P([V(x + 31, y - 74), V(x + 53, y - 66), V(x + 31, y - 61)], Pal.LANTERN, false)
		C(x + 24, y - 71, 3, Pal.INK, false)

func _p_door_small() -> void:
	R(-70, -210, 140, 212, Pal.WOOD, true, 6)
	C(44, -100, 8, Pal.BRASS, false)

func _p_big_throne() -> void:
	R(-120, -92, 240, 92, Color("8a72a0"), true, 6)
	R(-140, -112, 280, 27, Color("a58cba"), true, 6)

func _p_gramophone() -> void:
	R(-50, -44, 100, 44, Pal.WOOD)
	P([V(0, -44), V(16, -90), V(82, -150), V(110, -80), V(30, -72)], Pal.BRASS)

func _p_skyline_crunch() -> void:
	outline = Color.TRANSPARENT
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		L([V(0, 0) + V(80, 0).rotated(a), V(0, 0) + V(150 + 30 * (i % 2), 0).rotated(a)], 13, Pal.GLOW, false)

func _p_gravy() -> void:
	P([V(-46, -24), V(40, -24), V(66, -40), V(44, 22), V(-34, 22)], Pal.CREAM)
	E(0, -24, 42, 10, Pal.WOOD, false)
	A(-52, 0, 17, PI * 0.5, PI * 1.5, 8, Pal.CREAM, true)

# ==================== Mission 2 ====================

func _p_big_carriage() -> void:
	R(-430, -350, 860, 300, colour if colour != Pal.CHILLI else Pal.GREEN_MID, true, 16)
	P([V(-450, -340), V(-400, -396), V(400, -396), V(450, -340)], Color("cbb98f"))
	R(-430, -120, 860, 13, Pal.BRASS, false)
	for i in 6:
		if level > 0.0 and i == 5: R(-385 + i * 134, -300, 100, 250, Pal.INK, false, 6)
		else: R(-385 + i * 134, -300, 100, 130, Pal.GLOW, false, 9)
	R(-450, -62, 900, 27, Pal.INK)
	for i in 4:
		C(-330 + i * 220, -24, 38, Pal.INK)
		C(-330 + i * 220, -24, 15, Pal.BRASS, false)
	R(430, -70, 60, 19, Pal.STEEL_DARK)

func _p_big_engine() -> void:
	R(-260, -390, 190, 330, Pal.GREEN_MID, true, 12)
	R(-280, -416, 230, 34, Pal.CHILLI, true, 9)
	R(-226, -340, 110, 110, Pal.GLOW, false, 8)
	R(-80, -270, 330, 200, Pal.GREEN_MID, true, 55)
	R(150, -390, 58, 130, Pal.INK, true, 6)
	R(136, -412, 86, 29, Pal.BRASS, true, 6)
	for x: float in [-10.0, 80.0]: R(x, -270, 14, 200, Pal.BRASS, false)
	C(255, -170, 30, Pal.GLOW)
	P([V(230, -80), V(330, -14), V(220, -14)], Pal.CHILLI)
	for i in 3:
		C(-180 + i * 160, -36, 50, Pal.INK)
		C(-180 + i * 160, -36, 21, Pal.CHILLI, false)

func _p_big_ramp() -> void:
	P([V(-260, 0), V(170, -190), V(170, 0)], Pal.WOOD)
	L([V(-250, -8), V(170, -192)], 13, Pal.BRASS)
	L([V(60, -138), V(60, 0)], 9, Pal.WOOD_DARK, false)

func _p_big_tunnel() -> void:
	P([V(-60, 0), V(-60, -900), V(1500, -900), V(1500, 0)], Color("37505a"))
	P([V(60, 0), V(60, -340), V(120, -430), V(1500, -430), V(1500, 0)], Pal.INK, false)
	R(-190, -640, 340, 170, Pal.GLOW, true, 9)

func _p_big_station() -> void:
	R(-420, -330, 840, 330, Color("b9835a"), true, 6)
	P([V(-480, -330), V(480, -330), V(360, -460), V(-360, -460)], Pal.CHILLI_DARK)
	R(-70, -200, 140, 200, Pal.WOOD_DARK, false, 5)
	for x: float in [-340.0, -210.0, 120.0, 260.0]: R(x, -230, 90, 110, Pal.GLOW, false, 5)
	R(-60, -560, 120, 110, Pal.CREAM, true, 9)
	C(0, -505, 38, Pal.WHITE, false)
	L([V(0, -505), V(0, -530)], 6, Pal.INK, false)
	L([V(0, -505), V(19, -497)], 6, Pal.INK, false)

func _p_big_bridge() -> void:
	for i in 7: R(-196 + i * 62, -376, 14, 50, Pal.WOOD_DARK)
	R(-216, -386, 432, 16, Pal.WOOD, true, 6)
	R(-210, -330, 420, 80, Color("8a6a5a"), true, 6)
	for i in 6: R(-200 + i * 68, -322, 60, 28, Color("a07d6a"), false)
	if level > 0.0:
		C(-60, -286, 18, Pal.WHITE, false)
		C(0, -286, 18, Pal.WHITE, false)
		C(-66, -282, 8, Pal.INK, false)
		C(-6, -282, 8, Pal.INK, false)
		A(-30, -262, 11, 0.2, 2.9, 5, Pal.INK)

func _p_big_bed() -> void:
	R(-420, -96, 840, 40, Pal.WOOD, true, 6)
	R(-440, -190, 30, 190, Pal.WOOD_DARK, true, 5)
	R(410, -150, 30, 150, Pal.WOOD_DARK, true, 5)

func _p_curtain() -> void:
	outline = Color.TRANSPARENT
	var k := sin(t * 1.8) * 26 * level
	for i in 5: P([V(-60 + i * 24, -260), V(-36 + i * 24, -260), V(-36 + i * 24 + k, 0), V(-60 + i * 24 + k, 0)], Pal.CHILLI if i % 2 else Pal.CHILLI_DARK, false)

func _p_bags() -> void:
	var c := [Pal.WOOD, Pal.TEAL_DARK, Pal.CHILLI_DARK, Pal.BRASS, Color("5b86c4"), Color("6d3580")]
	for r in 7:
		for i in 4 - r % 2:
			var x := -230 + i * 116 + (58 if r % 2 else 0)
			var y := -72 - r * 71
			R(x, y, 108, 68, c[(i * 2 + r * 3) % 6], true, 9)
			A(x + 54, y, 13, PI, TAU, 7, Pal.INK, false)
			R(x + 40, y + 27, 28, 13, Pal.CREAM, false, 2)

func _p_big_chute() -> void:
	R(-80, -330, 160, 330, Pal.STEEL_DARK, true, 12)
	R(-56, -230, 112, 150, Pal.INK, false, 9)
	R(-66, -300, 132, 44, Pal.GLOW, false, 6)

func _p_newspaper() -> void:
	R(-74, -50, 148, 100, Pal.CREAM, true, 3)
	R(-60, -38, 120, 13, Pal.INK, false)
	for i in 8: R(-60 + (i % 2) * 64, -16 + (i / 2) * 15, 54, 6, Pal.CREAM_DARK, false)
	L([V(0, -46), V(0, 46)], 3, Pal.CREAM_DARK, false)

func _p_clipboard() -> void:
	R(-34, -46, 68, 92, Pal.WOOD, true, 5)
	R(-26, -34, 52, 74, Pal.WHITE, false)
	for i in 4: R(-19, -24 + i * 15, 38, 5, Pal.CREAM_DARK, false)
	R(-13, -52, 26, 13, Pal.STEEL, false, 3)

func _p_big_diner() -> void:
	R(-110, -112, 220, 17, Pal.WHITE)
	P([V(-116, -100), V(116, -100), V(96, -34), V(-96, -34)], Pal.WHITE)
	L([V(0, -40), V(0, 0)], 17, Pal.WOOD_DARK)
	C(-54, -126, 16, Pal.GLOW)
	L([V(-54, -112), V(-54, -108)], 9, Pal.BRASS)

func _p_big_bowl() -> void:
	P([V(-190, -130), V(190, -130), V(120, 0), V(-120, 0)], Pal.TEAL)
	L([V(-196, -132), V(196, -132)], 21, Pal.CREAM)
	E(0, -140, 170, 13, Pal.LANTERN, false)

func _p_leaf() -> void:
	P([V(-34, 0), V(0, -19), V(38, 0), V(0, 19)], Color("8fb84a"))
	L([V(-28, 0), V(28, 0)], 4, Color("5f9a3f"), false)

func _p_big_boat() -> void:
	P([V(-430, -190), V(430, -190), V(330, -20), V(-330, -20)], Pal.LANTERN)
	L([V(-420, -190), V(420, -190)], 74, Pal.CHILLI)
	for x: float in [-260.0, 0.0, 260.0]: L([V(x - 50, -190), V(x + 50, -190)], 74, Pal.CREAM, false)
	for i in 4:
		C(-270 + i * 180, -14, 38, Pal.INK)
		C(-270 + i * 180, -14, 15, Pal.BRASS, false)

func _p_label() -> void:
	R(-110, -34, 220, 68, Pal.GLOW, true, 6)

func _p_big_steel() -> void:
	R(-150, -480, 300, 484, Pal.STEEL_DARK, true, 9)
	R(-128, -458, 256, 462, Pal.STEEL, false, 4)
	for y: float in [-430.0, -40.0]:
		for x: float in [-105.0, 105.0]: C(x, y, 10, Pal.STEEL_DARK, false)
	C(0, -230, 38, Pal.STEEL_DARK, false)
	C(0, -230, 19, Pal.CHILLI if level < 0.5 else Pal.TEAL, false)

func _p_toolbox() -> void:
	R(-60, -46, 120, 50, Pal.CHILLI, true, 6)
	A(0, -46, 22, PI, TAU, 8, Pal.STEEL, true)

func _p_spanner() -> void:
	L([V(-36, 0), V(30, 0)], 13, Pal.STEEL)
	A(46, 0, 17, 0.6, TAU - 0.6, 11, Pal.STEEL, true)

func _p_wheels() -> void:
	L([V(-34, -10), V(34, -10)], 13, Pal.STEEL)
	for x: float in [-28.0, 28.0]:
		C(x, 0, 16, Pal.INK)
		C(x, 0, 6, Pal.CHILLI, false)

func _p_powerlight() -> void:
	outline = Color.TRANSPARENT
	C(0, 0, 21, Color(Pal.TEAL, 0.35), false)
	C(0, 0, 9, Pal.TEAL if int(t * 3) % 2 else Pal.GLOW, false)

func _p_recipe() -> void:
	R(-40, -52, 80, 104, Pal.CREAM, true, 4)
	E(0, -14, 27, 17, Pal.LANTERN, false)
	P([V(-13, -18), V(0, -34), V(13, -18)], Pal.CHILLI, false)
	for i in 3: R(-26, 13 + i * 12, 52 - i * 8, 5, Pal.TEAL, false)

func _p_manual() -> void:
	R(-40, -52, 80, 104, Pal.CREAM, true, 4)
	R(-16, -36, 32, 30, Pal.INK, false, 3)
	for k: float in [-13.0, 13.0]: L([V(k, -8), V(k, 12)], 5, Pal.INK, false)
	for i in 2: R(-26, 23 + i * 12, 52, 5, Pal.STEEL_DARK, false)

func _p_mirrorball() -> void:
	L([V(0, -600), V(0, -54)], 5, Pal.STEEL)
	_p_dance()

func _p_score() -> void:
	L([V(0, 34), V(0, 90)], 11, Pal.WOOD)
	C(0, 0, 44, Pal.CREAM)
	if level > 0.5:
		L([V(-15, -18), V(-15, 18)], 9, Pal.CHILLI, false)
		A(13, 0, 14, 0, TAU, 9, Pal.CHILLI)
	else: L([V(0, -18), V(0, 18)], 9, Pal.INK, false)

func _p_lunchboxes() -> void:
	for i in 9: R(-34 + (i % 2) * 5, -30 - i * 27, 68, 25, [Pal.TEAL, Pal.CHILLI, Pal.LANTERN][i % 3], true, 6)

func _p_bed_quilt() -> void:
	R(-210, -60, 420, 72, Pal.TEAL_DARK, true, 19)

func _p_big_smoke() -> void:
	outline = Color.TRANSPARENT
	for i in 5: C(-70 + i * 36, -30 - (i * 31) % 50, 38, Color(Pal.GREY, 0.5), false)
