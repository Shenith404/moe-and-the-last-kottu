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

func _add(depth: float, painter: Callable, moving := false, z := -10) -> void:
	var l := Layer.new().setup(depth, painter, moving)
	l.z_index = z
	layers.append(l)
	add_child(l)

static func gradient(ci: CanvasItem, r: Rect2, top: Color, bottom: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([top, top, bottom, bottom]))

static func glow(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void:
	for i in 5:
		ci.draw_circle(p, r * (1.0 - i * 0.17), Color(c, c.a * 0.22))

func _market() -> void:
	_add(0.03, _market_sky, false, -60)
	_add(0.18, _market_city, false, -50)
	_add(0.42, _market_far_stalls, false, -40)
	_add(0.78, _market_stalls, false, -30)
	_add(0.78, _lanterns.bind(-560.0, 230.0, 1.0), true, -29)
	_add(1.0, _market_floor, false, -20)
	_add(1.35, _market_front, false, 60)

func _market_sky(l: Layer) -> void:
	gradient(l, Rect2(-2600, -1600, 5200, 1700), Color("170a2b"), Color("74336f"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 130:
		l.draw_circle(Vector2(rng.randf_range(-1900, 1900), rng.randf_range(-1300, -420)), rng.randf_range(1.2, 3.4), Color(Pal.CREAM, rng.randf_range(0.25, 0.9)), true, -1, true)
	glow(l, Vector2(560, -690), 230, Color(Pal.GLOW, 0.32))
	l.draw_circle(Vector2(560, -690), 92, Pal.CREAM, true, -1, true)
	for q: Array in [[Vector2(530, -712), 17.0], [Vector2(588, -664), 24.0], [Vector2(560, -742), 9.0]]:
		l.draw_circle(q[0], q[1], Pal.CREAM_DARK, true, -1, true)

func _market_city(l: Layer) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var x := -W
	while x < W:
		var w := rng.randf_range(110, 230)
		var h := rng.randf_range(330, 610)
		l.draw_rect(Rect2(x, -h, w + 2, h + 60), Color("36174b"))
		if rng.randf() < 0.4: l.draw_colored_polygon(PackedVector2Array([Vector2(x, -h), Vector2(x + w * 0.5, -h - 60), Vector2(x + w, -h)]), Color("36174b"))
		for iy in int((h - 90) / 54.0):
			for ix in int((w - 20) / 40.0):
				if rng.randf() < 0.36:
					l.draw_rect(Rect2(x + 18 + ix * 40, -h + 32 + iy * 54, 17, 25), Color(Pal.LANTERN, rng.randf_range(0.35, 0.8)))
		x += w

func _awning(l: Layer, x: float, w: float, y: float, h: float, a: Color, b: Color) -> void:
	var n := int(w / 46.0)
	var sw := w / n
	for i in n:
		var c := a if i % 2 == 0 else b
		var x0 := x + i * sw
		l.draw_colored_polygon(PackedVector2Array([Vector2(x0 + (x + w * 0.5 - x0) * 0.12, y), Vector2(x0 + sw + (x + w * 0.5 - x0 - sw) * 0.12, y), Vector2(x0 + sw, y + h), Vector2(x0, y + h)]), c)
		l.draw_circle(Vector2(x0 + sw * 0.5, y + h), sw * 0.5, c, true, -1, true)

func _market_far_stalls(l: Layer) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var x := -W
	while x < W:
		var w := rng.randf_range(270, 370)
		l.draw_rect(Rect2(x + 14, -250, w - 28, 280), Color("592a5c"))
		l.draw_rect(Rect2(x + 34, -205, w - 68, 100), Color("c4673f"))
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
		l.draw_rect(Rect2(x + 24, -360, 18, 390), Pal.WOOD_DARK)
		l.draw_rect(Rect2(x + w - 42, -360, 18, 390), Pal.WOOD_DARK)
		l.draw_rect(Rect2(x + 42, -330, w - 84, 200), Color("3a1a44"))
		glow(l, Vector2(x + w * 0.5, -230), 150, Color(Pal.LANTERN, 0.3))
		l.draw_rect(Rect2(x + 52, -258, w - 104, 9), Pal.WOOD)
		for i in 7:
			var px := x + 78 + i * 46
			var c: Color = [Pal.TEAL, Pal.CHILLI, Pal.CREAM, Pal.BRASS][rng.randi() % 4]
			var h := rng.randf_range(24, 48)
			l.draw_rect(Rect2(px, -258 - h, 27, h), c.darkened(0.12))
			l.draw_rect(Rect2(px + 18, -258 - h, 9, h), c.darkened(0.3))
		l.draw_rect(Rect2(x + 10, -146, w - 20, 176), Pal.WOOD)
		l.draw_rect(Rect2(x + 10, -146, w - 20, 17), Pal.WOOD.lightened(0.18))
		for i in 8: l.draw_rect(Rect2(x + 10 + i * 52, -128, 4, 158), Pal.WOOD_DARK)
		for i in 9:
			l.draw_circle(Vector2(x + 46 + i * 42, -152), 19, [Pal.CHILLI, Pal.LANTERN, Color("8fb84a")][k % 3].darkened(0.08 * (i % 3)), true, -1, true)
		_awning(l, x - 14, w + 28, -452, 108, main, Pal.CREAM)
		x += w + 100
		k += 1

func _lanterns(l: Layer, y: float, gap: float, size: float) -> void:
	var n := int(W / gap)
	var last := Vector2.ZERO
	for i in range(-n, n + 1):
		var sag := 34.0 if i % 2 == 0 else 0.0
		var p := Vector2(i * gap, y + sag)
		if i > -n: l.draw_line(last, p, Pal.INK, 4, true)
		last = p
	for i in range(-n, n + 1):
		var p := Vector2(i * gap, y + (34.0 if i % 2 == 0 else 0.0))
		var a := sin(l.clock * 1.5 + i * 0.9) * 0.13
		var c := p + Vector2(0, 58 * size).rotated(a)
		var col := Pal.LANTERN if i % 2 == 0 else Pal.CHILLI
		glow(l, c, 104 * size, Color(col, 0.26))
		l.draw_line(p, c, Pal.INK, 4, true)
		l.draw_set_transform(c, a, Vector2(1.0, 0.86) * size)
		l.draw_circle(Vector2.ZERO, 37, col, true, -1, true)
		l.draw_circle(Vector2(-9, -4), 21, Pal.GLOW, true, -1, true)
		l.draw_rect(Rect2(-17, -45, 34, 11), Pal.WOOD_DARK)
		l.draw_rect(Rect2(-17, 34, 34, 11), Pal.WOOD_DARK)
		l.draw_set_transform(Vector2.ZERO)

func _market_floor(l: Layer) -> void:
	gradient(l, Rect2(-W, -30, W * 2, 900), Color("7a4058"), Color("2c1338"))
	for r in 6:
		var y := -30.0 + r * r * 13.0 + r * 18.0
		l.draw_line(Vector2(-W, y), Vector2(W, y), Color("8f5064", 0.55), 3.0 + r)
		for i in range(-34, 35):
			var x := (i + (0.5 if r % 2 else 0.0)) * 104.0 * (1.0 + r * 0.15)
			l.draw_line(Vector2(x, y), Vector2(x * 1.03, y + 30 + r * 26), Color("8f5064", 0.35), 3)

func _market_front(l: Layer) -> void:
	for x: float in [-2100.0, -1190.0, 1190.0, 2100.0]:
		l.draw_rect(Rect2(x - 85, 28, 170, 400), Color("150a20"))
		l.draw_circle(Vector2(x - 40, 24), 42, Color("150a20"), true, -1, true)
		l.draw_circle(Vector2(x + 36, 16), 48, Color("150a20"), true, -1, true)
