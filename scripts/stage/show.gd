class_name Show
extends Node2D
## The stage director. One Show plays one intro or one result.
## Every tween, sound and timer belongs to this node, so freeing it cancels all of them at once.
signal finished
signal subtitle(line: Dictionary, seconds: float)
signal subtitle_end
signal bang(effect: String)       ## a loud effect played: the comic word layer listens

const FLOOR := 40.0
var bg: Backdrop
var world: Node2D
var cam: Camera2D
var veil: ColorRect
var cast := {}
var queue: Array = []
var fast := 1.0                ## tests set this above 1 to play quicker
var _shake := 0.0
var _cam_base := Vector2(0, -230)
var _attach: Array = []
var _speaker: Actor

func _init() -> void:
	world = Node2D.new()
	add_child(world)
	cam = Camera2D.new()
	cam.position = _cam_base
	add_child(cam)
	var cl := CanvasLayer.new()
	cl.layer = 5
	add_child(cl)
	veil = ColorRect.new()
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.color = Color.TRANSPARENT
	cl.add_child(veil)

func _exit_tree() -> void:
	if _speaker != null: Sound.speaking = 0
	Engine.time_scale = 1.0
	Sound.speaking = 0

func _process(dt: float) -> void:
	_shake = move_toward(_shake, 0.0, dt * 42.0)
	var off := Vector2.ZERO
	if _shake > 0.0 and not Save.setting("reduced"):
		off = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	cam.position = _cam_base + off
	if bg: bg.follow(_cam_base)
	for a: Array in _attach:
		if is_instance_valid(a[0]) and is_instance_valid(a[1]):
			var who: Actor = a[1]
			a[0].global_position = (who.head_global() if a[2] == "head" else who.hand_global(a[2])) + a[3] * Vector2(who.facing, 1)
	if is_instance_valid(_speaker):
		_speaker.mouth_level = lerpf(_speaker.mouth_level, _level(), minf(1.0, dt * 22.0))

func _level() -> float:
	if _voice != null and is_instance_valid(_voice): return Sound.voice_level()
	return 0.35 + 0.35 * sin(Time.get_ticks_msec() * 0.022)

# ---------- running ----------

## Runs setup first, then the named routine, then reports that it is finished.
func run(setup: String, routine: String, line_ids: Array) -> void:
	queue = line_ids.duplicate()
	if has_method(setup): call(setup)
	if has_method("do_" + routine): routine = "do_" + routine
	if routine != "":
		if not has_method(routine): push_error("Missing routine: " + routine)
		else: await call(routine)
	while not queue.is_empty():
		await say()
	await w(0.35)
	finished.emit()

# ---------- set building ----------

func scenery(kind: String) -> void:
	if bg: bg.queue_free()
	bg = Backdrop.make(kind)
	add_child(bg)
	move_child(bg, 0)

## Smash cut: clears everyone and builds a new place.
func cut(kind: String, at := Vector2(0, -230), zoom := 1.2) -> void:
	for c in world.get_children(): c.queue_free()
	cast.clear()
	_attach.clear()
	scenery(kind)
	frame(at, zoom)

func a(who: String, x: float, anim := "idle", expr := "normal", face := 1.0, extra := "") -> Actor:
	var h: Actor
	match who:
		"honk": h = Goose.new()
		"cat", "parrot", "penguin", "spoonbot":
			h = Critter.new()
			h.kind = who
		_:
			h = Humanoid.new()
			h.who = who
			h.extra = extra
	h.position = Vector2(x, FLOOR)
	h.facing = face
	h.expression = expr
	h.set_anim(anim, true)
	world.add_child(h)
	if not cast.has(who): cast[who] = h
	return h

func person(x: float, colour: Color, anim := "idle", face := 1.0, extra := "", expr := "normal") -> Humanoid:
	var h: Humanoid = a("person", x, anim, expr, face, extra)
	h.coat = colour
	h.clock = randf() * 5.0
	h.background = true
	return h

func p(kind: String, x: float, y := FLOOR, size := 1.0, z := 0) -> Prop:
	var q := Prop.new()
	q.kind = kind
	q.position = Vector2(x, y)
	q.scale = Vector2(size, size)
	q.z_index = z
	world.add_child(q)
	return q

func hold(prop: Node2D, who: Actor, side := "r", off := Vector2.ZERO) -> void:
	drop(prop)
	_attach.append([prop, who, side, off])

func drop(prop: Node2D) -> void:
	_attach = _attach.filter(func(q: Array) -> bool: return q[0] != prop)

func fx(kind: String, at: Vector2, n := 18, power := 1.0) -> void:
	world.add_child(Fx.burst(kind, at, n, power))

func sfx(n: String, pitch := 1.0, db := 0.0) -> void:
	Sound.effect(n, self, pitch, db)
	if db > -9.0: bang.emit(n)

