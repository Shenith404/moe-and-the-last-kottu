class_name Chaos
extends Node2D
## Extra silliness on top of the picture: comic words on every bang, cat judges with score cards
## after a result, and animals that wander past while the player is choosing.
const WORDS := {
	"bonk": "BONK!", "boom": "BOOM!", "crash": "CRASH!", "splat": "SPLAT!", "thud": "THUD!", "honk_big": "HONK!!",
	"sneeze": "ACHOO!", "thunder": "KRAKOOM!", "crunch": "CRUNCH!", "bark": "WOOF?", "boing": "BOING!", "gulp": "GULP!",
	"toot": "TOOT!", "train_horn": "HOOOOT!", "stamp": "STAMP!", "ring": "RING!", "rattle": "RATTLE!", "pop": "POP!",
	"zip": "ZIP!", "honk": "HONK!", "meow": "MEOW!", "squeak": "SQUEAK!", "win": "YES!", "bawk": "BAWK!", "robot": "BEEP!",
}
const QUIET := ["pop", "zip", "honk", "meow", "squeak"]      ## small sounds get a word only now and then
const TONES := [Color("ffd27a"), Color("ff9f3f"), Color("1fb8a6"), Color("fff0d2"), Color("f08a8a")]
const SIGNS := ["PICK ONE", "TODAY, PLEASE", "HONK", "NOT THAT ONE", "I AM NOT HELPING", "TRY NUMBER 2", "NO PRESSURE", "I SAW NOTHING"]
const BANNERS := ["CLASSIC MOE", "I SAW THAT", "HE DOES THIS A LOT", "DO NOT TRY THIS", "OH NO", "BOLD CHOICE", "THIS IS FINE", "HONK IF YOU LOVE KOTTU", "MISSING: ONE PLAN", "WHO LET HIM IN?", "10/10 WOULD WATCH AGAIN"]
const LOW := ["0", "1", "-3", "0.5", "NO", "2", "FISH", "?", "OOF", "1/10", "WHY", "0.1"]
const HIGH := ["10", "10", "11", "9.9", "YES", "FISH!"]
const COATS := [Color("ff9f3f"), Color("8b8b91"), Color("d9a441"), Color("5b86c4")]

var idle_on := false
var always_goose := false     ## tests switch this on
var _idle := 0.0
var _last_word := -10.0
var _judges: Array[Node2D] = []
var _visitor: Node2D

## A comic word with a spiky burst behind it.
class Burst extends Node2D:
	var text := ""
	var tone := Color("ffd27a")
	func _draw() -> void:
		var font := UiKit.bold()
		var size := 96
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var rx := w * 0.5 + 70.0
		var ry := 105.0
		var pts := PackedVector2Array()
		var n := 18
		for i in n * 2:
			var a := TAU * i / (n * 2)
			var k := 1.0 if i % 2 == 0 else 0.72
			pts.append(Vector2(cos(a) * rx * k, sin(a) * ry * k))
		var edge := PackedVector2Array()
		for q in pts: edge.append(q * 1.09)
		draw_colored_polygon(edge, Pal.INK)
		draw_colored_polygon(pts, tone)
		var at := Vector2(-w * 0.5, size * 0.34)
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 16, Pal.CREAM)
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Pal.INK)

