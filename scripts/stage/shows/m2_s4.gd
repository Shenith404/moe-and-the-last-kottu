extends Show
## 2.4 The dining car
var moe: Actor
var waiter: Humanoid
var diners: Array = []

func set_stage() -> void:
	scenery("dining")
	for i in 4:
		var x := -60.0 + i * 270
		var d := person(x - 40, [Color("6d3580"), Color("37506b"), Pal.CHILLI, Pal.TEAL_DARK][i], "sit", 1.0, ["tophat", "bun", "tophat", "bun"][i], "bored")
		d.background = false
		d.position.y = FLOOR - 26
		diners.append(d)
		p("big_diner", x + 62, FLOOR, 0.8, 2)
		p("dish", x + 74, -62, 0.6, 3)
	waiter = a("person", -170, "hips", "bored", -1, "apron")
	waiter.coat = Pal.CHILLI_DARK
	cast["waiter"] = waiter
	cast["diner"] = diners[0]
	moe = a("moe", -480, "idle", "normal")
	frame(Vector2(-40, -200), 1.2)

func intro() -> void:
	frame(Vector2(420, -190), 1.4)
	sfx("ding", 1.3, -8)
	await look(Vector2(-240, -200), 1.5, 1.8).finished
	await say()
	act(moe, "think", "worried")
	await say()

func foodfight() -> void:
	act(moe, "offer", "sly")
	await say()
	var pea := p("pea", -440, -180, 1.4, 9)
	sfx("pop", 1.5)
	await hop(pea, diners[1].head_global() + Vector2(20, 0), 120, 0.8).finished
	sfx("ding", 1.6)
	diners[1].expression = "shock"
	await w(0.8)
	act(waiter, "shout", "angry")
	shake(10)
	_fight()
	await say()
	var tray := p("tray", 0, 0, 0.95, 9)
	hold(tray, moe, "r", Vector2(18, -30))
	moe.z_index = 8
	act(moe, "offer", "happy")
	go(moe, Vector2(780, FLOOR), 4.6, Tween.TRANS_LINEAR)
	look(Vector2(420, -200), 1.2, 4.2)
	await say()
	while moe.position.x < 640: await w(0.05)
	act(moe, "celebrate", "happy")
	await w(0.5)

func _fight() -> void:
	for d: Actor in diners: act(d, "celebrate", "happy")
	for i in 26:
		var f := p(["dish", "pie", "bread", "soup", "chilli"][i % 5], randf_range(-200, 800), randf_range(-160, -60), 0.5, 7)
		f.rotation = randf() * TAU
		var end := Vector2(randf_range(-300, 900), randf_range(-260, 20))
		_fly(f, end)
		sfx(["splat", "whoosh", "crash"][i % 3], randf_range(0.8, 1.5), -7)
		await w(0.2)

func _fly(f: Prop, end: Vector2) -> void:
	await hop(f, end, randf_range(120, 330), 0.75).finished
	fx("kottu", f.position, 9, 0.6)
	f.queue_free()

func soup() -> void:
	var b := p("big_bowl", -230, FLOOR, 1.0, 6)
	waiter.position.x = -20
	waiter.z_index = 1
	moe.position = Vector2(-230, FLOOR - 22)
	moe.z_index = 5
	act(moe, "stiff", "worried")
	var lf := p("leaf", 0, 0, 0.9, 7)
	hold(lf, moe, "head", Vector2(0, -88))
	pop(b)
	sfx("splat")
	fx("splash", Vector2(-230, -110), 14)
	await say()
	var d := person(-430, Pal.PLUM_LIGHT, "offer", 1.0, "tophat", "bored")
	cast["diner"] = d
	d.background = false
	var sp := p("spoon", 0, 0, 0.8, 8)
	hold(sp, d, "r", Vector2(30, 0))
	look(Vector2(-280, -190), 1.7, 0.6)
	sfx("gulp")
	await w(0.7)
	d.expression = "sad"
	await say()
	waiter.expression = "bored"
	act(waiter, "offer")
	await say()
	moe.expression = "panic"
	sfx("steam")
	fx("steam", Vector2(-230, -160), 22, 1.4)
	await say()
	go(b, b.position + Vector2(1100, 0), 1.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	go(moe, moe.position + Vector2(1100, 0), 1.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	walk(waiter, 1100, 1.0)
	sfx("rattle", 1, -6)
	await w(0.9)

func _skates() -> void:
	for side: float in [-34.0, 34.0]:
		var s_ := p("skates", 0, 0, 0.3, 1)
		s_.reparent(moe, false)
		s_.position = Vector2(side, 2)

func skates() -> void:
	_skates()
	act(moe, "surf", "happy")
	go(moe, Vector2(-250, FLOOR), 1.4, Tween.TRANS_QUAD, Tween.EASE_IN)
	await say()
	waiter.expression = "shock"
	act(waiter, "fall")
	for i in 4:
		cut(["dining", "corridor", "luggage", "corridor"][i], Vector2(0, -200), 1.2)
		moe = a("moe", -800, "surf" if i < 2 else "fall", "worried" if i < 2 else "panic")
		_skates()
		sfx("whoosh", 1.0 + i * 0.12)
		if i == 1: say()
		var s := 0.75 - i * 0.13
		if i == 2: p("bags", 100, FLOOR, 0.7, -1)
		await go(moe, Vector2(800, FLOOR), s, Tween.TRANS_LINEAR).finished
	cut("sunrise", Vector2(0, -240), 1.0)
	p("big_carriage", -900, 62, 1.0, 1)
	moe = a("moe", -700, "fall", "panic")
	_skates()
	sfx("slide_down")
	await hop(moe, Vector2(-160, 44), 150, 0.7).finished
	moe.set_anim("surf")
	p("big_station", 700, 20, 0.85, -2)
	look(Vector2(420, -240), 1.0, 1.8)
	go(moe, Vector2(1700, 44), 4.6, Tween.TRANS_LINEAR)
	while speaking(): await w(0.05)
	for i in 3: person(420 + i * 110, [Pal.TEAL, Pal.LANTERN, Pal.CHILLI][i], "idle", -1.0, ["cap", "bun", "tophat"][i], "bored").position.y = 14
	sfx("ding", 0.8)
	act(moe, "hold_up", "worried")
	await say()
