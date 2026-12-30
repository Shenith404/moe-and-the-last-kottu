class_name Fx
extends Node2D
## Short bursts: dust, confetti, stars, sparks, hearts, feathers, steam.
var bits: Array = []
var kind := "dust"
var life := 1.2
var clock := 0.0
var ink := Tri.new()

static func burst(k: String, at: Vector2, n: int, power := 1.0) -> Fx:
	var f := Fx.new()
	f.kind = k
	f.position = at
	f.z_index = 30
	for i in n:
		var a := randf() * TAU
		var sp := randf_range(90, 420) * power
		var vel := Vector2(cos(a), sin(a)) * sp
		var col := Pal.CREAM
		match k:
			"dust": vel = Vector2(cos(a) * sp, -absf(sin(a)) * sp * 0.4); col = Color("d9b8a0")
			"confetti": vel.y -= 380 * power; col = [Pal.CHILLI, Pal.TEAL, Pal.LANTERN, Pal.CREAM][i % 4]; f.life = 3.0
			"stars", "sparks": col = Pal.GLOW
			"hearts": vel = Vector2(randf_range(-90, 90), randf_range(-240, -90)); col = Pal.CHILLI; f.life = 2.0
			"feathers": vel *= 0.7; col = Pal.WHITE; f.life = 2.2
			"steam": vel = Vector2(randf_range(-50, 50), randf_range(-210, -80)); f.life = 2.0
			"chilli": col = Pal.CHILLI
			"kottu": vel.y -= 300; col = [Pal.LANTERN, Pal.GLOW, Color("8fb84a"), Pal.CREAM][i % 4]; f.life = 2.2
			"snow", "splash": col = Pal.WHITE if k == "snow" else Color("8fd3e8"); vel.y -= 260
		f.bits.append([Vector2.ZERO, vel, col, randf_range(6, 17) * sqrt(power), randf() * TAU, randf_range(-8, 8)])
	return f

func _process(dt: float) -> void:
	clock += dt
	if clock > life:
		queue_free()
		return
	var fall: float = {"dust": 60.0, "steam": -20.0, "hearts": -30.0, "feathers": 130.0, "stars": 0.0, "confetti": 420.0}.get(kind, 620.0)
	var drag := 0.96 if kind in ["feathers", "confetti", "dust", "steam"] else 0.99
	for b: Array in bits:
		b[1] = b[1] * pow(drag, dt * 60.0) + Vector2(0, fall * dt)
		b[0] += b[1] * dt
		b[4] += b[5] * dt
	queue_redraw()

func _draw() -> void:
	ink.clear()
	var k := 1.0 - clock / life
	for b: Array in bits:
		var c := Color(b[2], minf(1.0, k * 2.0))
		var s: float = b[3]
		match kind:
			"dust", "steam": ink.draw_circle(b[0], s * (2.4 - k) * 1.2, Color(c, c.a * 0.55), true, -1, true)
			"confetti", "kottu", "feathers":
				ink.draw_set_transform(b[0], b[4], Vector2(1, 0.5 if kind != "feathers" else 0.32))
				ink.draw_rect(Rect2(-s, -s, s * 2, s * 2), c)
			"stars", "sparks":
				ink.draw_set_transform(b[0], b[4], Vector2.ONE * k)
				ink.draw_colored_polygon(PackedVector2Array([Vector2(0, -s * 1.7), Vector2(s * 0.4, -s * 0.4), Vector2(s * 1.7, 0), Vector2(s * 0.4, s * 0.4), Vector2(0, s * 1.7), Vector2(-s * 0.4, s * 0.4), Vector2(-s * 1.7, 0), Vector2(-s * 0.4, -s * 0.4)]), c)
			"hearts":
				ink.draw_circle(b[0] + Vector2(-s * 0.5, 0), s * 0.62, c, true, -1, true)
				ink.draw_circle(b[0] + Vector2(s * 0.5, 0), s * 0.62, c, true, -1, true)
				ink.draw_colored_polygon(PackedVector2Array([b[0] + Vector2(-s * 1.05, s * 0.25), b[0] + Vector2(s * 1.05, s * 0.25), b[0] + Vector2(0, s * 1.5)]), c)
			_: ink.draw_circle(b[0], s * 0.7, c, true, -1, true)
		ink.draw_set_transform(Vector2.ZERO)
	ink.emit(get_canvas_item())
