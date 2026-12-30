class_name Actor
extends Node2D
## Shared base for every character: springs, blinking, talking mouth, expression.

var facing := 1.0
var expression := "normal"
var look := Vector2.ZERO        ## where the pupils point, -1..1
var talking := false
var mouth_level := 0.0          ## 0..1, set from the voice volume
var anim := "idle"
var speed := 1.0
var outline := Pal.CREAM
var border := 5.0
var grey := 0.0                 ## 0 = full colour, 1 = Baron grey
var clock := 0.0
var background := false         ## crowd members rest while they are off screen
var shapes := Shapes.new()
var _val := {}
var _vel := {}
var _blink := 2.0

func set_anim(a: String, snap := false) -> void:
	if anim != a:
		clock = 0.0
	anim = a
	if snap:
		var t := _targets()
		for k: String in t:
			_val[k] = t[k]
			_vel[k] = 0.0

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	clock += dt * speed
	if background and absf(get_global_transform_with_canvas().origin.x - get_viewport_rect().size.x * 0.5) > get_viewport_rect().size.x * 0.5 + 160.0: return
	_blink -= dt
	if _blink < -0.12:
		_blink = randf_range(1.6, 4.5)
	if not talking:
		mouth_level = move_toward(mouth_level, 0.0, dt * 8.0)
	var t := _targets()
	for k: String in t:
		_spring(k, t[k], dt)
	_tick(dt)

## A slightly bouncy spring. This is what gives poses overshoot and follow-through.
func _spring(k: String, target: float, dt: float, stiff := 260.0, damp := 20.0) -> void:
	if not _val.has(k):
		_val[k] = target
		_vel[k] = 0.0
		return
	for i in 2:
		var h := dt * 0.5
		_vel[k] += ((target - _val[k]) * stiff - _vel[k] * damp) * h
		_val[k] += _vel[k] * h

func v(k: String) -> float:
	return _val.get(k, 0.0)

func blinking() -> bool:
	return _blink < 0.0

func tint(c: Color) -> Color:
	if grey <= 0.0:
		return c
	var l := c.get_luminance()
	return c.lerp(Color(l, l, l * 1.03, c.a), grey)

func _targets() -> Dictionary:
	return {}

func _tick(_dt: float) -> void:
	pass

func hand_global(_side := "r") -> Vector2:
	return global_position

func head_global() -> Vector2:
	return global_position + Vector2(0, -200) * global_scale

## Big shared cartoon eyes.
func draw_eyes(c: Vector2, gap: float, r: Vector2, white := Pal.WHITE, pupil := Pal.INK, lid := Pal.INK) -> void:
	var e := expression
	var open := 1.0
	if e in ["bored", "tired"]: open = 0.5
	elif e == "sly": open = 0.62
	elif e in ["shock", "panic"]: open = 1.25
	for s: float in [-1.0, 1.0]:
		var p := c + Vector2(gap * s, 0)
		if e in ["dizzy", "squash"]:
			for k in 2:
				var d := Vector2(r.x, r.x).rotated(PI * 0.5 * k + clock * (3.0 if e == "dizzy" else 0.0))
				shapes.line([p - d * 0.8, p + d * 0.8], 5.0, white, false)
			continue
		if e in ["happy", "sing"]:
			shapes.arc(p + Vector2(0, r.y * 0.4), r.x, PI * 1.08, PI * 1.92, 6.0, white, false)
			continue
		if e == "sleep" or blinking():
			shapes.arc(p - Vector2(0, r.y * 0.2), r.x, PI * 0.1, PI * 0.9, 5.0, white, false)
			continue
		if e == "love":
			shapes.circle(p + Vector2(-r.x * 0.42, -4), r.x * 0.55, Pal.CHILLI, false)
			shapes.circle(p + Vector2(r.x * 0.42, -4), r.x * 0.55, Pal.CHILLI, false)
			shapes.poly([p + Vector2(-r.x * 0.95, 0), p + Vector2(r.x * 0.95, 0), p + Vector2(0, r.y)], Pal.CHILLI, false)
			continue
		shapes.ellipse(p, Vector2(r.x, r.y * minf(open, 1.25)), white, false)
		var pr := r.x * (0.32 if e in ["shock", "panic"] else 0.5)
		var room := Vector2(r.x - pr, r.y * minf(open, 1.0) - pr).max(Vector2.ZERO) * 0.85
		var q := p + look.limit_length(1.0) * room
		shapes.circle(q, pr, pupil, false)
		shapes.circle(q + Vector2(-pr * 0.3, -pr * 0.35), pr * 0.3, white, false)
		if e == "angry":
			shapes.poly([p + Vector2(-r.x * 1.2, -r.y * (1.25 if s < 0 else 0.5)), p + Vector2(r.x * 1.2, -r.y * (0.5 if s < 0 else 1.25)), p + Vector2(r.x * 1.2, -r.y * 1.4), p + Vector2(-r.x * 1.2, -r.y * 1.4)], lid, false)
		elif e in ["sad", "worried"]:
			shapes.poly([p + Vector2(-r.x * 1.2, -r.y * (0.5 if s < 0 else 1.3)), p + Vector2(r.x * 1.2, -r.y * (1.3 if s < 0 else 0.5)), p + Vector2(r.x * 1.2, -r.y * 1.4), p + Vector2(-r.x * 1.2, -r.y * 1.4)], lid, false)

func draw_mouth(c: Vector2, w: float, color := Pal.WHITE) -> void:
	if talking or mouth_level > 0.08:
		var h := 3.0 + mouth_level * w * 0.8
		shapes.ellipse(c, Vector2(w * (0.62 - mouth_level * 0.12), h), color, false)
		if h > 9.0:
			shapes.ellipse(c + Vector2(0, h * 0.42), Vector2(w * 0.32, h * 0.38), Pal.CHILLI, false)
		return
	match expression:
		"happy", "sing", "love", "sly":
			shapes.arc(c - Vector2(0, w * 0.35), w * 0.62, PI * 0.15, PI * 0.85, 4.5, color)
		"shock", "panic":
			shapes.ellipse(c, Vector2(w * 0.34, w * 0.5), color, false)
		"sad", "worried", "angry":
			shapes.arc(c + Vector2(0, w * 0.5), w * 0.55, PI * 1.2, PI * 1.8, 4.5, color)
		"dizzy", "squash":
			shapes.line([c + Vector2(-w * 0.5, 0), c + Vector2(-w * 0.17, -5), c + Vector2(w * 0.17, 5), c + Vector2(w * 0.5, 0)], 4.5, color, false)
		_:
			shapes.line([c + Vector2(-w * 0.35, 0), c + Vector2(w * 0.35, 0)], 4.5, color, false)
