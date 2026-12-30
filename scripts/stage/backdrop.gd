class_name Backdrop
extends Node2D
## Builds the layered backgrounds. The floor is y = 0; the camera rests at y = -330.

const W := 3400.0
var layers: Array[Layer] = []

static func make(kind: String) -> Backdrop:
	var b := Backdrop.new()
	b.name = "Backdrop"
	b.call("_" + kind)
	return b

func follow(cam: Vector2) -> void:
	for l in layers: l.follow(cam)

func _add(depth: float, painter: Callable, z := -10) -> void:
	var l := Layer.new().setup(depth, painter)
	l.z_index = z
	layers.append(l)
	add_child(l)

static func gradient(l: Layer, r: Rect2, top: Color, bottom: Color) -> void:
	l.ink.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([top, top, bottom, bottom]))

static func glow(l: Layer, p: Vector2, r: float, c: Color) -> void:
	for i in 5:
		l.ink.draw_circle(p, r * (1.0 - i * 0.17), Color(c, c.a * 0.22))

func _market() -> void:
	_add(0.03, _market_sky, -60)
	_add(0.18, _market_city, -50)
	_add(0.42, _market_far_stalls, -40)
	_add(0.78, _market_stalls, -30)
	_add(0.78, _lanterns.bind(-560.0, 230.0, 1.0), -29)
	_add(1.0, _market_floor, -20)

