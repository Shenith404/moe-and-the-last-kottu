class_name Humanoid
extends Actor
## One jointed rig used for every person. The "who" value picks body sizes and clothes.
## Angles are in degrees: 0 hangs straight down, positive swings forward.

const BODY := {
	"moe": {torso = 74.0, thigh = 46.0, shin = 48.0, arm = 40.0, fore = 42.0, head = 45.0, limb = 15.0},
	"clang": {torso = 118.0, thigh = 32.0, shin = 34.0, arm = 58.0, fore = 56.0, head = 47.0, limb = 21.0},
	"amma": {torso = 48.0, thigh = 22.0, shin = 22.0, arm = 28.0, fore = 28.0, head = 40.0, limb = 12.0},
	"mild": {torso = 142.0, thigh = 78.0, shin = 80.0, arm = 70.0, fore = 72.0, head = 34.0, limb = 12.0},
	"bland": {torso = 108.0, thigh = 48.0, shin = 50.0, arm = 50.0, fore = 50.0, head = 44.0, limb = 16.0},
	"person": {torso = 78.0, thigh = 46.0, shin = 46.0, arm = 42.0, fore = 42.0, head = 40.0, limb = 15.0},
	"granny": {torso = 56.0, thigh = 30.0, shin = 30.0, arm = 32.0, fore = 32.0, head = 38.0, limb = 13.0},
	"giant": {torso = 230.0, thigh = 80.0, shin = 80.0, arm = 120.0, fore = 115.0, head = 88.0, limb = 42.0},
}

@export var who := "moe"
static var plasters := 0      ## Moe collects sticking plasters on his hat as the fails add up
var coat := Pal.TEAL            ## clothes colour for ordinary people
var extra := ""                 ## goose, veil, apron, chef_small, beard, soup, wheels...
var round_belly := 0.0          ## Moe after too many helpings
var _scarf: Array[Vector2] = []
var _scarf_old: Array[Vector2] = []
var _j := {}

func _b(k: String) -> float:
	return BODY[who][k]

