class_name Tri
extends RefCounted
## Collects smooth-edged flat shapes into ONE triangle list, so a whole body part or
## background layer costs a single draw call. Smooth edges come from a thin see-through rim.
const RIM := 1.1
static var _rings := {}
var pts := PackedVector2Array()
var cols := PackedColorArray()
var idx := PackedInt32Array()
var _at := Transform2D.IDENTITY

static func ring(n: int) -> PackedVector2Array:
	if not _rings.has(n):
		var r := PackedVector2Array()
		for i in n: r.append(Vector2.from_angle(TAU * i / n))
		_rings[n] = r
	return _rings[n]

func clear() -> void:
	pts.clear()
	cols.clear()
	idx.clear()
	_at = Transform2D.IDENTITY

func _colour(c: Color, n: int, rim: int) -> void:
	var a := PackedColorArray()
	a.resize(n)
	a.fill(c)
	cols.append_array(a)
	if rim > 0:
		a.resize(rim)
		a.fill(Color(c, 0.0))
		cols.append_array(a)

func ellipse(xf: Transform2D, r: Vector2, c: Color) -> void:
	var big := maxf(r.x, r.y) * maxf(xf.x.length(), xf.y.length())
	var n := clampi(int(6.0 + sqrt(big) * 3.0), 10, 64)
	var b := pts.size()
	var k := RIM / maxf(0.05, sqrt(absf(xf.determinant())))
	pts.append_array((xf * Transform2D(0, r, 0, Vector2.ZERO)) * ring(n))
	pts.append_array((xf * Transform2D(0, r + Vector2(k, k), 0, Vector2.ZERO)) * ring(n))
	_colour(c, n, n)
	for i in range(1, n - 1):
		idx.append(b); idx.append(b + i); idx.append(b + i + 1)
	_rim(b, n)

func _rim(b: int, n: int) -> void:
	for i in n:
		var j := (i + 1) % n
		idx.append(b + i); idx.append(b + j); idx.append(b + n + i)
		idx.append(b + j); idx.append(b + n + j); idx.append(b + n + i)

func polygon(p: PackedVector2Array, c: Color) -> void:
	var n := p.size()
	if n < 3: return
	var tr := Geometry2D.triangulate_polygon(p)
	if tr.is_empty(): return
	var b := pts.size()
	var side := -1.0 if Geometry2D.is_polygon_clockwise(p) else 1.0
	var outer := PackedVector2Array()
	for i in n:
		var d0 := (p[i] - p[i - 1]).normalized()
		var d1 := (p[(i + 1) % n] - p[i]).normalized()
		var m := (d0 + d1)
		m = m.normalized() if m.length_squared() > 0.01 else d0
		outer.append(p[i] + Vector2(m.y, -m.x) * side * RIM)
	pts.append_array(p)
	pts.append_array(outer)
	_colour(c, n, n)
	for i in tr: idx.append(b + i)
	_rim(b, n)

func stroke(p: PackedVector2Array, width: float, c: Color) -> void:
	if p.size() < 2 or width <= 0.0: return
	var h := width * 0.5
	for i in p.size() - 1:
		var d := p[i + 1] - p[i]
		if d.length_squared() < 0.0001: continue
		var s := Vector2(-d.y, d.x).normalized()
		var b := pts.size()
		pts.append_array([p[i] - s * h, p[i + 1] - s * h, p[i + 1] + s * h, p[i] + s * h, p[i] - s * (h + RIM), p[i + 1] - s * (h + RIM), p[i + 1] + s * (h + RIM), p[i] + s * (h + RIM)])
		_colour(c, 4, 4)
		for q: int in [0, 1, 2, 0, 2, 3, 0, 1, 5, 0, 5, 4, 3, 2, 6, 3, 6, 7]: idx.append(b + q)
	if width > 3.0:
		var closed := p[0].distance_squared_to(p[-1]) < 0.5
		for i in p.size():
			if i > 0 and i < p.size() - 1:
				if (p[i] - p[i - 1]).normalized().dot((p[i + 1] - p[i]).normalized()) > 0.985: continue
			elif closed and i == 0: continue
			ellipse(Transform2D(0, p[i]), Vector2(h, h), c)

func emit(item: RID) -> void:
	if not idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(item, idx, pts, cols)

# ---------- the same calls a CanvasItem has, used by the backgrounds ----------

func draw_set_transform(p: Vector2, r := 0.0, s := Vector2.ONE) -> void: _at = Transform2D(r, s, 0, p)
func draw_circle(p: Vector2, r: float, c: Color, _f := true, _w := -1.0, _a := true) -> void: ellipse(_at * Transform2D(0, p), Vector2(r, r), c)
func draw_line(a: Vector2, b: Vector2, c: Color, w := 1.0, _aa := true) -> void: stroke(_at * PackedVector2Array([a, b]), w, c)
func draw_colored_polygon(p: PackedVector2Array, c: Color) -> void: polygon(_at * p, c)
func draw_rect(r: Rect2, c: Color) -> void:
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([c, c, c, c]))
func draw_polygon(p: PackedVector2Array, c: PackedColorArray) -> void:
	var b := pts.size()
	pts.append_array(_at * p)
	cols.append_array(c)
	for i in range(1, p.size() - 1):
		idx.append(b); idx.append(b + i); idx.append(b + i + 1)
