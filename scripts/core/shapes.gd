class_name Shapes
extends RefCounted
## Collects flat shapes, then draws one shared outline behind all of them.
## This gives every character and prop the same "cut paper" look.

var xf := Transform2D.IDENTITY
var _items: Array = []

func clear() -> void:
	_items.clear()
	xf = Transform2D.IDENTITY

func _scale() -> float:
	return sqrt(absf(xf.determinant()))

func line(points: Array, width: float, color: Color, outlined := true) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in points:
		p.append(xf * q)
	_items.append([0, p, width * _scale(), color, outlined])

func circle(pos: Vector2, r: float, color: Color, outlined := true) -> void:
	ellipse(pos, Vector2(r, r), color, outlined)

func ellipse(pos: Vector2, r: Vector2, color: Color, outlined := true, tilt := 0.0) -> void:
	var pts: Array = []
	var n := clampi(int(maxf(r.x, r.y) * 0.8), 14, 48)
	for i in n:
		pts.append(pos + Vector2(cos(TAU * i / n) * r.x, sin(TAU * i / n) * r.y).rotated(tilt))
	poly(pts, color, outlined)

func rect(r: Rect2, color: Color, outlined := true, corner := 0.0) -> void:
	if corner <= 0.0:
		poly([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)], color, outlined)
		return
	var pts: Array = []
	var c := minf(corner, minf(r.size.x, r.size.y) * 0.5)
	var centres := [r.end - Vector2(c, c), Vector2(r.position.x + c, r.end.y - c), r.position + Vector2(c, c), Vector2(r.end.x - c, r.position.y + c)]
	for k in 4:
		for i in 6:
			pts.append(centres[k] + Vector2(c, 0).rotated(PI * 0.5 * (k + i / 5.0)))
	poly(pts, color, outlined)

func poly(points: Array, color: Color, outlined := true) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in points:
		p.append(xf * q)
	_items.append([1, p, 0.0, color, outlined])

func arc(pos: Vector2, r: float, from: float, to: float, width: float, color: Color, outlined := false) -> void:
	var pts: Array = []
	for i in 17:
		pts.append(pos + Vector2(r, 0).rotated(lerpf(from, to, i / 16.0)))
	line(pts, width, color, outlined)

func paint(ci: CanvasItem, outline := Color.TRANSPARENT, border := 0.0) -> void:
	if border > 0.0 and outline.a > 0.0:
		for it: Array in _items:
			if not it[4]:
				continue
			if it[0] == 0:
				_stroke(ci, it[1], it[2] + border * 2.0, outline)
			else:
				var ring: PackedVector2Array = it[1].duplicate()
				ring.append(ring[0])
				_stroke(ci, ring, border * 2.0, outline)
	for it: Array in _items:
		if it[0] == 0:
			_stroke(ci, it[1], it[2], it[3])
		else:
			_fill(ci, it[1], it[3])

static func _stroke(ci: CanvasItem, p: PackedVector2Array, w: float, c: Color) -> void:
	if p.size() < 2 or w <= 0.0:
		return
	if _has_sharp_corner(p):
		for i in p.size() - 1:
			ci.draw_line(p[i], p[i + 1], c, w, true)
	else:
		ci.draw_polyline(p, c, w, true)
	if w > 3.0:
		for q in p:
			ci.draw_circle(q, w * 0.5, c, true, -1.0, true)

static func _fill(ci: CanvasItem, p: PackedVector2Array, c: Color) -> void:
	if p.size() < 3 or Geometry2D.triangulate_polygon(p).is_empty():
		return
	ci.draw_colored_polygon(p, c)
	var ring := p.duplicate()
	ring.append(p[0])
	ci.draw_polyline(ring, c, 1.2, true)

## Joined lines grow long spikes at sharp corners, so those are drawn piece by piece.
static func _has_sharp_corner(p: PackedVector2Array) -> bool:
	for i in range(1, p.size() - 1):
		var a := p[i] - p[i - 1]
		var b := p[i + 1] - p[i]
		if a.dot(b) < 0.35 * a.length() * b.length():
			return true
	return false