func _targets() -> Dictionary:
	var t := clock
	var p := {lean = 0.0, head = 0.0, la1 = -14.0, la2 = 16.0, ra1 = 14.0, ra2 = 18.0, ll1 = -8.0, ll2 = 0.0, rl1 = 8.0, rl2 = 0.0, lift = 0.0, spin = 0.0, sx = 1.0, sy = 1.0}
	match anim:
		"idle":
			var b := sin(t * 2.4)
			p.merge({sy = 1.0 + b * 0.012, la1 = -15.0 + b * 3, ra1 = 15.0 - b * 3, head = sin(t * 1.1) * 3.0}, true)
		"walk", "sneak", "waddle":
			var w := t * (9.0 if anim == "walk" else 5.0)
			var s := sin(w)
			p.merge({ll1 = s * 32, rl1 = -s * 32, ll2 = -maxf(0, cos(w)) * 48, rl2 = -maxf(0, -cos(w)) * 48, la1 = -s * 34, ra1 = s * 34, la2 = 24, ra2 = 24, lean = 5.0, lift = absf(cos(w)) * 5}, true)
			if anim == "sneak":
				p.merge({lean = 20.0 + s * 4, la1 = 62.0 + s * 14, la2 = 60.0, ra1 = 74.0 - s * 14, ra2 = 58.0, head = -12.0, ll1 = 18 + s * 40, rl1 = 18 - s * 40, ll2 = -40 - maxf(0, cos(w)) * 55, rl2 = -40 - maxf(0, -cos(w)) * 55}, true)
			elif anim == "waddle":
				p.merge({lean = s * 9, head = -s * 9, la1 = -52, ra1 = 52, la2 = -30, ra2 = 30}, true)
		"run", "panic":
			var w := t * 15.0
			var s := sin(w)
			p.merge({ll1 = 10 + s * 58, rl1 = 10 - s * 58, ll2 = -30 - maxf(0, cos(w)) * 75, rl2 = -30 - maxf(0, -cos(w)) * 75, la1 = -s * 62, ra1 = s * 62, la2 = 80, ra2 = 80, lean = 15.0, lift = absf(cos(w)) * 14}, true)
			if anim == "panic":
				p.merge({la1 = 196 + sin(t * 26) * 26, ra1 = 164 - sin(t * 26) * 26, la2 = 20, ra2 = -20, lean = -5.0, head = sin(t * 20) * 8}, true)
		"jump": p.merge({la1 = -130, ra1 = 130, la2 = -20, ra2 = 20, ll1 = -28, rl1 = 48, ll2 = -40, rl2 = -70, sy = 1.1, sx = 0.93}, true)
		"fall": p.merge({la1 = 205 + sin(t * 22) * 18, ra1 = 155 - sin(t * 22) * 18, ll1 = -34 + sin(t * 16) * 14, rl1 = 34 - sin(t * 16) * 14, ll2 = -30, rl2 = -30, sy = 1.08, sx = 0.94}, true)
		"celebrate":
			var h := absf(sin(t * 8.0))
			p.merge({la1 = -128 - h * 14, ra1 = 128 + h * 14, la2 = -24, ra2 = 24, lift = h * 34, ll1 = -14, rl1 = 14, ll2 = -h * 30, rl2 = -h * 30, sy = 0.94 + h * 0.12, sx = 1.05 - h * 0.09}, true)
		"think": p.merge({ra1 = 44, ra2 = 118, la1 = 26, la2 = 74, head = 10 + sin(t * 1.6) * 3, lean = -3}, true)
		"hide": p.merge({ll1 = 82, rl1 = 92, ll2 = -140, rl2 = -140, lean = 26, la1 = 100, ra1 = 108, la2 = 96, ra2 = 96, head = 16}, true)
		"squashed": p.merge({sy = 0.36, sx = 1.5, la1 = -84, ra1 = 84, ll1 = -34, rl1 = 34}, true)
		"dizzy": p.merge({lean = sin(t * 4.0) * 12, head = cos(t * 4.0) * 16, la1 = -24 + sin(t * 4) * 20, ra1 = 24 + sin(t * 4) * 20, ll1 = -12, rl1 = 12}, true)
		"point": p.merge({ra1 = 92, ra2 = 0, la1 = -40, la2 = 96, lean = 5}, true)
		"offer": p.merge({ra1 = 62, ra2 = 28, la1 = 54, la2 = 34, lean = 5}, true)
		"hold_up": p.merge({ra1 = 122 + sin(t * 3) * 3, ra2 = 34, la1 = -38, la2 = 92}, true)
		"hips": p.merge({la1 = -52, la2 = 98, ra1 = 52, ra2 = -98, lean = -4}, true)
		"shrug": p.merge({la1 = -44, la2 = -76, ra1 = 44, ra2 = 76, head = 10}, true)
		"shout": p.merge({la1 = 112, la2 = 84, ra1 = 104, ra2 = 92, lean = -9 + sin(t * 30) * 1.5, head = -8}, true)
		"sing": p.merge({la1 = -62 + sin(t * 4) * 16, la2 = -30, ra1 = 78 + sin(t * 4) * 16, ra2 = 30, lean = sin(t * 4) * 6, head = -9 + sin(t * 4) * 5}, true)
		"chop":
			var c := t * 13.0
			p.merge({la1 = 74 + sin(c) * 36, ra1 = 74 - sin(c) * 36, la2 = 34, ra2 = 34, lean = 8, sy = 1.0 + sin(c * 2) * 0.02}, true)
		"dance":
			var d := t * 7.5
			p.merge({la1 = -100 + sin(d) * 60, ra1 = 100 + sin(d) * 60, la2 = -44, ra2 = 44, lean = sin(d) * 13, head = -sin(d) * 13, lift = absf(cos(d)) * 14, ll1 = -16 + sin(d) * 18, rl1 = 16 + sin(d) * 18, ll2 = -18, rl2 = -18}, true)
		"robot":
			var k := floorf(t * 4.0)
			var a := 90.0 if fmod(k, 2.0) == 0.0 else -90.0
			p.merge({la1 = -90, la2 = a, ra1 = 90, ra2 = a, head = 14.0 * signf(a), lean = 5.0 * signf(a)}, true)
		"sit": p.merge({ll1 = 86, rl1 = 92, ll2 = -88, rl2 = -88, la1 = 32, ra1 = 38, la2 = 42, ra2 = 42}, true)
		"stiff": p.merge({la1 = -3, ra1 = 3, la2 = 0, ra2 = 0, ll1 = -3, rl1 = 3}, true)
		"flop": p.merge({spin = 90, la1 = -26, ra1 = 32, ll1 = -12, rl1 = 14}, true)
		"faint": p.merge({spin = -90, la1 = -2, ra1 = 2, ll1 = -2, rl1 = 2, la2 = 0, ra2 = 0}, true)
		"fly": p.merge({spin = 78, la1 = 172, ra1 = 186, la2 = 0, ra2 = 0, ll1 = -6 + sin(t * 18) * 9, rl1 = 6 - sin(t * 18) * 9}, true)
		"stomp": p.merge({rl1 = maxf(0, sin(t * 5)) * 52, rl2 = -maxf(0, sin(t * 5)) * 60, la1 = -40, ra1 = 40}, true)
		"write": p.merge({la1 = 54, la2 = 62, ra1 = 40 + sin(t * 20) * 4, ra2 = 84 + sin(t * 26) * 7, head = 13, lean = 5}, true)
		"surf": p.merge({la1 = -86 + sin(t * 5) * 12, ra1 = 88 + sin(t * 5) * 12, ll1 = -32, rl1 = 44, ll2 = -18, rl2 = -46, lean = 7 + sin(t * 5) * 5}, true)
	return p

