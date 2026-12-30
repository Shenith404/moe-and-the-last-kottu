extends Show
## 1.7 The last plate (three endings)
var moe: Actor
var clang: Actor
var plate: Prop
var glow_: Prop

func set_stage() -> void:
	scenery("vault")
	p("spot", 60, FLOOR, 1.1, -1)
	glow_ = p("glow", 60, -130, 1.0, -1)
	glow_.colour = Pal.GLOW
	p("big_throne", 60)
	plate = p("plate", 60, -106, 1.0, 3)
	clang = a("clang", 390, "sit", "sleep", -1)
	clang.position.y = FLOOR + 4
	moe = a("moe", -310, "idle", "shock")
	frame(Vector2(40, -190), 1.3)

func intro() -> void:
	frame(Vector2(60, -420), 1.6)
	sfx("sparkle")
	say()
	await look(Vector2(60, -130), 2.4, 2.2).finished
	while speaking(): await w(0.05)
	look(Vector2(-160, -170), 1.7, 0.6)
	act(moe, "offer", "love")
	await say()
	look(Vector2(370, -180), 1.9, 0.6)
	sfx("snore")
	await say()

# ---------- endings ----------

func sneak() -> void:
	Sound.music("")
	moe.expression = "worried"
	await walk(moe, -40, 1.3, "sneak")
	hold(plate, moe, "r", Vector2(20, -10))
	plate.scale = Vector2.ONE * 0.7
	glow_.visible = false
	act(moe, "offer", "happy")
	sfx("sparkle", 1, -12)
	say()
	await w(1.8)
	act(moe, "sneak", "worried")
	moe.facing = 1
	var trip := go(moe, Vector2(900, FLOOR), 4.0, Tween.TRANS_LINEAR)
	look(Vector2(420, -180), 1.5, 2.0)
	while speaking(): await w(0.05)
	say()
	await w(1.6)
	sfx("snore", 1, -10)
	await trip.finished
	while speaking(): await w(0.05)
	cut("market", Vector2(0, -180), 1.4)
	var g: Actor = a("honk", 40, "sleep", "sleep", -1)
	for i in 3: a("cat", 200 + i * 95, "idle", "sleep", -1)
	moe = a("moe", -500, "sneak", "worried")
	plate = p("plate", 0, 0, 0.7, 5)
	hold(plate, moe, "r", Vector2(20, -10))
	await go(moe, Vector2(560, FLOOR), 3.0, Tween.TRANS_LINEAR).finished
	g.expression = "sleep"
	cut("hill", Vector2(0, -190), 1.1)
	moe = a("moe", 0, "sit", "happy")
	moe.position.y = 32
	plate = p("plate", 74, -34, 0.7, 5)
	sfx("crickets", 1, -8)
	look(Vector2(10, -130), 1.8, 4.2)
	await say()
	act(moe, "sit", "love")
	await say()
	await w(1.0)
	act(moe, "sit", "squash")
	sfx("crunch")
	sfx("boom")
	shake(50)
	flash(Pal.GLOW)
	var wave := p("shockwave", 40, -110, 1.0, 8)
	to(wave, "level", 1.0, 1.2, Tween.TRANS_QUAD, Tween.EASE_OUT)
	look(Vector2(0, -330), 0.8, 0.5)
	await w(0.6)
	for i in 3:
		sfx("crash", 0.8 + i * 0.2, -8)
		sfx("honk", 1.1 + i * 0.2, -6)
		sfx("meow", 1.0 + i * 0.1, -8)
		shake(16)
		await w(0.25)
	await say()
	await say()
	look(Vector2(10, -130), 2.0, 1.0)
	act(moe, "sit", "happy")
	await say()
	await w(0.8)

func _driver(x: float, y: float, colour: Color, who: String) -> Array:
	var tk := p("big_tuktuk", x, y, 1.1, int(y))
	tk.colour = colour
	tk.level = 1.0
	var d: Actor = a(who, x, "sit" if who in ["moe", "clang"] else "idle", "angry")
	d.z_index = int(y) - 1
	d.scale = Vector2.ONE * {"clang": 0.62, "moe": 0.8, "cat": 1.15, "honk": 0.8}[who]
	hold_seat(d, tk, {"clang": Vector2(0, -62), "moe": Vector2(6, -56), "cat": Vector2(10, -48), "honk": Vector2(-34, -30)}[who])
	return [tk, d]

func hold_seat(d: Actor, tk: Prop, off: Vector2) -> void:
	_seats.append([d, tk, off])

const COATS := [Color("1fb8a6"), Color("e23d3d"), Color("6d3580"), Color("5b86c4"), Color("d9a441")]
var _seats: Array = []

