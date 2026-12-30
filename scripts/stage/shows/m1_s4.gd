extends Show
## 1.4 The locked storeroom
var moe: Actor
var door: Prop

func set_stage() -> void:
	scenery("store")
	door = p("big_storedoor", 150)
	door.colour = Pal.CREAM
	p("note", 150, 46, 0.55, 1).label = "WELCOME"
	moe = a("moe", -270, "idle")
	frame(Vector2(0, -230), 1.2)

func intro() -> void:
	frame(Vector2(150, -430), 2.0)
	say()
	await w(0.8)
	for i in 5:
		sfx("lock", 0.8 + i * 0.1)
		await w(0.2)
	await look(Vector2(0, -230), 1.2, 1.4).finished
	while speaking(): await w(0.05)
	act(moe, "think", "normal")
	await say()
	await say()

func knock() -> void:
	await walk(moe, -60, 1.0)
	act(moe, "stomp", "happy")
	sfx("step")
	await w(0.5)
	sfx("step")
	await w(0.4)
	act(moe, "point", "happy")
	for i in 2:
		sfx("thud", 1.5)
		shake(3)
		await w(0.28)
	act(moe, "idle", "happy")
	await say()
	sfx("crickets")
	await w(1.0)
	door.colour = Pal.CHILLI
	look(Vector2(120, -300), 1.6, 0.5)
	for i in 12:
		door.level = i / 12.0 * 0.98
		sfx("lock", 0.9 + i * 0.05)
		await w(0.09)
	door.level = 0.99
	door.label = "talk"
	await say()
	door.label = ""
	door.level = 1.0
	sfx("creak", 0.8)
	fx("dust", Vector2(150, 20), 20)
	look(Vector2(0, -230), 1.25, 0.6)
	act(moe, "celebrate", "happy")
	say()
	await w(1.1)
	await walk(moe, 150, 0.8)
	to(moe, "scale", Vector2.ONE * 0.6, 0.6)
	await to(moe, "modulate:a", 0.0, 0.6).finished

func key() -> void:
	var k := p("key", -200, -160, 2.1, 5)
	hold(k, moe, "r", Vector2(80, 0))
	act(moe, "offer", "happy")
	pop(k)
	sfx("ding", 0.6)
	await w(0.6)
	await walk(moe, -110, 0.8)
	act(moe, "offer", "angry")
	sfx("lock", 0.5)
	await w(0.3)
	say()
	shake(8)
	sfx("creak", 0.6)
	await w(0.5)
	cut("market", Vector2(0, -260), 1.0)
	var b := p("building", 0, -260)
	moe = a("moe", 0, "hide", "worried")
	var spin := Node2D.new()
	spin.position = Vector2(0, -260)
	world.add_child(spin)
	b.reparent(spin)
	moe.reparent(spin)
	moe.position = Vector2(-200, -300)
	sfx("creak", 0.45)
	to(spin, "rotation", TAU * 2.0, 8.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	while speaking(): await w(0.05)
	await say()
	act(moe, "panic", "dizzy")
	sfx("whoosh", 0.7)
	await say()
	sfx("whoosh")
	await w(0.8)
	drop(moe)
	moe.reparent(world)
	moe.rotation = 0
	act(moe, "fly", "dizzy")
	sfx("slide_up")
	await go(moe, Vector2(1300, -700), 0.6, Tween.TRANS_LINEAR).finished
	shake(16)
	sfx("crash", 1, -5)

func cannon() -> void:
	await walk(moe, -420, 0.6)
	var c := p("cannon", -400, -20, 1.8, 4)
	pop(c)
	moe.position = Vector2(-330, -30)
	act(moe, "hide", "happy")
	sfx("steam")
	await say()
	await w(0.3)
	sfx("boom")
	shake(34)
	flash()
	fx("dust", Vector2(-270, -80), 26, 1.5)
	act(moe, "fly", "happy")
	moe.z_index = 6
	var hole := func(x: float, colour: Color) -> void:
		var h := p("big_hole", x, FLOOR, 1.0, 1)
		h.colour = colour
	await go(moe, Vector2(150, -120), 0.28, Tween.TRANS_LINEAR).finished
	sfx("crash")
	hole.call(150.0, Color("8a4a52"))
	fx("dust", Vector2(150, -230), 26, 1.7)
	moe.visible = false
	await w(0.7)
	say()
	var shades := [Color("5b86c4"), Color("8fb84a"), Color("d9a441"), Color("6d3580"), Color("1fb8a6")]
	for i in 5:
		cut("store", Vector2(0, -230), 1.2)
		var shut := p("big_storedoor", 0, FLOOR, 1.0, 0)
		shut.colour = Pal.CREAM
		moe = a("moe", -900, "fly", "panic")
		moe.position.y = -120
		var gap := 0.62 - i * 0.1
		go(moe, Vector2(900, -120), gap, Tween.TRANS_LINEAR)
		await w(gap * 0.5)
		hole.call(0.0, shades[i])
		sfx("crash", 1.0 + i * 0.12, -3)
		shake(18)
		fx("dust", Vector2(0, -230), 16, 1.3)
		await w(gap * 0.5 + 0.1)
	while speaking(): await w(0.05)
	cut("bath", Vector2(0, -170), 1.4)
	var man := person(-70, Pal.TEAL, "sit", 1, "", "bored")
	cast["stranger"] = man
	man.position.y = -40
	p("big_tub", 0, 44, 1.0, 3)
	await w(0.8)
	moe = a("moe", 70, "fall", "dizzy")
	moe.rotation = PI
	moe.position = Vector2(105, -900)
	await go(moe, Vector2(105, -292), 0.3, Tween.TRANS_QUAD, Tween.EASE_IN).finished
	sfx("splat")
	fx("splash", Vector2(60, -130), 40, 1.4)
	shake(20)
	await w(0.7)
	await say()