func _dir(a: float) -> Vector2:
	return Vector2(sin(deg_to_rad(a)), cos(deg_to_rad(a)))

func _solve() -> void:
	var leg := {}
	var reach := 0.0
	for s in ["l", "r"]:
		var knee := _dir(v(s + "l1")) * _b("thigh")
		var foot := knee + _dir(v(s + "l1") + v(s + "l2")) * _b("shin")
		leg[s] = [knee, foot]
		reach = maxf(reach, maxf(foot.y, knee.y))
	var hip := Vector2(0, -reach - _b("limb") * 0.5)
	var up := Vector2(sin(deg_to_rad(v("lean"))), -cos(deg_to_rad(v("lean"))))
	var neck := hip + up * _b("torso")
	var ha := deg_to_rad(v("lean") * 0.6 + v("head"))
	_j = {hip = hip, neck = neck, up = up, ha = ha, head = neck + Vector2(sin(ha), -cos(ha)) * (_b("head") + 5.0)}
	var sh := neck - up * _b("torso") * 0.13
	_j.shoulder = sh
	for s in ["l", "r"]:
		_j[s + "knee"] = hip + leg[s][0]
		_j[s + "foot"] = hip + leg[s][1]
		var w := _shoulder_width() * (-1.0 if s == "l" else 1.0)
		var root := sh + Vector2(w, 0)
		var elbow := root + _dir(v(s + "a1") - v("lean") * 0.4) * _b("arm")
		_j[s + "sh"] = root
		_j[s + "elbow"] = elbow
		_j[s + "hand"] = elbow + _dir(v(s + "a1") + v(s + "a2")) * _b("fore")

func _shoulder_width() -> float:
	return {"clang": 74.0, "giant": 118.0, "bland": 34.0, "mild": 18.0}.get(who, 4.0)

func _body_xf() -> Transform2D:
	var pivot := Vector2(0, -(_b("thigh") + _b("shin")) - _b("torso") * 0.2)
	var spin := deg_to_rad(v("spin"))
	var drop := absf(sin(spin)) * (-pivot.y - _b("head") * 0.8)
	var m := Transform2D(0, Vector2(v("sx") * facing, v("sy")), 0, Vector2(0, -v("lift") + drop))
	return m * Transform2D(spin, pivot) * Transform2D(0, -pivot)

func hand_global(side := "r") -> Vector2:
	if _j.is_empty(): _solve()
	return global_transform * (_body_xf() * (_j[side + "hand"] as Vector2))

func head_global() -> Vector2:
	if _j.is_empty(): _solve()
	return global_transform * (_body_xf() * (_j.head as Vector2))

