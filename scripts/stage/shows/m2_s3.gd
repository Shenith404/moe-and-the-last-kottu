extends Show
## 2.3 The snoring giant
var moe: Actor
var giant: Humanoid
var curtains: Array = []

func set_stage() -> void:
	scenery("corridor")
	for x: float in [-520.0, 620.0]:
		var c := p("curtain", x, FLOOR - 30, 1.5, -1)
		c.level = 1.0
		curtains.append(c)
	p("big_bed", 190, FLOOR, 1.0, 1)
	giant = a("giant", 190, "faint", "sleep", -1)
	giant.position = Vector2(230, -56)
	giant.scale = Vector2.ONE * 0.88
	giant.speed = 0.5
	moe = a("moe", -400, "idle", "worried")
	frame(Vector2(60, -210), 1.15)
	_breathe()

var _breath: Tween

func _breathe() -> void:
	_breath = create_tween().set_loops()
	var t := _breath
	t.tween_property(giant, "scale", Vector2(0.88, 0.96), 1.1).set_trans(Tween.TRANS_SINE)
	t.tween_property(giant, "scale", Vector2(0.88, 0.86), 1.1).set_trans(Tween.TRANS_SINE)

func intro() -> void:
	frame(Vector2(330, -150), 1.7)
	await say()
	look(Vector2(60, -210), 1.15, 1.2)
	await say()
	act(moe, "think", "worried")
	await say()

func harmony() -> void:
	act(moe, "sing", "sing")
	dark(0.35, 0.6, Color("0a2440"))
	p("spot", -400, FLOOR, 0.9, -1)
	p("spot", 260, FLOOR, 1.5, -1)
	for i in 3:
		var n := p("music", -340 + i * 60, -260, 0.55, 8)
		hop(n, Vector2(420 + i * 70, -420), 90 + i * 30, 3.4)
	await say()
	giant.expression = "happy"
	fx("hearts", Vector2(480, -200), 6)
	await say()
	dark(0.0, 0.5)
	sfx("creak", 0.6)
	shake(8)
	go(giant, Vector2(230, -190), 0.8)
	to(giant, "rotation", -0.06, 0.8)
	giant.z_index = -1
	say()
	await w(0.5)
	act(moe, "sneak", "happy")
	await go(moe, Vector2(860, FLOOR), 2.8, Tween.TRANS_LINEAR).finished

func peg() -> void:
	var g := p("peg", 0, 0, 0.7, 6)
	hold(g, moe, "r", Vector2(16, -10))
	await walk(moe, -330, 0.5)
	act(moe, "offer", "sly")
	await w(0.3)
	drop(g)
	sfx("whoosh")
	await hop(g, giant.head_global(), 90, 0.5).finished
	hold(g, giant, "head", Vector2(40, 0))
	sfx("lock", 1.4)
	for c: Prop in curtains: c.level = 0.0
	act(moe, "hips", "happy")
	await say()
	giant.expression = "shock"
	_breath.kill()
	for i in 5:
		sfx("squeak", 0.5 + i * 0.12)
		to(giant, "scale", Vector2(1.0 + i * 0.16, 1.15 + i * 0.42), 0.35, Tween.TRANS_BACK, Tween.EASE_OUT)
		if i == 1:
			act(moe, "stiff", "worried")
			say()
		if i >= 2: go(moe, Vector2(-430 - i * 28, FLOOR), 0.3)
		await w(0.5)
	while speaking(): await w(0.05)
	to(moe, "scale", Vector2(0.4, 1.18), 0.4)
	moe.expression = "panic"
	look(Vector2(-330, -210), 1.5, 0.6)
	await say()
	sfx("tick")
	await w(0.4)
	sfx("boom")
	sfx("slide_down", 1.3)
	shake(44)
	flash()
	drop(g)
	go(g, Vector2(-1000, -500), 0.3)
	fx("dust", Vector2(100, -200), 40, 2.0)
	act(moe, "fly", "dizzy")
	go(moe, Vector2(-1300, -300), 0.5, Tween.TRANS_LINEAR)
	go(giant, Vector2(1500, -500), 0.8, Tween.TRANS_LINEAR)
	to(giant, "rotation", 9.0, 0.8, Tween.TRANS_LINEAR)
	look(Vector2(0, -210), 1.0, 0.3)
	await w(0.9)

func bubblewrap() -> void:
	var b := p("bubblewrap", -40, 46, 1.0, 1)
	act(moe, "sneak", "worried")
	await say()
	moe.speed = 0.5
	await go(moe, Vector2(-330, FLOOR), 0.6).finished
	sfx("pop")
	b.level = 0.1
	act(moe, "stiff", "shock")
	await w(0.7)
	act(moe, "sneak", "worried")
	await go(moe, Vector2(-270, FLOOR), 0.5).finished
	sfx("pop", 1.2)
	b.level = 0.2
	act(moe, "stiff", "shock")
	await w(0.5)
	moe.speed = 1.0
	act(moe, "fall", "panic")
	sfx("slide_down", 1.4)
	go(moe, Vector2(320, FLOOR), 1.9, Tween.TRANS_LINEAR)
	say()
	for i in 23:
		sfx("pop", randf_range(0.8, 1.6), -2)
		b.level = 0.2 + i * 0.033
		if i % 5 == 0: shake(6)
		await w(0.08)
	act(moe, "flop", "squash")
	while speaking(): await w(0.05)
	sfx("crickets")
	giant.expression = "bored"
	look(Vector2(420, -140), 1.8, 0.6)
	await w(0.6)
	giant.look = Vector2(-1, 0.4)
	await say()
	sfx("pop", 0.7)
	b.level = 1.0
	await w(0.7)
