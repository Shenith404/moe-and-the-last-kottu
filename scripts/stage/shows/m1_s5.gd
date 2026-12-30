extends Show
## 1.5 The kitchen
var moe: Actor
var clang: Actor
var blades: Prop

func set_stage() -> void:
	scenery("kitchen")
	var t := p("big_table", 270, FLOOR, 0.8, 2)
	t.colour = Pal.STEEL
	p("pot", 420, -92, 0.8, 3).colour = Color("3f6fb5")
	p("dough", 90, -84, 0.7, 3)
	clang = a("clang", 270, "chop", "angry", -1)
	blades = p("blades", 200, -160, 0.62, 4)
	hold(blades, clang, "r", Vector2(0, -20))
	moe = a("moe", -330, "idle", "worried")
	frame(Vector2(0, -190), 1.3)

func intro() -> void:
	frame(Vector2(260, -210), 2.0)
	sfx("chop")
	fx("steam", Vector2(400, -120), 14)
	await w(0.5)
	sfx("chop", 1.1)
	await w(0.4)
	act(clang, "shout", "angry")
	shake(12)
	await say()
	look(Vector2(320, -180), 2.0, 0.4)
	clang.expression = "shock"
	await say()
	look(Vector2(-200, -170), 1.8, 0.5)
	act(moe, "think", "worried")
	await say()

func rhythm() -> void:
	var one := p("spoon", 0, 0, 0.8, 5)
	var two := p("spoon", 0, 0, 0.8, 5)
	one.rotation = -1.2
	two.rotation = -1.2
	hold(one, moe, "r", Vector2(10, -20))
	hold(two, moe, "l", Vector2(10, -20))
	act(clang, "chop", "angry")
	sfx("chop")
	await w(0.5)
	act(moe, "chop", "happy")
	sfx("chop", 1.2)
	await w(0.5)
	sfx("chop")
	clang.expression = "shock"
	await w(0.35)
	act(clang, "shout", "happy")
	shake(10)
	await say()
	dark(0.45, 0.3, Pal.PLUM)
	look(Vector2(0, -200), 1.15, 0.6)
	for x: float in [-330.0, 0.0, 330.0]: p("spot", x, FLOOR, 1.1, -1)
	var pots: Array = []
	for i in 5:
		var q := p("pot", -520 + i * 260, -385, 0.75, -1)
		q.colour = [Pal.CHILLI, Pal.TEAL, Pal.LANTERN, Color("3f6fb5"), Pal.BRASS][i]
		pop(q)
		pots.append(q)
	_beat(pots, 16)
	dark(0.0, 0.8)
	act(moe, "dance", "sing")
	act(clang, "dance", "sing")
	await walk_dance(moe, -90, 0.7)
	await say()
	look(Vector2(30, -190), 1.4, 0.5)
	await say()
	act(moe, "celebrate", "happy")
	act(clang, "celebrate", "happy")
	sfx("tada")
	fx("confetti", Vector2(-200, -420), 40, 1.2)
	fx("confetti", Vector2(300, -420), 40, 1.2)
	shake(14)
	await w(0.6)
	await say()

func walk_dance(who: Actor, x: float, s: float) -> void:
	await go(who, Vector2(x, FLOOR), s).finished

func _beat(pots: Array, n: int) -> void:
	for i in n:
		sfx("chop", [1.0, 1.15, 0.9, 1.25][i % 4], -5)
		for k in pots.size():
			if (k + i) % 2 == 0 and is_instance_valid(pots[k]): hop(pots[k], pots[k].position, 46, 0.36)
		if i % 4 == 3: fx("stars", Vector2(randf_range(-400, 400), -330), 7)
		await w(0.42)