func _tick(dt: float) -> void:
	_solve()
	if who == "moe": _swing_scarf(dt)
	_refresh()

func _swing_scarf(dt: float) -> void:
	var m := global_transform * _body_xf()
	var root := m * (_j.neck as Vector2)
	var gs := global_scale.y
	if _scarf.is_empty() or _scarf[0].distance_to(root) > 260.0 * maxf(gs, 0.4):
		_scarf.clear()
		_scarf_old.clear()
		for i in 6:
			_scarf.append(root + Vector2(-facing * i * 13, i * 7) * gs)
			_scarf_old.append(_scarf[i])
	_scarf[0] = root
	for i in range(1, 6):
		var cur := _scarf[i]
		var wind := Vector2(-facing * (170.0 + sin(clock * 5.0 + i) * 130.0), 620.0 + cos(clock * 4.0 + i) * 160.0) * gs
		_scarf[i] = cur + (cur - _scarf_old[i]) * 0.9 + wind * dt * dt
		_scarf_old[i] = cur
	for i in range(1, 6):
		_scarf[i].y = minf(_scarf[i].y, maxf(global_position.y - 6.0 * gs, root.y))
	for pass_i in 5:
		for i in range(1, 6):
			var d := _scarf[i] - _scarf[i - 1]
			var len_i := 14.0 * gs
			if d.length() > 0.01:
				var fix := d - d.normalized() * len_i
				if i > 1:
					_scarf[i - 1] += fix * 0.5
					_scarf[i] -= fix * 0.5
				else:
					_scarf[i] -= fix

## Body parts, back to front. Each is built once and then only moved and turned.
const PARTS := ["scarf", "lup", "lfore", "lthigh", "lshin", "lfoot", "rthigh", "rshin", "rfoot", "torso", "skull", "face", "hat", "pom", "rup", "rfore"]
var _parts := {}
var _sig := 0
var _face_sig := 0

func _ready() -> void:
	var back := RenderingServer.canvas_item_create()
	var front := RenderingServer.canvas_item_create()
	for r: RID in [back, front]: RenderingServer.canvas_item_set_parent(r, get_canvas_item())
	RenderingServer.canvas_item_set_draw_index(back, 0)
	RenderingServer.canvas_item_set_draw_index(front, 1)
	_parts["_"] = [back, front]
	for i in PARTS.size():
		var pair: Array = []
		for r: RID in [back, front]:
			var it := RenderingServer.canvas_item_create()
			RenderingServer.canvas_item_set_parent(it, r)
			RenderingServer.canvas_item_set_draw_index(it, i)
			pair.append(it)
		_parts[PARTS[i]] = pair
	_solve()
	_refresh()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for k: String in _parts:
			for r: RID in _parts[k]: RenderingServer.free_rid(r)
		_parts.clear()

func _part(k: String, paint: Callable) -> void:
	shapes.clear()
	paint.call()
	shapes.build(tint(outline), border)
	var pair: Array = _parts[k]
	for i in 2:
		RenderingServer.canvas_item_clear(pair[i])
		(shapes.edge if i == 0 else shapes.fill).emit(pair[i])

func _place(k: String, m: Transform2D) -> void:
	for r: RID in _parts[k]: RenderingServer.canvas_item_set_transform(r, m)

## A frame at "at" whose downward axis points to "towards".
func _bone(at: Vector2, towards: Vector2) -> Transform2D:
	return Transform2D((towards - at).angle() - PI * 0.5, at)