## A hand-held card with big writing: scores and signs.
class Card extends Node2D:
	var text := ""
	var size := 58
	func _draw() -> void:
		var font := UiKit.bold()
		var w := maxf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 44.0, size * 2.0)
		var h := size * 1.6
		draw_rect(Rect2(-w * 0.5 - 7, -h * 0.5 - 7, w + 14, h + 14), Pal.INK)
		draw_rect(Rect2(-w * 0.5, -h * 0.5, w, h), Pal.CREAM)
		var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(font, Vector2(-tw * 0.5, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Pal.INK)

const JUNK := ["fish", "bread", "key", "chilli", "plate", "umbrella", "megaphone", "rocket"]
## Things fly out of a big bang.
func junk(at: Vector2) -> void:
	if Save.setting("reduced"): return
	for i in 7:
		var q := Prop.new()
		q.kind = JUNK[randi() % JUNK.size()]
		q.position = at
		q.scale = Vector2.ONE * randf_range(0.5, 0.85)
		add_child(q)
		move_child(q, 0)
		var dir := Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(450.0, 950.0)
		var t := q.create_tween().set_parallel()
		t.tween_property(q, "rotation", randf_range(-9.0, 9.0), 1.1)
		t.tween_method(func(k: float) -> void: q.position = at + dir * k + Vector2(0, 950.0 * k * k), 0.0, 1.0, 1.1)
		t.chain().tween_callback(q.queue_free)

## The player clicked on somebody while choosing.
var _pokes := 0
func poke(who: Actor, show: Show) -> void:
	_pokes += 1
	if not who.has_meta("base"): who.set_meta("base", [who.scale, who.expression])
	var base: Vector2 = who.get_meta("base")[0]
	var noise := "squeak"
	if who is Goose: noise = "honk"
	elif who is Critter: noise = {"cat": "meow", "parrot": "bawk", "spoonbot": "robot"}.get(who.kind, "squeak")
	elif _pokes % 3 == 0: noise = "boing"
	Sound.effect(noise, show, randf_range(0.85, 1.35), -3.0)
	_last_word = -10.0
	word(noise)
	who.expression = ["shock", "happy", "dizzy", "worried"][_pokes % 4]
	who.scale = base * Vector2(1.22, 0.78)
	var t := show.create_tween()
	t.tween_property(who, "scale", base, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if _pokes % 5 == 0 and who is Humanoid:
		var spin := show.create_tween()
		spin.tween_property(who, "rotation", TAU * who.facing, 0.5)
		spin.tween_callback(func() -> void: who.rotation = 0.0)
	t.tween_callback(func() -> void: who.expression = who.get_meta("base")[1])

func _size() -> Vector2:
	return get_viewport_rect().size

func word(effect: String) -> void:
	if not WORDS.has(effect): return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_word < (2.5 if effect in QUIET else 0.55): return
	_last_word = now
	var s := _size()
	var b := Burst.new()
	b.text = WORDS[effect]
	b.tone = TONES[randi() % TONES.size()]
	b.position = Vector2(randf_range(0.2, 0.8) * s.x, randf_range(0.14, 0.4) * s.y)
	b.rotation = randf_range(-0.2, 0.2)
	b.scale = Vector2.ONE * 0.2
	add_child(b)
	if effect in ["boom", "crash", "thunder", "honk_big"]: junk(b.position)
	var t := b.create_tween()
	t.tween_property(b, "scale", Vector2.ONE * randf_range(0.85, 1.1), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(b, "rotation", -b.rotation * 0.5, 0.5)
	t.tween_property(b, "modulate:a", 0.0, 0.18)
	t.tween_callback(b.queue_free)

## Four cats pop up at the sides and hold up their scores.
func judges(win: bool) -> void:
	clear_judges()
	var s := _size()
	var xs := [120.0, 345.0, s.x - 345.0, s.x - 120.0]
	for i in 4:
		var j := Node2D.new()
		var cat := Critter.new()
		cat.kind = "cat"
		cat.coat = COATS[i]
		cat.prop_hat = ["glasses", "", "cap", ""][i]
		cat.facing = 1.0 if i < 2 else -1.0
		cat.expression = "happy" if win else ["bored", "angry", "tired", "sly"][i]
		cat.set_anim("hold_up", true)
		j.add_child(cat)
		var card := Card.new()
		card.text = (HIGH if win else LOW)[randi() % (HIGH.size() if win else LOW.size())]
		card.position = Vector2(0, -222)
		j.add_child(card)
		j.scale = Vector2.ONE * 1.25
		j.position = Vector2(xs[i], s.y + 420.0)
		add_child(j)
		_judges.append(j)
		var t := j.create_tween()
		t.tween_interval(0.35 + i * 0.2)
		t.tween_callback(Sound.effect.bind("judge", j, 1.0 + i * 0.12, -4.0))
		t.tween_property(j, "position:y", s.y - 14.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# a big word slams down above the panel
	var b := Burst.new()
	b.text = ["KOTTU!", "YUM!", "HOORAY!"][randi() % 3] if win else ["NOPE!", "OOPS!", "AIYO!", "OUCH!", "WHOOPS!", "FAIL!", "OH NO!"][randi() % 7]
	b.tone = Pal.TEAL if win else Color("f08a8a")
	b.position = Vector2(s.x * 0.5, s.y * 0.15)
	b.rotation = randf_range(-0.12, 0.12)
	b.scale = Vector2.ONE * 4.0
	b.modulate.a = 0.0
	add_child(b)
	_judges.append(b)
	var slam := b.create_tween()
	slam.tween_interval(0.12)
	slam.tween_property(b, "modulate:a", 1.0, 0.01)
	slam.tween_property(b, "scale", Vector2.ONE * 1.25, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	slam.tween_callback(Sound.effect.bind("stamp", b, 0.8, -2.0))
	slam.tween_property(b, "scale", Vector2.ONE * 1.15, 0.1)
	# now and then a very large goose leans in to share its opinion
	if not win and (always_goose or randi() % 4 == 0):
		var g := Goose.new()
		g.set_anim("stare", true)
		g.scale = Vector2.ONE * 2.6
		g.position = Vector2(-620.0, s.y * 0.62)
		add_child(g)
		move_child(g, 0)
		_judges.append(g)
		var lean := g.create_tween()
		lean.tween_interval(1.3)
		lean.tween_property(g, "position:x", -70.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		lean.tween_callback(func() -> void:
			g.set_anim("honk")
			Sound.effect("honk_big", g, 0.9, -2.0)
			_last_word = -10.0
			word("honk_big"))
		lean.tween_interval(1.4)
		lean.tween_callback(g.set_anim.bind("stare"))
		lean.tween_property(g, "position:x", -700.0, 0.5)

func clear_judges() -> void:
	for j in _judges:
		if is_instance_valid(j): j.queue_free()
	_judges.clear()

var _banner_in := -1.0

func on_state(state: int) -> void:
	idle_on = state == 2          # Main.CHOOSE
	_idle = 3.5
	_banner_in = randf_range(2.5, 7.0) if state == 3 and randf() < 0.6 else -1.0     # Main.RESULT: a parrot may fly a banner past
	if state != 4: clear_judges() # Main.PANEL
	if state in [0, 4] and is_instance_valid(_visitor):
		_visitor.queue_free()
		_visitor = null

func _process(dt: float) -> void:
	if _banner_in > 0.0:
		_banner_in -= dt
		if _banner_in <= 0.0: visitor(3)
	if not idle_on: return
	_idle -= dt
	if _idle <= 0.0:
		_idle = randf_range(6.5, 9.5)
		visitor()

## Somebody walks, runs or flies past while the player is thinking.
func visitor(kind := -1) -> void:
	if is_instance_valid(_visitor): return
	var s := _size()
	var dir := 1.0 if randf() < 0.5 else -1.0
	if kind < 0: kind = randi() % 3
	var v := Node2D.new()
	v.position = Vector2(-5000, 0)
	add_child(v)                    # in the tree first, so its sounds can play
	_visitor = v
	var secs := 5.5
	var y := s.y * 0.615
	match kind:
		0:
			var g := Goose.new()
			g.facing = dir
			g.set_anim("walk", true)
			v.add_child(g)
			var note := Card.new()
			note.text = SIGNS[randi() % SIGNS.size()]
			note.size = 40
			note.position = Vector2(0, -292)
			note.z_index = 1
			v.add_child(note)
			var stick := ColorRect.new()
			stick.color = Pal.WOOD_DARK
			stick.size = Vector2(8, 70)
			stick.position = Vector2(-4, -262)
			v.add_child(stick)
			var honk := v.create_tween()
			honk.tween_interval(2.6)
			honk.tween_callback(Sound.effect.bind("honk", v, 1.1, -8.0))
		1:
			var p := Critter.new()
			p.kind = "penguin"
			p.facing = dir
			p.set_anim("run", true)
			v.add_child(p)
			secs = 2.0
			Sound.effect("whoosh", v, 1.3, -8.0)
		2:
			var p := Critter.new()
			p.kind = "parrot"
			p.facing = dir
			p.set_anim("flap", true)
			v.add_child(p)
			secs = 3.2
			y = s.y * 0.3
			Sound.effect("bawk", v, 1.0, -8.0)
		3:
			var p := Critter.new()
			p.kind = "parrot"
			p.facing = dir
			p.set_anim("flap", true)
			v.add_child(p)
			var flag := Card.new()
			flag.text = BANNERS[randi() % BANNERS.size()]
			flag.size = 38
			flag.position = Vector2(-dir * 330.0, -70)
			v.add_child(flag)
			var rope := Line2D.new()
			rope.points = PackedVector2Array([Vector2(-dir * 20.0, -70), Vector2(-dir * 230.0, -70)])
			rope.width = 5
			rope.default_color = Pal.INK
			rope.z_index = -1
			v.add_child(rope)
			secs = 5.0
			y = s.y * 0.19
			Sound.effect("bawk", v, 1.0, -10.0)
	v.position = Vector2(-700.0 if dir > 0 else s.x + 700.0, y)
	var t := v.create_tween()
	t.tween_property(v, "position:x", s.x + 700.0 if dir > 0 else -700.0, secs)
	t.tween_callback(v.queue_free)
