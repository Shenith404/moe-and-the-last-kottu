class_name Shapes
extends RefCounted
## Collects flat shapes, then builds one shared outline behind all of them.
## This gives every character and prop the same "cut paper" look.

var xf := Transform2D.IDENTITY
var _items: Array = []
var edge := Tri.new()
var fill := Tri.new()

func clear() -> void:
	_items.clear()
	xf = Transform2D.IDENTITY

func line(points: Array, width: float, color: Color, outlined := true) -> void:
	_items.append([0, xf * PackedVector2Array(points), width * sqrt(absf(xf.determinant())), color, outlined])

func circle(pos: Vector2, r: float, color: Color, outlined := true) -> void:
	ellipse(pos, Vector2(r, r), color, outlined)

func ellipse(pos: Vector2, r: Vector2, color: Color, outlined := true, tilt := 0.0) -> void:
	_items.append([2, xf * Transform2D(tilt, pos), r.abs(), color, outlined])

func rect(r: Rect2, color: Color, outlined := true, corner := 0.0) -> void:
	if corner <= 0.0:
		poly([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)], color, outlined)
		return
	var pts: Array = []
	var c := minf(corner, minf(r.size.x, r.size.y) * 0.499)
	var centres := [r.end - Vector2(c, c), Vector2(r.position.x + c, r.end.y - c), r.position + Vector2(c, c), Vector2(r.end.x - c, r.position.y + c)]
	for k in 4:
		for i in 6:
			pts.append(centres[k] + Vector2(c, 0).rotated(PI * 0.5 * (k + i / 5.0)))
	poly(pts, color, outlined)

func poly(points: Array, color: Color, outlined := true) -> void:
	_items.append([1, xf * PackedVector2Array(points), 0.0, color, outlined])

func arc(pos: Vector2, r: float, from: float, to: float, width: float, color: Color, outlined := false) -> void:
	var pts: Array = []
	var n := clampi(int(r * absf(to - from) / 9.0), 12, 72)
	for i in n + 1:
		pts.append(pos + Vector2(r, 0).rotated(lerpf(from, to, float(i) / n)))
	line(pts, width, color, outlined)

func build(outline := Color.TRANSPARENT, border := 0.0) -> void:
	edge.clear()
	fill.clear()
	for it: Array in _items:
		var c: Color = it[3]
		var rim: bool = it[4] and border > 0.0 and outline.a > 0.0
		match it[0]:
			0:
				if rim: edge.stroke(it[1], it[2] + border * 2.0, outline)
				fill.stroke(it[1], it[2], c)
			1:
				if rim:
					for ring in Geometry2D.offset_polygon(it[1], border, Geometry2D.JOIN_ROUND):
						if not Geometry2D.is_polygon_clockwise(ring): edge.polygon(ring, outline)
				fill.polygon(it[1], c)
			2:
				if rim:
					var m: Transform2D = it[1]
					edge.ellipse(m, (it[2] as Vector2) + Vector2(border / maxf(m.x.length(), 0.05), border / maxf(m.y.length(), 0.05)), outline)
				fill.ellipse(it[1], it[2], c)

func paint(ci: CanvasItem, outline := Color.TRANSPARENT, border := 0.0) -> void:
	build(outline, border)
	edge.emit(ci.get_canvas_item())
	fill.emit(ci.get_canvas_item())