func _refresh() -> void:
	if _parts.is_empty(): return
	var sig := hash([who, extra, coat, grey, round_belly, outline, border, plasters])
	var ink := tint(Pal.INK)
	var limb := _b("limb")
	if sig != _sig:
		_sig = sig
		_face_sig = 0
		for s: String in ["l", "r"]:
			_part(s + "up", _draw_up.bind(s, limb, ink))
			_part(s + "fore", _draw_fore.bind(s, limb, ink))
			_part(s + "thigh", func() -> void: shapes.line([Vector2.ZERO, Vector2(0, _b("thigh"))], limb, ink))
			_part(s + "shin", func() -> void: shapes.line([Vector2.ZERO, Vector2(0, _b("shin"))], limb, ink))
			_part(s + "foot", func() -> void: shapes.line([Vector2.ZERO, Vector2(limb * 0.95, 0)], limb * 1.05, ink))
		_part("torso", _torso.bind(limb, ink))
		for k: String in ["skull", "hat"]: _part(k, _head.bind(k, ink))
		if who == "moe": _part("pom", _draw_pom)
	var spin_eyes := int(clock * 20.0) if expression == "dizzy" else 0
	var fs := hash([expression, blinking(), talking, int(mouth_level * 7.0), Vector2i(look * 6.0), spin_eyes, grey])
	if fs != _face_sig:
		_face_sig = fs
		_part("face", _head.bind("face", ink))
	var m := _body_xf()
	_place("_", m)
	for s: String in ["l", "r"]:
		_place(s + "up", _bone(_j[s + "sh"], _j[s + "elbow"]))
		_place(s + "fore", _bone(_j[s + "elbow"], _j[s + "hand"]))
		_place(s + "thigh", _bone(_j.hip, _j[s + "knee"]))
		_place(s + "shin", _bone(_j[s + "knee"], _j[s + "foot"]))
		_place(s + "foot", Transform2D(0, _j[s + "foot"]))
	_place("torso", Transform2D(deg_to_rad(v("lean")), _j.hip))
	var h := Transform2D(_j.ha, _j.head)
	for k: String in ["skull", "face", "hat"]: _place(k, h)
	if who == "moe":
		_place("pom", h * Transform2D(0, Vector2(clampf(-v("lean") * 0.35 + _vel.get("lift", 0.0) * 0.03, -16, 16), 0)))
		if not _scarf.is_empty():
			_part("scarf", _draw_scarf)
			_place("scarf", (global_transform * m).affine_inverse() if absf((global_transform * m).determinant()) > 0.0001 else Transform2D.IDENTITY)

func _draw_scarf() -> void:
	var gs := absf(global_scale.y)
	var keep := border
	shapes.line(_scarf, 17.0 * gs, tint(Pal.CHILLI))
	border = keep

func _draw_pom() -> void:
	shapes.circle(Vector2(-2, -69), 17, tint(Pal.CREAM))
	shapes.circle(Vector2(3, -64), 9, tint(Pal.CREAM_DARK), false)

func _sleeve(s: String, c: Color) -> Color:
	var sleeve: Color = {"clang": Pal.CREAM, "mild": Color("37506b"), "bland": Color("77777f"), "amma": Pal.CHILLI, "person": coat, "granny": coat, "giant": Color("4f6fa0") if extra != "tophat" else Color("b8622a")}.get(who, c)
	return tint(sleeve.darkened(0.16) if s == "l" and who != "moe" else sleeve)

func _draw_up(s: String, w: float, c: Color) -> void:
	shapes.line([Vector2.ZERO, Vector2(0, _b("arm"))], w * (1.25 if who != "moe" else 1.0), _sleeve(s, c))

func _draw_fore(s: String, w: float, c: Color) -> void:
	var f := _b("fore")
	shapes.line([Vector2(0, f * 0.5), Vector2(0, f)], w, c)
	shapes.circle(Vector2(0, f), w * 0.72, c)
	shapes.line([Vector2.ZERO, Vector2(0, f * 0.5)], w * (1.25 if who != "moe" else 1.0), _sleeve(s, c))

func _side(at: Vector2, w: float) -> Array:
	var n := Vector2(1, 0)
	return [at - n * w, at + n * w]

