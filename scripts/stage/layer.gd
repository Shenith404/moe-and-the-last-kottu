class_name Layer
extends Node2D
## One parallax layer. depth 0 = stuck to the camera (sky), 1 = the stage floor, above 1 = foreground.
## The picture is built once. Moving things are small children that only change position or angle.
var depth := 1.0
var ink := Tri.new()
var movers: Array = []      ## [node, kind, a, b, c]
var clock := 0.0

func setup(d: float, painter: Callable) -> Layer:
	depth = d
	painter.call(self)
	return self

func add(paint: Callable, at := Vector2.ZERO) -> Layer:
	var l := Layer.new()
	paint.call(l)
	l.position = at
	add_child(l)
	return l

## A child that swings like a lantern.
func swing(paint: Callable, at: Vector2, amount := 0.13, pace := 1.5) -> void:
	movers.append([add(paint, at), 0, amount, pace, at.x * 0.004])

## A child that slides sideways for ever and wraps round.
func slide(paint: Callable, at: Vector2, pace: float, span: float) -> void:
	movers.append([add(paint, at), 1, pace, span, at.x])

func _process(dt: float) -> void:
	if movers.is_empty(): return
	clock += dt
	for m: Array in movers:
		if m[1] == 0: m[0].rotation = sin(clock * m[3] + m[4]) * m[2]
		else: m[0].position.x = fposmod(m[4] - clock * m[2] + m[3] * 0.5, m[3]) - m[3] * 0.5

func follow(cam: Vector2) -> void:
	position = Vector2(cam.x * (1.0 - depth), cam.y * (1.0 - depth) * 0.6)

func _draw() -> void:
	ink.emit(get_canvas_item())