func _process(dt: float) -> void:
	super(dt)
	for q: Array in _seats:
		if is_instance_valid(q[0]) and is_instance_valid(q[1]):
			q[1].rotation = sin(Time.get_ticks_msec() * 0.021 + q[1].position.y) * 0.022
			q[0].position = q[1].position + q[2]

func tuktuk() -> void:
	Sound.music("chase")
	hold(plate, moe, "r", Vector2(20, -10))
	act(moe, "run", "happy")
	sfx("whoosh")
	go(moe, Vector2(900, FLOOR), 0.9, Tween.TRANS_LINEAR)
	await w(0.4)
	act(clang, "shout", "shock")
	await w(0.6)
	cut("road", Vector2(0, -190), 1.0)
	_seats.clear()
	var mine := _driver(120, 60, Pal.TEAL, "moe")
	moe = mine[1]
	moe.expression = "happy"
	plate = p("plate", 180, -190, 0.6, 61)
	_seats.append([plate, mine[0], Vector2(-20, -286)])
	sfx("engine")
	var bob := create_tween().set_loops(20)
	bob.tween_property(mine[0], "position:x", 220.0, 1.1).set_trans(Tween.TRANS_SINE)
	bob.tween_property(mine[0], "position:x", 90.0, 1.1).set_trans(Tween.TRANS_SINE)
	await say()
	var chef := _driver(-1300, 20, Pal.CHILLI, "clang")
	go(chef[0], Vector2(-330, 20), 1.4)
	sfx("engine", 0.8)
	await say()
	var cats := _driver(-1300, 120, Pal.LANTERN, "cat")
	cats[1].prop_hat = "cap"
	go(cats[0], Vector2(-560, 120), 1.2)
	sfx("engine", 1.2)
	await say()
	var geese := _driver(-1300, 190, Pal.PLUM_LIGHT, "honk")
	go(geese[0], Vector2(-250, 190), 1.2)
	sfx("engine", 1.4)
	geese[1].set_anim("honk")
	await say()
	say()
	for i in 4:
		sfx(["whoosh", "splat", "bonk", "splat"][i], 1.0 + i * 0.1)
		look(Vector2(60 * (1 if i % 2 else -1), -190), 1.12 + 0.05 * i, 0.25)
		for k in 2: fx("kottu", Vector2(randf_range(-300, 300), -120), 22, 1.2)
		shake(18)
		hop(mine[0], mine[0].position, 60, 0.45)
		await w(0.62)
	while speaking(): await w(0.05)
	bob.kill()
	# the canal jump
	look(Vector2(120, -330), 0.95, 0.6)
	slow(0.45)
	sfx("slide_up")
	moe.expression = "happy"
	await hop(mine[0], Vector2(420, 60), 460, 1.0).finished
	slow(1.0)
	sfx("thud")
	shake(20)
	for q: Array in [chef, cats, geese]:
		hop(q[0], Vector2(q[0].position.x + 260, 420), 170, 0.6)
		await w(0.42)
		sfx("splat", randf_range(0.7, 1.1))
		fx("splash", Vector2(q[0].position.x, 170), 50, 1.7)
	await w(0.5)
	look(Vector2(390, -160), 1.6, 0.8)
	sfx("tada")
	await say()
	await w(1.0)
	fx("splash", Vector2(200, 170), 30, 1.2)
	sfx("splat", 0.8)
	await w(1.4)

func share() -> void:
	Sound.music("warm")
	await walk(moe, -70, 1.0)
	moe.expression = "happy"
	act(moe, "point", "happy")
	await w(0.3)
	sfx("squeak")
	clang.expression = "shock"
	act(clang, "idle", "shock")
	clang.position.y = FLOOR
	await w(0.5)
	go(plate, Vector2(170, -106), 0.6)
	act(moe, "offer", "happy")
	await say()
	clang.expression = "sad"
	look(Vector2(330, -190), 1.9, 0.6)
	await w(0.6)
	act(clang, "shout", "sad")
	fx("splash", clang.head_global(), 24, 0.7)
	shake(8)
	await say()
	cut("market", Vector2(0, -170), 1.1)
	flash(Pal.GLOW)
	sfx("tada")
	var t := p("big_table", 0, FLOOR + 10, 1.75, 4)
	t.colour = Pal.CHILLI
	plate = p("plate", 0, -196, 1.15, 5)
	p("glow", 0, -200, 1.0, 3).colour = Pal.GLOW
	for i in 9: p("dish", -440 + i * 110 + (20 if i > 3 else -10), -176, 0.75, 5).visible = i != 4
	for i in 9:
		if i in [3, 4, 5]: continue
		var h := person(-760 + i * 190, [Pal.TEAL, Pal.LANTERN, Pal.PLUM_LIGHT, Color("8fb84a"), Color("5b86c4")][i % 5], ["celebrate", "idle", "offer"][i % 3], 1.0 if i < 5 else -1.0, ["bun", "", "tophat", "cap"][i % 4], "happy")
		h.position.y = FLOOR - 26
		h.z_index = -1
	moe = a("moe", -200, "idle", "happy")
	clang = a("clang", 230, "idle", "happy", -1)
	var am: Actor = a("amma", 420, "offer", "happy", -1)
	var g: Actor = a("honk", -430, "idle", "happy", 1)
	for i in 2: a("cat", 600 + i * 100, "idle", "happy", -1)
	am.z_index = 5
	g.z_index = 5
	look(Vector2(150, -190), 1.45, 1.2)
	await say()
	look(Vector2(-330, -170), 1.7, 0.7)
	act(g, "salute", "happy")
	var b := p("bread", -330, -150, 0.5, 7)
	pop(b)
	await say()
	look(Vector2(0, -190), 1.0, 2.2)
	fx("confetti", Vector2(-300, -430), 40)
	fx("confetti", Vector2(300, -430), 40)
	await say()
	look(Vector2(-150, -190), 1.6, 0.8)
	act(moe, "offer", "happy")
	p("gravy", -80, -200, 0.6, 7)
	await say()
	act(moe, "celebrate", "happy")
	look(Vector2(20, -190), 1.05, 1.8)
	await w(1.1)
	fx("confetti", Vector2(0, -430), 44)
	sfx("ding", 0.8)
	await w(2.0)