func _torso(w: float, ink: Color) -> void:
	var hip := Vector2.ZERO
	var neck := Vector2(0, -_b("torso"))
	var up := Vector2(0, -1)
	match who:
		"moe":
			shapes.line([hip, neck], w * 1.15, ink)
			if round_belly > 0.0:
				shapes.circle(hip.lerp(neck, 0.4), 30 + 80 * round_belly, ink)
			shapes.line([neck + Vector2(-14, 4), neck + Vector2(14, 4)], 19, tint(Pal.CHILLI))
			shapes.line([neck + Vector2(-12, 9), neck + Vector2(12, 9)], 4, tint(Pal.CHILLI_DARK), false)
		"clang":
			var mid := hip.lerp(neck, 0.42)
			shapes.ellipse(mid, Vector2(96, 84), tint(Pal.CREAM))
			var a := _side(neck - up * 8, 66)
			var b := _side(mid, 92)
			shapes.poly([a[0], a[1], b[1], b[0]], tint(Pal.CREAM))
			shapes.poly([mid + Vector2(28, -60), mid + Vector2(84, -26), mid + Vector2(92, 12), mid + Vector2(72, 54), mid + Vector2(30, 74), mid + Vector2(56, 10)], tint(Pal.CREAM_DARK), false)
			for i in 3:
				shapes.circle(neck.lerp(hip, 0.28 + i * 0.2) + Vector2(-14, 0), 6, tint(Pal.CHILLI), false)
			shapes.line([neck + Vector2(-34, 8), neck + Vector2(34, 8)], 20, tint(Pal.CHILLI))
		"amma":
			var a := _side(neck, 18)
			var b := _side(hip - up * 20, 46)
			shapes.poly([a[0], a[1], b[1], b[0]], tint(Pal.CHILLI))
			shapes.poly([a[0], a[0] + (a[1] - a[0]) * 0.45, b[1], b[0].lerp(b[1], 0.62)], tint(Pal.LANTERN), false)
		"mild":
			var a := _side(neck, 24)
			var b := _side(hip - up * 84, 46)
			shapes.poly([a[0], a[1], b[1], b[0]], tint(Color("37506b")))
			shapes.poly([a[0].lerp(a[1], 0.62), a[1], b[1], b[0].lerp(b[1], 0.72)], tint(Color("29405a")), false)
			for i in 4: shapes.circle(neck.lerp(hip, 0.24 + i * 0.24) + Vector2(4, 0), 5, tint(Pal.BRASS), false)
		"bland":
			var a := _side(neck, 40)
			var b := _side(hip - up * 12, 34)
			shapes.poly([a[0], a[1], b[1], b[0]], Color("77777f"))
			shapes.poly([neck + Vector2(-14, 0), neck + Vector2(14, 0), neck.lerp(hip, 0.62)], Color("c9c9cc"), false)
			shapes.line([neck + Vector2(0, 8), neck.lerp(hip, 0.55)], 9, Color("55555c"), false)
		"giant":
			shapes.ellipse(hip.lerp(neck, 0.48), Vector2(150, 142), tint(Color("4f6fa0") if extra != "tophat" else Color("b8622a")), true)
			for i in 4: if extra != "tophat": shapes.arc(hip.lerp(neck, 0.48), 128 - i * 34.0, 0.4, 1.4, 10, tint(Color("3c5684")))
			if extra == "tophat":
				for i in 3: shapes.circle(hip.lerp(neck, 0.48) + Vector2(70, -70 + i * 60), 13, tint(Pal.CREAM), false)
		_:
			var a := _side(neck, 22)
			var b := _side(hip - up * 10, 28 if who == "person" else 40)
			shapes.poly([a[0], a[1], b[1], b[0]], tint(coat))
			shapes.poly([a[0].lerp(a[1], 0.62), a[1], b[1], b[0].lerp(b[1], 0.66)], tint(coat.darkened(0.18)), false)
	if extra == "apron":
		var a := _side(neck - up * 16, 22)
		var b := _side(hip - up * 26, 34)
		shapes.poly([a[0], a[1], b[1], b[0]], tint(Pal.CREAM))
	elif extra == "goose":
		shapes.ellipse(hip.lerp(neck, 0.4), Vector2(54, 48), tint(Pal.WHITE))
		shapes.poly([hip + Vector2(-44, -20), hip + Vector2(-86, -44), hip + Vector2(-40, -48)], tint(Pal.WHITE))