func _market_sky(l: Layer) -> void:
	gradient(l, Rect2(-2600, -1600, 5200, 1700), Color("170a2b"), Color("74336f"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 130:
		l.ink.draw_circle(Vector2(rng.randf_range(-1900, 1900), rng.randf_range(-1300, -420)), rng.randf_range(1.2, 3.4), Color(Pal.CREAM, rng.randf_range(0.25, 0.9)), true, -1, true)
	glow(l, Vector2(560, -690), 230, Color(Pal.GLOW, 0.32))
	l.ink.draw_circle(Vector2(560, -690), 92, Pal.CREAM, true, -1, true)
	for q: Array in [[Vector2(530, -712), 17.0], [Vector2(588, -664), 24.0], [Vector2(560, -742), 9.0]]:
		l.ink.draw_circle(q[0], q[1], Pal.CREAM_DARK, true, -1, true)

func _market_city(l: Layer) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var x := -W
	while x < W:
		var w := rng.randf_range(110, 230)
		var h := rng.randf_range(330, 610)
		l.ink.draw_rect(Rect2(x, -h, w + 2, h + 60), Color("36174b"))
		if rng.randf() < 0.4: l.ink.draw_colored_polygon(PackedVector2Array([Vector2(x, -h), Vector2(x + w * 0.5, -h - 60), Vector2(x + w, -h)]), Color("36174b"))
		for iy in int((h - 90) / 54.0):
			for ix in int((w - 20) / 40.0):
				if rng.randf() < 0.36:
					l.ink.draw_rect(Rect2(x + 18 + ix * 40, -h + 32 + iy * 54, 17, 25), Color(Pal.LANTERN, rng.randf_range(0.35, 0.8)))
		x += w

func _awning(l: Layer, x: float, w: float, y: float, h: float, a: Color, b: Color) -> void:
	var n := int(w / 46.0)
	var sw := w / n
	for i in n:
		var c := a if i % 2 == 0 else b
		var x0 := x + i * sw
		l.ink.draw_colored_polygon(PackedVector2Array([Vector2(x0 + (x + w * 0.5 - x0) * 0.12, y), Vector2(x0 + sw + (x + w * 0.5 - x0 - sw) * 0.12, y), Vector2(x0 + sw, y + h), Vector2(x0, y + h)]), c)
		l.ink.draw_circle(Vector2(x0 + sw * 0.5, y + h), sw * 0.5, c, true, -1, true)

func _market_far_stalls(l: Layer) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var x := -W
	while x < W:
		var w := rng.randf_range(270, 370)
		l.ink.draw_rect(Rect2(x + 14, -250, w - 28, 280), Color("592a5c"))
		l.ink.draw_rect(Rect2(x + 34, -205, w - 68, 100), Color("c4673f"))
		glow(l, Vector2(x + w * 0.5, -160), 130, Color(Pal.GLOW, 0.2))
		_awning(l, x, w, -330, 82, Color("8f3355"), Color("b57a72"))
		x += w + rng.randf_range(20, 90)

func _market_stalls(l: Layer) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var x := -W
	var k := 0
	while x < W:
		var w := 430.0
		var main: Color = [Pal.CHILLI, Pal.TEAL, Pal.LANTERN][k % 3]
		l.ink.draw_rect(Rect2(x + 24, -360, 18, 390), Pal.WOOD_DARK)
		l.ink.draw_rect(Rect2(x + w - 42, -360, 18, 390), Pal.WOOD_DARK)
		l.ink.draw_rect(Rect2(x + 42, -330, w - 84, 200), Color("3a1a44"))
		glow(l, Vector2(x + w * 0.5, -230), 150, Color(Pal.LANTERN, 0.3))
		l.ink.draw_rect(Rect2(x + 52, -258, w - 104, 9), Pal.WOOD)
		for i in 7:
			var px := x + 78 + i * 46
			var c: Color = [Pal.TEAL, Pal.CHILLI, Pal.CREAM, Pal.BRASS][rng.randi() % 4]
			var h := rng.randf_range(24, 48)
			l.ink.draw_rect(Rect2(px, -258 - h, 27, h), c.darkened(0.12))
			l.ink.draw_rect(Rect2(px + 18, -258 - h, 9, h), c.darkened(0.3))
		l.ink.draw_rect(Rect2(x + 10, -146, w - 20, 176), Pal.WOOD)
		l.ink.draw_rect(Rect2(x + 10, -146, w - 20, 17), Pal.WOOD.lightened(0.18))
		for i in 8: l.ink.draw_rect(Rect2(x + 10 + i * 52, -128, 4, 158), Pal.WOOD_DARK)
		for i in 9:
			l.ink.draw_circle(Vector2(x + 46 + i * 42, -152), 19, [Pal.CHILLI, Pal.LANTERN, Color("8fb84a")][k % 3].darkened(0.08 * (i % 3)), true, -1, true)
		_awning(l, x - 14, w + 28, -452, 108, main, Pal.CREAM)
		x += w + 100
		k += 1

func _lanterns(l: Layer, y: float, gap: float, size: float) -> void:
	var n := int(W / gap)
	var last := Vector2.ZERO
	for i in range(-n, n + 1):
		var sag := 34.0 if i % 2 == 0 else 0.0
		var p := Vector2(i * gap, y + sag)
		if i > -n: l.ink.draw_line(last, p, Pal.INK, 4, true)
		last = p
	for i in range(-n, n + 1):
		l.swing(_lantern.bind(Pal.LANTERN if i % 2 == 0 else Pal.CHILLI, size), Vector2(i * gap, y + (34.0 if i % 2 == 0 else 0.0)))

func _lantern(l: Layer, col: Color, size: float) -> void:
	var c := Vector2(0, 58 * size)
	glow(l, c, 104 * size, Color(col, 0.26))
	l.ink.draw_line(Vector2.ZERO, c, Pal.INK, 4, true)
	l.ink.draw_set_transform(c, 0.0, Vector2(1.0, 0.86) * size)
	l.ink.draw_circle(Vector2.ZERO, 37, col)
	l.ink.draw_circle(Vector2(-9, -4), 21, Pal.GLOW)
	l.ink.draw_rect(Rect2(-17, -45, 34, 11), Pal.WOOD_DARK)
	l.ink.draw_rect(Rect2(-17, 34, 34, 11), Pal.WOOD_DARK)
	l.ink.draw_set_transform(Vector2.ZERO)

func _market_floor(l: Layer) -> void:
	gradient(l, Rect2(-W, -30, W * 2, 900), Color("7a4058"), Color("2c1338"))
	for r in 6:
		var y := -30.0 + r * r * 13.0 + r * 18.0
		l.ink.draw_line(Vector2(-W, y), Vector2(W, y), Color("8f5064", 0.55), 3.0 + r)
		for i in range(-34, 35):
			var x := (i + (0.5 if r % 2 else 0.0)) * 104.0 * (1.0 + r * 0.15)
			l.ink.draw_line(Vector2(x, y), Vector2(x * 1.03, y + 30 + r * 26), Color("8f5064", 0.35), 3)

# ---------- open sky ----------

func _sky() -> void:
	_add(0.02, _sky_paint, -60)
	_add(0.0, _sky_clouds.bind(90.0, 0.7, 0.35), -50)
	_add(0.0, _sky_clouds.bind(260.0, 1.3, 0.75), -40)

func _sky_paint(l: Layer) -> void:
	gradient(l, Rect2(-2600, -1700, 5200, 3400), Color("170a2b"), Color("8a4078"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 160: l.ink.draw_circle(Vector2(rng.randf_range(-1900, 1900), rng.randf_range(-1100, 700)), rng.randf_range(1.2, 3.4), Color(Pal.CREAM, rng.randf_range(0.2, 0.9)), true, -1, true)
	glow(l, Vector2(-520, -360), 260, Color(Pal.GLOW, 0.3))
	l.ink.draw_circle(Vector2(-520, -360), 104, Pal.CREAM, true, -1, true)

func _sky_clouds(l: Layer, pace: float, size: float, alpha: float) -> void:
	for i in 7: l.slide(_cloud.bind(size, alpha), Vector2(i * 640.0, -420.0 + fmod(i * 317.0, 900.0)), pace, 4480.0)

func _cloud(l: Layer, size: float, alpha: float) -> void:
	for q: Array in [[-90, 10, 50], [-30, -18, 68], [50, -8, 60], [104, 16, 42]]:
		l.ink.draw_circle(Vector2(q[0], q[1]) * size, q[2] * size, Color(Color("b58ab0"), alpha))

# ---------- helpers for indoor and outdoor places ----------

func _wall(l: Layer, top: Color, bottom: Color, skirting: Color) -> void:
	gradient(l, Rect2(-W, -1400, W * 2, 1400), top, bottom)
	l.ink.draw_rect(Rect2(-W, -34, W * 2, 36), skirting)

func _floor(l: Layer, near: Color, far: Color, line: Color, gap := 150.0) -> void:
	gradient(l, Rect2(-W, 0, W * 2, 900), far, near)
	for i in range(-24, 25): l.ink.draw_line(Vector2(i * gap, 0), Vector2(i * gap * 1.9, 500), line, 4)
	for r in 4: l.ink.draw_line(Vector2(-W, 18 + r * r * 34 + r * 20), Vector2(W, 18 + r * r * 34 + r * 20), line, 3 + r)

func _stars(l: Layer, top: Color, bottom: Color, seed_ := 7, moon := Vector2(520, -640)) -> void:
	gradient(l, Rect2(-2600, -1700, 5200, 2300), top, bottom)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in 140: l.ink.draw_circle(Vector2(rng.randf_range(-1900, 1900), rng.randf_range(-1400, -220)), rng.randf_range(1.2, 3.4), Color(Pal.CREAM, rng.randf_range(0.25, 0.9)))
	if moon != Vector2.ZERO:
		glow(l, moon, 230, Color(Pal.GLOW, 0.3))
		l.ink.draw_circle(moon, 92, Pal.CREAM)
		l.ink.draw_circle(moon + Vector2(-28, -22), 17, Pal.CREAM_DARK)
		l.ink.draw_circle(moon + Vector2(28, 26), 24, Pal.CREAM_DARK)

# ---------- wedding ----------

func _wedding() -> void:
	_add(0.03, func(l: Layer) -> void:
		gradient(l, Rect2(-2600, -1600, 5200, 1900), Color("ff9e7a"), Color("ffe3b0"))
		glow(l, Vector2(-420, -560), 300, Color(Pal.WHITE, 0.5))
		l.ink.draw_circle(Vector2(-420, -560), 100, Pal.WHITE), -60)
	_add(0.3, func(l: Layer) -> void:
		for i in range(-8, 9): l.ink.draw_circle(Vector2(i * 330, 60), 250 + (i * 37) % 70, Color("d98a7a")), -50)
	_add(0.6, func(l: Layer) -> void:
		for i in range(-9, 10): l.ink.draw_circle(Vector2(i * 260 + 90, 50), 170 + (i * 53) % 50, Color("7fae6a")), -40)
	_add(1.0, func(l: Layer) -> void:
		gradient(l, Rect2(-W, -20, W * 2, 900), Color("9cc873"), Color("4f8a55"))
		l.ink.draw_colored_polygon(PackedVector2Array([Vector2(-90, -20), Vector2(90, -20), Vector2(420, 600), Vector2(-420, 600)]), Pal.CHILLI)
		for i in 40: l.ink.draw_circle(Vector2(-1950 + i * 100, 40 + (i * 71) % 150), 9, [Pal.WHITE, Color("f7b7a8"), Pal.GLOW][i % 3]), -20)

# ---------- alley ----------

func _alley() -> void:
	_add(0.03, _stars.bind(Color("0e0a22"), Color("3a2458"), 9, Vector2(330, -640)), -60)
	_add(0.25, _market_city, -50)
	_add(1.0, func(l: Layer) -> void:
		for side: float in [-1.0, 1.0]:
			var x := -W if side < 0 else 430.0
			var w := W - 430.0
			l.ink.draw_rect(Rect2(x, -900, w, 900), Color("4a2742"))
			for r in 22:
				for c in 26:
					var bx := x + c * 118.0 + (59.0 if r % 2 else 0.0)
					if bx + 106 < x + w: l.ink.draw_rect(Rect2(bx, -896 + r * 41, 106, 32), Color("5a3050").lightened(0.05 * ((r * 7 + c * 3) % 3)))
		for q: Vector2 in [Vector2(-900, -560), Vector2(-560, -560), Vector2(620, -560), Vector2(960, -560)]:
			l.ink.draw_rect(Rect2(q.x - 12, q.y - 12, 154, 194), Color("2b1530"))
			l.ink.draw_rect(Rect2(q.x, q.y, 130, 170), Color("e09a4a") if int(q.x) % 100 == 0 else Color("301a44"))
		_floor(l, Color("1c1028"), Color("46304f"), Color("2e1d38")), -30)
	_add(1.0, func(l: Layer) -> void:
		for x: float in [-820.0, 760.0]:
			l.ink.draw_rect(Rect2(x, -124, 112, 136), Pal.STEEL_DARK)
			for i in 4: l.ink.draw_rect(Rect2(x + 12 + i * 26, -112, 7, 116), Color("5d6876"))
			l.ink.draw_rect(Rect2(x - 9, -142, 130, 21), Pal.STEEL)
		for i in 3: l.ink.draw_rect(Rect2(-690 + i * 74, -72 - (i % 2) * 0, 68, 82), Pal.WOOD.darkened(0.1 * i)), -20)

# ---------- storeroom corridor ----------

func _store() -> void:
	_add(0.6, _wall.bind(Color("2a1a38"), Color("52304f"), Pal.WOOD_DARK), -50)
	_add(0.8, func(l: Layer) -> void:
		for i in range(-10, 11):
			if absi(i) < 2: continue
			l.ink.draw_rect(Rect2(i * 290 - 100, -620, 200, 620), Color("3c2340"))
			for k in 4:
				l.ink.draw_rect(Rect2(i * 290 - 100, -500 + k * 140, 200, 15), Pal.WOOD)
				for j in 4: l.ink.draw_rect(Rect2(i * 290 - 88 + j * 45, -500 + k * 140 - 46 - (j * i * 7) % 24, 36, 46 + absi(j * i * 7) % 24), [Pal.TEAL_DARK, Pal.CHILLI_DARK, Pal.BRASS_DARK, Color("6d5a80")][absi(j + k + i) % 4]), -40)
	_add(1.0, func(l: Layer) -> void:
		_floor(l, Color("24142c"), Color("6b4350"), Color("3c2436"))
		for x: float in [-430.0, 430.0]:
			glow(l, Vector2(x, -430), 170, Color(Pal.LANTERN, 0.35))
			l.ink.draw_line(Vector2(x, -330), Vector2(x, -400), Pal.WOOD_DARK, 19)
			l.ink.draw_circle(Vector2(x, -430), 27, Pal.LANTERN)
			l.ink.draw_circle(Vector2(x, -424), 14, Pal.GLOW), -20)

func _bath() -> void:
	_add(1.0, func(l: Layer) -> void:
		_wall(l, Color("bfe3dc"), Color("8cc7c0"), Pal.TEAL_DARK)
		for r in 10:
			for c in range(-16, 17): l.ink.draw_rect(Rect2(c * 92, -930 + r * 92, 86, 86), Color("d3efe8", 0.6))
		_floor(l, Color("4c8f8d"), Color("8cc7c0"), Color("6aadaa"), 90), -20)

# ---------- kitchen ----------

func _kitchen() -> void:
	_add(0.7, func(l: Layer) -> void:
		_wall(l, Color("7a2f36"), Color("c25a3c"), Pal.WOOD_DARK)
		for r in 9:
			for c in range(-24, 25): l.ink.draw_rect(Rect2(c * 96, -760 + r * 78, 90, 72), Color("e8a35c", 0.16 + 0.08 * ((r + c) % 2)))
		for i in range(-6, 7):
			glow(l, Vector2(i * 420, -470), 150, Color(Pal.GLOW, 0.3)), -50)
	_add(0.85, func(l: Layer) -> void:
		l.ink.draw_line(Vector2(-W, -560), Vector2(W, -560), Pal.STEEL_DARK, 13)
		for i in range(-9, 10):
			var x := i * 190.0
			l.ink.draw_line(Vector2(x, -556), Vector2(x, -500), Pal.STEEL, 6)
			l.ink.draw_circle(Vector2(x, -456), 47 + absi(i * 13) % 17, [Pal.BRASS, Pal.STEEL_DARK, Pal.TEAL_DARK][absi(i) % 3])
			l.ink.draw_circle(Vector2(x - 11, -466), 25, [Pal.GLOW, Pal.STEEL, Pal.TEAL][absi(i) % 3])
		for i in range(-7, 8):
			var x := i * 330.0
			l.ink.draw_rect(Rect2(x - 150, -190, 300, 200), Pal.STEEL)
			l.ink.draw_rect(Rect2(x - 150, -190, 300, 21), Pal.WHITE)
			l.ink.draw_rect(Rect2(x - 112, -140, 224, 112), Pal.INK)
			glow(l, Vector2(x, -70), 105, Color(Pal.LANTERN, 0.6))
			for k in 4: l.ink.draw_colored_polygon(PackedVector2Array([Vector2(x - 84 + k * 46, -32), Vector2(x - 40 + k * 46, -32), Vector2(x - 62 + k * 46, -88 - (k % 2) * 16)]), [Pal.LANTERN, Pal.CHILLI][k % 2]), -40)
	_add(1.0, _floor.bind(Color("3a1a2c"), Color("93503f"), Color("5a2c34"), 110), -20)

# ---------- Amma's room ----------

func _parlour() -> void:
	_add(0.75, func(l: Layer) -> void:
		_wall(l, Color("8a3f48"), Color("d17f58"), Pal.WOOD)
		for i in range(-30, 31): l.ink.draw_rect(Rect2(i * 110, -1400, 42, 1366), Color("e8a35c", 0.2))
		for q: Array in [[-520, -520, 150, 120], [-300, -560, 110, 150], [330, -540, 170, 130], [600, -520, 120, 150]]:
			l.ink.draw_rect(Rect2(q[0] - 12, q[1] - 12, q[2] + 24, q[3] + 24), Pal.BRASS)
			l.ink.draw_rect(Rect2(q[0], q[1], q[2], q[3]), Pal.CREAM)
			l.ink.draw_circle(Vector2(q[0] + q[2] * 0.5, q[1] + q[3] * 0.45), q[3] * 0.2, Pal.INK)
			l.ink.draw_circle(Vector2(q[0] + q[2] * 0.5, q[1] + q[3] * 0.95), q[3] * 0.3, Pal.INK)
		glow(l, Vector2(0, -560), 300, Color(Pal.GLOW, 0.4))
		l.ink.draw_line(Vector2(0, -1400), Vector2(0, -640), Pal.WOOD_DARK, 7)
		l.ink.draw_colored_polygon(PackedVector2Array([Vector2(-50, -640), Vector2(50, -640), Vector2(112, -550), Vector2(-112, -550)]), Pal.TEAL), -50)
	_add(1.0, func(l: Layer) -> void:
		_floor(l, Color("4a2030"), Color("a35c44"), Color("7a4038"))
		for i in 3: l.ink.draw_colored_polygon(PackedVector2Array([Vector2(-640 + i * 60, 14 + i * 9), Vector2(640 - i * 60, 14 + i * 9), Vector2(820 - i * 90, 150 - i * 15), Vector2(-820 + i * 90, 150 - i * 15)]), [Pal.CHILLI, Pal.CREAM, Pal.TEAL_DARK][i]), -20)

# ---------- the last plate ----------

func _vault() -> void:
	_add(0.7, func(l: Layer) -> void:
		_wall(l, Color("140b22"), Color("3c2350"), Color("251436"))
		for r in 13:
			for c in range(-12, 13): l.ink.draw_rect(Rect2(c * 210 + (105 if r % 2 else 0), -900 + r * 68, 202, 60), Color("4a2d60", 0.35 + 0.15 * ((r * 5 + c * 3) % 3) * 0.5)), -50)
	_add(0.85, func(l: Layer) -> void:
		for x: float in [-900.0, -520.0, 520.0, 900.0]:
			l.ink.draw_rect(Rect2(x - 46, -900, 92, 910), Color("57366c"))
			l.ink.draw_rect(Rect2(x + 14, -900, 32, 910), Color("40274f"))
			l.ink.draw_rect(Rect2(x - 66, -40, 132, 50), Color("6b457f")), -40)
	_add(1.0, _floor.bind(Color("170c24"), Color("543362"), Color("33203f")), -20)

func _hill() -> void:
	_add(0.03, _stars.bind(Color("0f0a26"), Color("5a3a7a"), 4, Vector2(300, -520)), -60)
	_add(0.16, func(l: Layer) -> void: l.add(_market_city, Vector2(0, 330)), -50)
	_add(1.0, func(l: Layer) -> void:
		var top := PackedVector2Array()
		for i in 41: top.append(Vector2(-2000 + i * 100, 30 + pow((i - 20) / 20.0, 2) * 420))
		top.append(Vector2(2000, 1200))
		top.append(Vector2(-2000, 1200))
		l.ink.draw_colored_polygon(top, Color("243f45"))
		for i in 60: l.ink.draw_line(Vector2(-900 + i * 30, 44 + pow((i - 30) / 67.0, 2) * 420), Vector2(-894 + i * 30, 22 + pow((i - 30) / 67.0, 2) * 420), Color("37605c"), 5), -20)

# ---------- moving road for the chase ----------

func _road() -> void:
	_add(0.03, _stars.bind(Color("170a2b"), Color("74336f"), 7), -60)
	_add(0.0, func(l: Layer) -> void: for i in 14: l.slide(_house.bind(i), Vector2(i * 300.0, 0), 230.0, 4200.0), -50)
	_add(0.0, func(l: Layer) -> void: for i in 7: l.slide(_road_stall.bind(i), Vector2(i * 640.0, 0), 640.0, 4480.0), -40)
	_add(0.0, func(l: Layer) -> void:
		gradient(l, Rect2(-W, -20, W * 2, 900), Color("5a3452"), Color("2c1338"))
		for i in 16: l.slide(func(k: Layer) -> void: k.ink.draw_rect(Rect2(-80, 92, 160, 15), Pal.GLOW), Vector2(i * 280.0, 0), 1500.0, 4480.0), -20)

func _house(l: Layer, i: int) -> void:
	var h := 300.0 + (i * 97) % 260
	l.ink.draw_rect(Rect2(-150, -h, 302, h + 20), Color("36174b"))
	for q in 9:
		if (q * 5 + i * 3) % 4 < 2: l.ink.draw_rect(Rect2(-110 + (q % 3) * 85, -h + 40 + (q / 3) * 80, 32, 44), Color(Pal.LANTERN, 0.7))

func _road_stall(l: Layer, i: int) -> void:
	l.ink.draw_rect(Rect2(-180, -130, 360, 140), Pal.WOOD)
	l.ink.draw_rect(Rect2(-170, -300, 16, 200), Pal.WOOD_DARK)
	l.ink.draw_rect(Rect2(154, -300, 16, 200), Pal.WOOD_DARK)
	glow(l, Vector2(0, -190), 130, Color(Pal.LANTERN, 0.35))
	for k in 8: l.ink.draw_circle(Vector2(-150 + k * 43, -136), 19, [Pal.CHILLI, Pal.LANTERN, Color("8fb84a")][i % 3])
	_awning(l, -210, 420, -372, 84, [Pal.TEAL, Pal.CHILLI, Pal.LANTERN][i % 3], Pal.CREAM)

func _runway() -> void:
	_add(0.5, func(l: Layer) -> void:
		gradient(l, Rect2(-W, -1400, W * 2, 1500), Color("150a24"), Color("5a2460"))
		for i in range(-8, 9): l.ink.draw_colored_polygon(PackedVector2Array([Vector2(i * 260 - 20, -900), Vector2(i * 260 + 20, -900), Vector2(i * 260 + 130, 40), Vector2(i * 260 - 130, 40)]), Color(Pal.GLOW, 0.1)), -50)
	_add(1.0, func(l: Layer) -> void:
		l.ink.draw_rect(Rect2(-W, 0, W * 2, 700), Color("1c0f2c"))
		l.ink.draw_rect(Rect2(-W, 14, W * 2, 70), Pal.CREAM)
		l.ink.draw_rect(Rect2(-W, 84, W * 2, 26), Pal.CREAM_DARK)
		for i in range(-20, 21): l.ink.draw_circle(Vector2(i * 120, 97), 9, Pal.LANTERN), -20)

# ==================== Mission 2 ====================

func _bedroom() -> void:
	_add(1.0, func(l: Layer) -> void:
		_wall(l, Color("1c2f3a"), Color("2f5a55"), Pal.WOOD_DARK)
		l.ink.draw_rect(Rect2(140, -560, 260, 300), Pal.WOOD)
		l.ink.draw_rect(Rect2(156, -544, 228, 268), Color("1b2350"))
		glow(l, Vector2(290, -440), 90, Color(Pal.GLOW, 0.4))
		l.ink.draw_circle(Vector2(290, -440), 40, Pal.CREAM)
		l.ink.draw_rect(Rect2(264, -544, 11, 268), Pal.WOOD)
		l.ink.draw_colored_polygon(PackedVector2Array([Vector2(156, -276), Vector2(384, -276), Vector2(260, 60), Vector2(-120, 60)]), Color(Pal.CREAM, 0.09))
		l.ink.draw_rect(Rect2(-700, -120, 430, 90), Pal.WOOD)
		l.ink.draw_rect(Rect2(-716, -230, 27, 260), Pal.WOOD_DARK)
		l.ink.draw_rect(Rect2(-690, -160, 420, 72), Pal.TEAL_DARK)
		l.ink.draw_rect(Rect2(-680, -186, 110, 45), Pal.CREAM)
		_floor(l, Color("22302f"), Color("4d6a5c"), Color("33504a")), -20)

func _far_hills(l: Layer, c: Color, h: float, n: int, seed_: int) -> void:
	for i in range(-n, n + 1): l.ink.draw_circle(Vector2(i * 420, 130), h + absi((i * seed_) % 90), c)

func _station() -> void:
	_add(0.03, _stars.bind(Color("08201f"), Color("2f6a5a"), 5, Vector2(-520, -600)), -60)
	_add(0.2, _far_hills.bind(Color("124038"), 330.0, 8, 37), -50)
	_add(0.7, func(l: Layer) -> void:
		for i in range(-3, 4):
			var x := i * 760.0
			for k: float in [-300.0, 300.0]: l.ink.draw_rect(Rect2(x + k - 12, -520, 24, 520), Pal.BRASS_DARK)
			l.ink.draw_colored_polygon(PackedVector2Array([Vector2(x - 372, -500), Vector2(x + 372, -500), Vector2(x + 290, -590), Vector2(x - 290, -590)]), Pal.CHILLI_DARK)
			for k in 12: l.ink.draw_circle(Vector2(x - 341 + k * 62, -500), 31, Pal.CREAM if k % 2 else Pal.CHILLI_DARK)
			glow(l, Vector2(x, -430), 120, Color(Pal.GLOW, 0.4))
			l.ink.draw_circle(Vector2(x, -430), 23, Pal.GLOW)
			l.ink.draw_rect(Rect2(x - 130, -80, 260, 17), Pal.WOOD)
			for k: float in [-110.0, 100.0]: l.ink.draw_rect(Rect2(x + k, -64, 13, 64), Pal.WOOD_DARK), -40)
	_add(1.0, func(l: Layer) -> void:
		gradient(l, Rect2(-W, -14, W * 2, 160), Color("a08a68"), Color("776650"))
		l.ink.draw_rect(Rect2(-W, 100, W * 2, 13), Pal.CREAM)
		l.ink.draw_rect(Rect2(-W, 146, W * 2, 700), Color("1c2a28"))
		l.ink.draw_rect(Rect2(-W, 230, W * 2, 11), Pal.STEEL), -20)

func _tree(l: Layer, size: float, c: Color) -> void:
	l.ink.draw_rect(Rect2(-9 * size, -100 * size, 18 * size, 130 * size), Color("1d2a26"))
	for k in 3: l.ink.draw_colored_polygon(PackedVector2Array([Vector2(-80 * size + k * 14 * size, -70 * size - k * 70 * size), Vector2(80 * size - k * 14 * size, -70 * size - k * 70 * size), Vector2(0, -190 * size - k * 70 * size)]), c)

func _countryside(l: Layer) -> void:
	for i in 8: l.slide(func(k: Layer) -> void: k.ink.draw_circle(Vector2(0, 230), 420, Color("154a40")), Vector2(i * 560.0, 0), 90.0, 4480.0)
	for i in 14: l.slide(_tree.bind(0.8 + (i * 7 % 5) * 0.14, Color("0f3a32")), Vector2(i * 320.0, 20), 420.0, 4480.0)

## Fields rushing past, seen from beside the train.
func _track() -> void:
	_add(0.03, _stars.bind(Color("08201f"), Color("2f6a5a"), 5, Vector2(420, -560)), -60)
	_add(0.0, _countryside, -50)
	_add(0.0, func(l: Layer) -> void:
		gradient(l, Rect2(-W, 0, W * 2, 900), Color("2a5a49"), Color("0f2a26"))
		l.ink.draw_rect(Rect2(-W, 26, W * 2, 48), Color("4b4038"))
		for i in 40: l.slide(func(k: Layer) -> void: k.ink.draw_rect(Rect2(-22, 30, 44, 36), Pal.WOOD_DARK), Vector2(i * 112.0, 0), 1500.0, 4480.0)
		for i in 9: l.slide(func(k: Layer) -> void: k.ink.draw_circle(Vector2(0, 170), 34, Color("1a4238")), Vector2(i * 497.0, 0), 1700.0, 4480.0), -20)
	_add(0.0, func(l: Layer) -> void:
		l.ink.draw_rect(Rect2(-W, 30, W * 2, 9), Pal.STEEL)
		l.ink.draw_rect(Rect2(-W, 56, W * 2, 9), Pal.STEEL), -19)

func _roof() -> void:
	_add(0.03, _stars.bind(Color("08201f"), Color("2f6a5a"), 11, Vector2(360, -560)), -60)
	_add(0.0, _countryside, -50)
	_add(1.0, func(l: Layer) -> void:
		for i in range(-4, 5):
			var x := i * 900.0
			l.ink.draw_rect(Rect2(x - 420, 8, 840, 700), Pal.GREEN_MID)
			l.ink.draw_rect(Rect2(x - 420, 64, 840, 13), Pal.BRASS)
			for k in 6:
				l.ink.draw_rect(Rect2(x - 380 + k * 132, 112, 92, 130), Pal.GLOW)
				l.ink.draw_rect(Rect2(x - 380 + k * 132, 112, 92, 15), Pal.CREAM)
			l.ink.draw_colored_polygon(PackedVector2Array([Vector2(x - 440, 40), Vector2(x - 400, -4), Vector2(x + 400, -4), Vector2(x + 440, 40)]), Color("cbb98f"))
			l.ink.draw_rect(Rect2(x - 440, 38, 880, 11), Pal.BRASS_DARK)
			l.ink.draw_rect(Rect2(x + 420, 120, 60, 30), Pal.INK), -20)

## Inside a carriage. The windows are real gaps with the night going past behind them.
func _carriage(wall: Color, panel: Color, trim: Color, floor_: Color, light := Pal.GLOW, dull := false) -> void:
	_add(0.03, _stars.bind(Color("08201f") if not dull else Color("303036"), Color("2f6a5a") if not dull else Color("77777f"), 5, Vector2(300, -430)), -60)
	if not dull: _add(0.0, func(l: Layer) -> void: _countryside(l), -55)
	_add(1.0, func(l: Layer) -> void:
		l.ink.draw_rect(Rect2(-W, -1400, W * 2, 960), wall)
		l.ink.draw_rect(Rect2(-W, -250, W * 2, 252), panel)
		l.ink.draw_rect(Rect2(-W, -264, W * 2, 16), trim)
		l.ink.draw_rect(Rect2(-W, -452, W * 2, 13), trim)
		for i in range(-9, 10):
			var x := i * 320.0
			l.ink.draw_rect(Rect2(x - 60, -452, 120, 204), wall)
			l.ink.draw_rect(Rect2(x - 66, -446, 9, 188), trim)
			l.ink.draw_rect(Rect2(x + 57, -446, 9, 188), trim)
			l.ink.draw_rect(Rect2(x - 130, -210, 260, 160), panel.lightened(0.07))
			l.ink.draw_rect(Rect2(x - 118, -198, 236, 136), panel)
			glow(l, Vector2(x, -500), 105, Color(light, 0.35))
			l.ink.draw_colored_polygon(PackedVector2Array([Vector2(x - 27, -478), Vector2(x + 27, -478), Vector2(x + 15, -520), Vector2(x - 15, -520)]), light)
			l.ink.draw_rect(Rect2(x - 7, -478, 14, 23), trim)
		l.ink.draw_rect(Rect2(-W, -16, W * 2, 18), trim.darkened(0.3))
		_floor(l, floor_.darkened(0.4), floor_, floor_.darkened(0.25)), -20)

func _corridor() -> void:
	_carriage(Color("1c4a40"), Color("5f3a2c"), Pal.BRASS, Color("8a3b3f"))

func _dining() -> void:
	_carriage(Color("4b2338"), Color("6e3b30"), Pal.BRASS, Color("2c6a5c"))

func _luggage() -> void:
	_carriage(Color("2c4a42"), Color("6b513a"), Pal.BRASS_DARK, Color("7d6a4c"), Pal.LANTERN)

func _baron() -> void:
	_carriage(Color("74747b"), Color("5f5f66"), Color("a2a2a8"), Color("8b8b91"), Color("d6d6da"), true)

func _baroncolour() -> void:
	_carriage(Color("c2404a"), Color("1fa090"), Pal.GLOW, Color("e08a3c"))

func _snow() -> void:
	_add(0.03, func(l: Layer) -> void: gradient(l, Rect2(-2600, -1600, 5200, 1900), Color("4b7fb5"), Color("d9eef7")), -60)
	_add(0.3, func(l: Layer) -> void:
		for i in range(-7, 8): l.ink.draw_colored_polygon(PackedVector2Array([Vector2(i * 420 - 300, 40), Vector2(i * 420 - 60, -330 - absi(i * 61) % 140), Vector2(i * 420 + 40, -240), Vector2(i * 420 + 290, 40)]), Color("a5cbe2")), -50)
	_add(1.0, func(l: Layer) -> void:
		gradient(l, Rect2(-W, -10, W * 2, 900), Color("f7fcff"), Color("b9d7e8"))
		for i in 60: l.slide(func(k: Layer) -> void: k.ink.draw_circle(Vector2.ZERO, 4 + i % 4, Pal.WHITE), Vector2(i * 53.0, -620 + (i * 97) % 640), 40.0 + i % 5 * 26, 3200.0), -20)

func _sunrise() -> void:
	_add(0.03, func(l: Layer) -> void:
		gradient(l, Rect2(-2600, -1600, 5200, 1900), Color("7a3f73"), Color("ffc27a"))
		glow(l, Vector2(0, -120), 520, Color(Pal.GLOW, 0.5))
		l.ink.draw_circle(Vector2(0, -120), 170, Color("ffe9b0")), -60)
	_add(0.25, _far_hills.bind(Color("a8566a"), 260.0, 8, 41), -50)
	_add(1.0, func(l: Layer) -> void:
		gradient(l, Rect2(-W, 0, W * 2, 900), Color("c98a55"), Color("5f3a4a"))
		for i in range(-30, 31): l.ink.draw_rect(Rect2(i * 112 - 22, 30, 44, 36), Pal.WOOD_DARK)
		l.ink.draw_rect(Rect2(-W, 30, W * 2, 9), Pal.CREAM_DARK)
		l.ink.draw_rect(Rect2(-W, 56, W * 2, 9), Pal.CREAM_DARK), -20)

func _lair() -> void:
	_add(1.0, func(l: Layer) -> void:
		_wall(l, Color("56565d"), Color("85858c"), Color("44444a"))
		for i in range(-8, 9):
			l.ink.draw_rect(Rect2(i * 330 - 80, -520, 160, 220), Color("9d9da3"))
			l.ink.draw_rect(Rect2(i * 330 - 68, -508, 136, 196), Color("7b7b82"))
		_floor(l, Color("4a4a50"), Color("909096"), Color("6f6f76")), -20)

func _fridge() -> void:
	_add(1.0, func(l: Layer) -> void:
		gradient(l, Rect2(-W, -1400, W * 2, 2400), Color("c9e6ee"), Color("8fbccb"))
		for y: float in [-420.0, 44.0]:
			l.ink.draw_rect(Rect2(-W, y, W * 2, 21), Pal.WHITE)
			l.ink.draw_rect(Rect2(-W, y + 21, W * 2, 13), Color("7ba9b8")), -20)

func _judges() -> void:
	_runway()
