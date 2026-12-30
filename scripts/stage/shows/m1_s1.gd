extends Show
## 1.1 The queue
var moe: Actor
var crowd: Array[Humanoid] = []
const COATS := [Color("1fb8a6"), Color("e23d3d"), Color("ff9f3f"), Color("6d3580"), Color("5b86c4"), Color("8fb84a"), Color("d9a441")]

var ticket: Prop

func set_stage() -> void:
	scenery("market")
	var sign_ := p("big_sign", 1330)
	sign_.label = "LAST KOTTU"
	p("big_desk", 1560)
	p("glow", 1560, -130, 0.7)
	p("plate", 1560, -128)
	for i in 14:
		var h := person(-230 + i * 104, COATS[(i * 3) % 7], "idle", 1.0, ["", "cap", "bun", "tophat"][i % 4], ["normal", "bored", "tired"][i % 3])
		h.scale = Vector2.ONE * (0.94 + (i * 7 % 5) * 0.035)
		crowd.append(h)
	moe = a("moe", -400, "idle", "normal")
	ticket = p("note", -400, -330, 0.6)
	ticket.label = "No. 200"
	frame(Vector2(-60, -190), 1.12)

func intro() -> void:
	frame(Vector2(1500, -170), 1.35)
	say()
	await w(3.2)
	sfx("whoosh")
	await look(Vector2(-60, -190), 1.12, 2.6).finished
	while speaking(): await w(0.05)
	look(Vector2(-330, -170), 1.6, 0.9)
	await say()
	act(moe, "hips", "sly")
	await say()

func umbrella() -> void:
	ticket.visible = false
	act(moe, "think", "sly")
	await w(0.7)
	var u := p("umbrella", -400, -300, 1.5, 5)
	hold(u, moe, "r", Vector2(0, -96))
	act(moe, "hold_up", "happy")
	pop(u)
	sfx("pop")
	fx("dust", Vector2(-400, 30), 10)
	await w(0.7)
	look(Vector2(-60, -260), 1.15, 0.8)
	sfx("slide_up")
	await hop(moe, Vector2(-230, -205), 170, 0.9).finished
	for h in crowd: h.expression = "worried"
	var stroll := go(moe, Vector2(1180, -205), 6.4, Tween.TRANS_LINEAR)
	look(Vector2(1000, -260), 1.15, 6.4, Tween.TRANS_LINEAR)
	_steps(12)
	say()
	await w(2.6)
	for i in crowd.size():
		if i % 3 != 1: act(crowd[i], "offer")
	while speaking(): await w(0.05)
	cast["crowd"] = crowd[8]
	await say()
	if stroll.is_running(): await stroll.finished
	sfx("win")
	await hop(moe, Vector2(1420, FLOOR), 90, 0.6).finished
	fx("dust", Vector2(1420, 35), 14)
	act(moe, "celebrate", "happy")
	await say()

func _steps(n: int) -> void:
	for i in n:
		await w(0.5)
		sfx("step", randf_range(0.9, 1.3))
		if i < crowd.size(): create_tween().tween_property(crowd[i], "scale:y", crowd[i].scale.y, 0.25).from(crowd[i].scale.y * 0.88)

func slippers() -> void:
	ticket.visible = false
	act(moe, "stomp", "happy")
	var fire: Array = []
	for k: float in [-24.0, 24.0]:
		var r := p("rocket", 0, 0, 0.5)
		r.reparent(moe, false)
		r.position = Vector2(k, -8)
		fire.append(r)
	await say()
	moe.set_anim("surf")
	for i in 2:
		sfx("pop", 0.7)
		fx("steam", Vector2(-420, 20), 5)
		await w(0.4)
	moe.expression = "shock"
	await w(0.5)
	for r: Prop in fire: r.level = 1.0
	sfx("boom")
	shake(26)
	fx("dust", Vector2(-400, 30), 26, 1.4)
	for h in crowd:
		h.facing = -1
		h.expression = "shock"
	moe.set_anim("fly")
	look(Vector2(-250, -420), 0.95, 0.5)
	go(moe, Vector2(300, -1500), 1.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	await say()
	cut("sky", Vector2(0, -100), 1.0)
	flash()
	var plane := p("plane", 0, 0, 1.25)
	go(plane, Vector2(40, -14), 5.0)
	moe = a("moe", -1100, "fly", "panic")
	moe.position.y = -120
	sfx("slide_down")
	await go(moe, Vector2(-50, 80), 0.7, Tween.TRANS_LINEAR).finished
	sfx("bonk")
	shake(20)
	fx("stars", Vector2(-10, 10), 12)
	act(moe, "flop", "squash")
	look(Vector2(20, -10), 1.75, 0.6)
	await w(1.0)
	moe.expression = "worried"
	moe.look = Vector2(0.4, -1)
	await say()
	sfx("zip")
	to(plane, "level", 1.0, 0.25)
	await w(0.7)
	moe.look = Vector2(0, 0.4)
	moe.expression = "bored"
	look(Vector2(0, -80), 1.0, 1.6)
	await say()

func phones() -> void:
	ticket.visible = false
	var m := p("megaphone", -350, -190, 0.6)
	act(moe, "shout", "happy")
	hold(m, moe, "r", Vector2(24, -16))
	say()
	await w(0.35)
	shake(8)
	while speaking(): await w(0.05)
	sfx("crickets")
	await w(0.6)
	for h in crowd:
		h.facing = -1
		h.expression = "shock"
	sfx("whoosh", 1.4)
	moe.expression = "worried"
	await say()
	drop(m)
	moe.set_anim("stiff")
	sfx("boom", 0.8)
	for i in crowd.size():
		crowd[i].set_anim("run")
		crowd[i].expression = "happy"
		go(crowd[i], Vector2(-1500 - i * 40, FLOOR), 1.7 + i * 0.14, Tween.TRANS_LINEAR)
	look(Vector2(-330, -150), 1.35, 0.6)
	await w(0.28)
	go(m, Vector2(-620, 20), 0.4)
	for i in 9:
		shake(16)
		sfx("thud", randf_range(0.8, 1.3))
		fx("dust", Vector2(randf_range(-520, -280), 20), 9, 1.3)
		if i == 1: act(moe, "squashed", "squash")
		await w(0.24)
	await w(0.8)
	cast["grandmother"] = null
	var g: Humanoid = a("granny", -120, "walk", "happy", -1)
	cast["grandmother"] = g
	g.speed = 0.4
	g.coat = Pal.PLUM_LIGHT
	go(g, Vector2(-620, FLOOR - 16), 6.0, Tween.TRANS_LINEAR)
	_granny_steps()
	await w(0.9)
	await say()
	moe.expression = "tired"
	await say()

func _granny_steps() -> void:
	for i in 7:
		await w(0.72)
		sfx("squeak", randf_range(0.8, 1.1))
		create_tween().tween_property(moe, "scale:x", 1.0, 0.3).from(1.12)