# ---------- time ----------

func w(s: float) -> void:
	var t := create_tween()
	t.tween_interval(maxf(s / fast, 0.001))
	await t.finished

func act(who: Actor, anim: String, expr := "") -> void:
	if not is_instance_valid(who): return
	who.set_anim(anim)
	if expr != "": who.expression = expr

## Moves a node. Wait for it with: await go(...).finished
func go(n: Node2D, to: Vector2, s: float, trans := Tween.TRANS_SINE, ease_type := Tween.EASE_IN_OUT) -> Tween:
	var t := create_tween()
	t.tween_property(n, "position", to, s / fast).set_trans(trans).set_ease(ease_type)
	return t

func walk(who: Actor, x: float, s: float, anim := "walk") -> void:
	who.facing = 1.0 if x >= who.position.x else -1.0
	who.set_anim(anim)
	await go(who, Vector2(x, who.position.y), s, Tween.TRANS_LINEAR).finished
	who.set_anim("idle")

## An arc through the air.
func hop(n: Node2D, to: Vector2, height: float, s: float) -> Tween:
	var from := n.position
	var id := n.get_instance_id()      # the thing may be removed while it is still in the air
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		var q := instance_from_id(id) as Node2D
		if q: q.position = from.lerp(to, k) - Vector2(0, sin(k * PI) * height), 0.0, 1.0, s / fast)
	return t

func to(n: Node, prop: String, value: Variant, s: float, trans := Tween.TRANS_SINE, ease_type := Tween.EASE_IN_OUT) -> Tween:
	var t := create_tween()
	t.tween_property(n, prop, value, s / fast).set_trans(trans).set_ease(ease_type)
	return t

## Squash and pop into view.
func pop(n: Node2D, s := 0.4) -> void:
	var full := n.scale
	n.scale = full * 0.01
	to(n, "scale", full, s, Tween.TRANS_BACK, Tween.EASE_OUT)

# ---------- camera ----------

func frame(at: Vector2, zoom := 1.2) -> void:
	_cam_base = at
	cam.position = at
	cam.zoom = Vector2(zoom, zoom)

func look(at: Vector2, zoom := 1.2, s := 0.7, trans := Tween.TRANS_CUBIC) -> Tween:
	var t := create_tween().set_parallel()
	t.tween_property(self, "_cam_base", at, s / fast).set_trans(trans).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(cam, "zoom", Vector2(zoom, zoom), s / fast).set_trans(trans).set_ease(Tween.EASE_IN_OUT)
	return t

func shake(power := 18.0) -> void:
	_shake = maxf(_shake, power)

func flash(c := Pal.CREAM, s := 0.35) -> void:
	if Save.setting("reduced"): return
	veil.color = Color(c, 0.8)
	create_tween().tween_property(veil, "color", Color(c, 0.0), s / fast)

func dark(alpha: float, s: float, c := Pal.INK) -> Tween:
	if veil.color.a <= 0.0: veil.color = Color(c, 0.0)
	var t := create_tween()
	t.tween_property(veil, "color", Color(c, alpha), s / fast)
	return t

func slow(k: float) -> void:
	Engine.time_scale = k

# ---------- voices ----------

func speaking() -> bool:
	return Sound.speaking > 0

var _voice: AudioStreamPlayer

## Speaks the next line. Without "await" the action carries on under the voice.
func say(tail := 0.12) -> void:
	if queue.is_empty(): return
	var line: Dictionary = Story.lines[queue.pop_front()]
	var stream := Sound.stream(line.audio_file)
	var words: int = line.text.split(" ").size()
	var secs := maxf(1.0, 0.5 + words * 0.3)
	if stream:
		secs = stream.get_length()
		_voice = AudioStreamPlayer.new()
		_voice.stream = stream
		_voice.bus = "Voice"
		_voice.pitch_scale = Story.voice_pitch(line.character)
		secs /= _voice.pitch_scale
		add_child(_voice)
		_voice.play()
	var who: Actor = cast.get(line.character) if is_instance_valid(cast.get(line.character)) else null
	if is_instance_valid(_speaker): _speaker.talking = false
	_speaker = who
	if who: who.talking = true
	Sound.speaking = 1
	var ticket := _voice
	subtitle.emit(line, secs)
	# Speech keeps its normal speed during slow motion.
	var talk := create_tween().set_ignore_time_scale(true)
	talk.tween_interval(maxf(secs / fast, 0.001))
	await talk.finished
	if _voice == ticket or stream == null:
		Sound.speaking = 0
		if is_instance_valid(who): who.talking = false
		_speaker = null
		subtitle_end.emit()
	if is_instance_valid(ticket) and stream: ticket.queue_free()
	await w(tail)