# ---------- fails ----------

func rod() -> void:
	var r := p("rod", 0, 0, 1.2, 5)
	hold(r, moe, "r", Vector2(50, -50))
	act(moe, "offer", "sly")
	await say()
	act(moe, "point", "sly")
	sfx("whoosh")
	await w(0.25)
	sfx("zip")
	look(Vector2(330, -240), 1.8, 0.5)
	var hat := p("hat", 392, -205, 1.0, 9)
	await w(0.4)
	sfx("pop")
	clang.expression = "shock"
	(clang as Humanoid).extra = "hatless"
	hop(hat, Vector2(-190, -190), 190, 0.8)
	act(clang, "shout", "angry")
	var tiny: Humanoid = a("clang", 392, "hips", "angry", -1)
	tiny.scale = Vector2.ONE * 0.32
	hold(tiny, clang, "head", Vector2(2, -34))
	cast["smallchef"] = tiny
	cast["clang"] = clang
	say()
	await w(0.5)
	while speaking(): await w(0.05)
	look(Vector2(385, -240), 3.0, 0.4)
	sfx("boing", 1.5)
	act(tiny, "shout", "angry")
	await say()
	look(Vector2(60, -200), 1.4, 0.6)
	act(moe, "stiff", "shock")
	await say()

func fan() -> void:
	var f := p("fan", 500, -110, 2.0, 5)
	pop(f)
	sfx("pop")
	act(moe, "hips", "sly")
	await say()
	f.level = 1.0
	sfx("wind")
	sfx("engine", 1.7, -8)
	await w(0.5)
	clang.expression = "shock"
	plate.visible = false
	fx("kottu", Vector2(60, -120), 70, 2.0)
	act(moe, "fall", "panic")
	shake(16)
	await w(0.8)
	fx("kottu", moe.position + Vector2(0, -160), 30, 0.7)
	act(moe, "stiff", "worried")
	await say()
	await w(0.3)
	cut("runway", Vector2(0, -190), 1.25)
	flash()
	sfx("tada")
	for i in 10:
		var h := person(-640 + i * 142, COATS[i % 5], "celebrate", 1.0 if i < 5 else -1.0, ["", "bun", "tophat"][i % 3], "back")
		h.position.y = 190
		h.z_index = 9
		h.scale = Vector2.ONE * 0.85
	var models: Array = []
	for i in 3:
		var m: Humanoid = a(["moe", "clang", "granny"][i], -900 - i * 210, "walk", "sly")
		m.position.y = 20
		_dress(m)
		models.append(m)
		go(m, Vector2(330 - i * 280, 20), 2.8, Tween.TRANS_LINEAR)
	say()
	for i in 6:
		flash(Pal.WHITE, 0.12)
		sfx("click", 1.5)
		await w(0.45)
	for m: Humanoid in models: act(m, "hips", "sly")
	while speaking(): await w(0.05)
	fx("kottu", Vector2(0, -420), 50, 1.0)
	await w(0.8)

func _dress(m: Humanoid) -> void:
	for i in 12:
		var bit := p(["dish", "pea", "chilli"][i % 3], 0, 0, 0.3 if i % 3 != 1 else 1.0, 1)
		bit.reparent(m, false)
		bit.position = Vector2(-26 + (i * 31) % 54, -60 - (i * 47) % 150)
