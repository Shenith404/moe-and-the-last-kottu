class_name Layer
extends Node2D
## One parallax layer. depth 0 = stuck to the camera (sky), 1 = the stage floor, above 1 = foreground.
var depth := 1.0
var painter: Callable
var animated := false
var clock := 0.0

func setup(d: float, p: Callable, moving := false) -> Layer:
	depth = d
	painter = p
	animated = moving
	return self

func _process(dt: float) -> void:
	clock += dt
	if animated: queue_redraw()

func follow(cam: Vector2) -> void:
	position = Vector2(cam.x * (1.0 - depth), cam.y * (1.0 - depth) * 0.6)

func _draw() -> void:
	painter.call(self)