func chilli() -> void:
	var c := p("chilli", 0, 0, 0.55, 5)
	hold(c, moe, "r", Vector2(10, -20))
	act(moe, "offer", "sly")
	await say()
	act(moe, "point", "sly")
	c.queue_free()
	sfx("whoosh")
	fx("chilli", Vector2(-190, -170), 40, 0.7)
	await w(0.7)
	act(moe, "stiff", "worried")
	fx("chilli", Vector2(-330, -230), 26, 0.45)
	look(Vector2(-300, -210), 2.5, 0.8)
	await w(0.7)
	act(moe, "shout", "squash")
	say()
	await w(speech_part(0.62))
	sfx("sneeze")
	await w(0.25)
	act(moe, "jump", "squash")
	look(Vector2(0, -380), 0.95, 0.25)
	shake(44)
	flash()
	sfx("boom")
	fx("chilli", Vector2(-250, -180), 80, 2.0)
	act(clang, "fall", "shock")
	var roof := p("big_roof", 0, -640, 1.5, 6)
	go(roof, Vector2(300, -2600), 1.6, Tween.TRANS_QUAD, Tween.EASE_IN)
	to(roof, "rotation", 1.6, 1.6)
	cut_top()
	await w(1.1)
	while speaking(): await w(0.05)
	act(moe, "stiff", "shock")
	act(clang, "hips", "sad")
	clang.look = Vector2(0, -1)
	moe.look = Vector2(0, -1)
	await say()
	await say()

## After the roof has gone, stars show above the kitchen wall.
func cut_top() -> void:
	var sky := Backdrop.make("sky")
	sky.z_index = 1
	sky.position = Vector2(0, -1120)
	world.add_child(sky)
	world.move_child(sky, 0)
	for l in sky.layers: l.z_index = -8
	sky.scale = Vector2(1, 0.42)

func speech_part(k: float) -> float:
	return k * 2.4

func dough() -> void:
	walk(moe, 60, 0.9, "sneak")
	await w(0.9)
	moe.visible = false
	var d := p("dough", 60, -100, 1.5, 6)
	pop(d)
	sfx("splat")
	await say()
	act(clang, "shout", "happy")
	await w(0.2)
	act(clang, "chop", "happy")
	for i in 5:
		sfx("splat", 0.9 + i * 0.1)
		shake(12)
		d.scale = Vector2(1.5 + i * 0.28, 1.5 - i * 0.24)
		await w(0.2)
	d.queue_free()
	var r := p("roti", 60, -110, 1.3, 7)
	say()
	look(Vector2(120, -240), 1.35, 0.4)
	for i in 3:
		sfx("whoosh", 1.0 + i * 0.12)
		to(r, "rotation", r.rotation + TAU, 0.7, Tween.TRANS_LINEAR)
		await hop(r, Vector2(60, -110), 250 + i * 30, 0.75).finished
		sfx("splat", 1.3)
	while speaking(): await w(0.05)
	var plate := p("tray", -60, -96, 1.5, 6)
	sfx("ding")
	r.rotation = 0
	r.z_index = 8
	go(plate, Vector2(-120, -100), 0.5)
	go(r, Vector2(-120, -108), 0.5)
	look(Vector2(-120, -120), 2.2, 0.6)
	await w(0.6)
	await say()

func tooslow() -> void:
	act(clang, "hips", "shock")
	sfx("crickets")
	drop(blades)
	blades.visible = false
	await w(0.7)
	await walk(clang, -150, 1.0)
	moe.expression = "shock"
	moe.extra = "apron"
	sfx("pop")
	fx("dust", Vector2(-330, -100), 10)
	act(clang, "shout", "angry")
	shake(10)
	await say()
	act(moe, "shrug", "worried")
	await say()
	act(clang, "shout", "happy")
	shake(16)
	await say()
	var cal := p("calendar", 0, -230, 1.8, 50)
	for y in 7:
		cal.label = ["1 YEAR", "5 YEARS", "10 YEARS", "20 YEARS", "30 YEARS", "40 YEARS", "FOREVER"][y]
		cal.rotation = randf_range(-0.05, 0.05)
		sfx("page", 1 + y * 0.05)
		await w(0.2)
	cal.queue_free()
	moe.extra = "beard"
	act(moe, "write", "tired")
	for i in 7: p("pot", -445 + (i % 2) * 26, -4 - i * 62, 0.7, 3).colour = [Pal.CHILLI, Pal.TEAL, Pal.BRASS][i % 3]
	act(clang, "hips", "happy")
	look(Vector2(-240, -190), 1.6, 0.5)
	await say()