func _head(part: String, ink: Color) -> void:
	if part == "face" and expression == "back": return      # seen from behind
	var r := _b("head")
	var fur := Color("d8d2dc")
	match who:
		"moe":
			if part == "skull": shapes.circle(Vector2.ZERO, r, ink)
			if part == "face": draw_eyes(Vector2(9, 5), 16.5, Vector2(14.5, 18.5), tint(Pal.WHITE), ink, ink)
			if part == "face": draw_mouth(Vector2(10, 31), 17, tint(Pal.WHITE))
			if part == "hat" and extra == "goose":
				shapes.poly([Vector2(20, 14), Vector2(72, 22), Vector2(20, 32)], tint(Pal.LANTERN))
			if part == "hat" and extra == "beard":
				shapes.poly([Vector2(-22, 26), Vector2(40, 24), Vector2(26, 82), Vector2(8, 96), Vector2(-10, 74)], fur)
			if part == "hat": shapes.poly([Vector2(-r - 3, -9), Vector2(-r + 2, -31), Vector2(-24, -52), Vector2(4, -59), Vector2(30, -50), Vector2(r - 2, -30), Vector2(r + 3, -9)], tint(Pal.TEAL))
			if part == "hat": shapes.poly([Vector2(16, -56), Vector2(30, -50), Vector2(r - 2, -30), Vector2(r + 2, -14), Vector2(26, -14)], tint(Pal.TEAL_DARK), false)
			if part == "hat": shapes.line([Vector2(-r + 1, -13), Vector2(r - 1, -13)], 16, tint(Pal.TEAL_DARK))
			if part == "hat":
				var spots := [[Vector2(-16, -37), 0.6], [Vector2(12, -42), -0.5], [Vector2(-30, -22), -0.3], [Vector2(-2, -30), 1.2]]
				for i in mini(plasters, spots.size()):
					var c: Vector2 = spots[i][0]
					for turn: float in [spots[i][1], spots[i][1] + PI * 0.5]:
						var d := Vector2.from_angle(turn) * 9.0
						shapes.line([c - d, c + d], 7, tint(Color("f6d3b0")), false)
			if part == "hat" and extra == "veil":
				shapes.poly([Vector2(-20, -62), Vector2(-46, -20), Vector2(-84, 90), Vector2(-40, 70), Vector2(-30, 0)], Color(1, 1, 1, 0.8), false)
		"clang", "smallchef":
			if part == "skull": shapes.circle(Vector2.ZERO, r, ink)
			if part == "face": draw_eyes(Vector2(9, -2), 17, Vector2(13, 14), Pal.WHITE, ink, ink)
			if part == "face": draw_mouth(Vector2(10, 30), 28 if talking else 20)
			if part == "hat": shapes.poly([Vector2(8, 10), Vector2(38, 6), Vector2(62, 18), Vector2(36, 24), Vector2(8, 18), Vector2(-20, 24), Vector2(-44, 18), Vector2(-22, 6)], tint(Pal.WOOD_DARK), false)
			if part == "hat" and extra != "hatless": shapes.poly([Vector2(-36, -32), Vector2(-44, -92), Vector2(-20, -132), Vector2(8, -152), Vector2(52, -160), Vector2(66, -138), Vector2(40, -104), Vector2(38, -32)], tint(Pal.WHITE))
			if part == "hat" and extra != "hatless": shapes.poly([Vector2(14, -34), Vector2(24, -100), Vector2(54, -150), Vector2(66, -138), Vector2(40, -104), Vector2(38, -32)], tint(Pal.CREAM_DARK), false)
			if part == "hat" and extra != "hatless": shapes.line([Vector2(-38, -34), Vector2(38, -34)], 17, tint(Pal.CHILLI))
		"amma", "granny":
			if part == "skull": shapes.circle(Vector2.ZERO, r, ink)
			if part == "skull": shapes.circle(Vector2(-r * 0.7, -r * 0.65), 23, tint(fur))
			if part == "skull": shapes.poly([Vector2(-r, 2), Vector2(-r * 0.86, -r * 0.7), Vector2(0, -r - 6), Vector2(r * 0.8, -r * 0.66), Vector2(r * 0.4, -r * 0.5), Vector2(-r * 0.4, -r * 0.4)], tint(fur))
			if part == "face": draw_eyes(Vector2(9, 3), 17, Vector2(11, 12), Pal.WHITE, ink, ink)
			if part == "face":
				for s: float in [-1.0, 1.0]: shapes.arc(Vector2(9 + 17 * s, 3), 17, 0, TAU, 4.5, tint(Pal.BRASS))
			if part == "face": draw_mouth(Vector2(9, 28), 13)
		"mild":
			if part == "skull": shapes.ellipse(Vector2(0, 0), Vector2(r * 0.86, r * 1.3), ink)
			if part == "face": draw_eyes(Vector2(7, -2), 12, Vector2(10, 11), Pal.WHITE, ink, ink)
			if part == "face": draw_mouth(Vector2(8, 26), 13)
			if part == "hat": shapes.rect(Rect2(-32, -62, 64, 28), tint(Color("37506b")), true, 6)
			if part == "hat": shapes.line([Vector2(-30, -35), Vector2(48, -35)], 9, tint(Pal.INK))
			if part == "hat": shapes.circle(Vector2(6, -49), 7, tint(Pal.BRASS), false)
		"bland":
			if part == "skull": shapes.circle(Vector2.ZERO, r, ink)
			var hair := Color("b4b4ba").lerp(Pal.LANTERN, 1.0 - grey if extra == "joy" else 0.0)
			if part == "hat": shapes.poly([Vector2(-r - 3, 6), Vector2(-r, -24), Vector2(-20, -r - 6), Vector2(16, -r - 6), Vector2(r, -22), Vector2(12, -26), Vector2(-24, -18)], hair)
			if part == "face": draw_eyes(Vector2(8, -2), 16, Vector2(12, 13), Color("dedee2"), ink, ink)
			if part == "face": draw_mouth(Vector2(9, 34), 14, Color("dedee2"))
			if part == "hat": shapes.poly([Vector2(9, 11), Vector2(38, 14), Vector2(48, 30), Vector2(26, 26), Vector2(9, 21), Vector2(-8, 26), Vector2(-30, 30), Vector2(-20, 14)], hair)
		"giant":
			if part == "skull": shapes.circle(Vector2.ZERO, r, ink)
			if part == "face": draw_eyes(Vector2(16, 0), 32, Vector2(23, 26), Pal.WHITE, ink, ink)
			if part == "face": draw_mouth(Vector2(18, 54), 38)
			if part == "hat" and extra == "tophat":
				shapes.rect(Rect2(-54, -190, 108, 116), tint(Pal.INK))
				shapes.line([Vector2(-92, -72), Vector2(92, -72)], 20, tint(Pal.INK))
				shapes.line([Vector2(-50, -92), Vector2(50, -92)], 18, tint(Pal.CHILLI), false)
			elif part == "hat": shapes.poly([Vector2(-r - 4, -20), Vector2(-60, -76), Vector2(-90, -150), Vector2(-150, -96), Vector2(-120, -170), Vector2(-40, -164), Vector2(60, -76), Vector2(r + 4, -20)], tint(Pal.CHILLI))
			if part == "hat" and extra != "tophat": shapes.circle(Vector2(-150, -92), 24, tint(Pal.CREAM))
		_:
			if part == "skull": shapes.circle(Vector2.ZERO, r, ink)
			if part == "face": draw_eyes(Vector2(8, 0), 14, Vector2(11, 14), Pal.WHITE, ink, ink)
			if part == "face": draw_mouth(Vector2(9, 24), 14)
			if part == "hat" and extra == "cap":
				shapes.poly([Vector2(-r - 2, -10), Vector2(-28, -44), Vector2(20, -46), Vector2(r, -12), Vector2(r + 24, -8)], tint(coat.lightened(0.2)))
			elif part == "hat" and extra == "bun":
				shapes.circle(Vector2(-16, -r - 8), 18, tint(Pal.WOOD_DARK))
				shapes.poly([Vector2(-r - 2, -4), Vector2(-28, -36), Vector2(14, -44), Vector2(r, -14)], tint(Pal.WOOD_DARK))
			elif part == "hat" and extra == "tophat":
				shapes.rect(Rect2(-26, -92, 52, 60), tint(Pal.INK))
				shapes.line([Vector2(-44, -34), Vector2(44, -34)], 10, tint(Pal.INK))
				shapes.line([Vector2(-24, -44), Vector2(24, -44)], 9, tint(Pal.CHILLI), false)
