extends Show
## 2.5 The luggage car
var moe: Actor
var postal: Humanoid
var chute: Prop

func set_stage() -> void:
	scenery("luggage")
	p("bags", 640, FLOOR, 1.15, -1)
	p("bags", 420, FLOOR, 0.9, -1)
	chute = p("big_chute", 330, FLOOR, 1.0, 0)
	p("big_desk", 90, FLOOR, 0.85, 3)
	postal = a("person", 100, "write", "bored", -1, "cap")
	postal.coat = Color("37506b")
	cast["postal"] = postal
	p("bags", -780, FLOOR, 1.0, -1)
	moe = a("moe", -330, "idle", "normal")
	frame(Vector2(0, -190), 1.25)

func intro() -> void:
	frame(Vector2(560, -330), 1.5)
	say()
	await look(Vector2(90, -170), 1.7, 2.4).finished
	while speaking(): await w(0.05)
	for i in 3:
		sfx("stamp", 0.9 + i * 0.1)
		await w(0.18)
	await say()
	look(Vector2(-120, -190), 1.4, 0.5)
	act(moe, "think", "sly")
	await say()

func mail() -> void:
	var s_ := p("stamp", 0, 0, 0.3, 7)
	hold(s_, moe, "head", Vector2(14, -14))
	sfx("stamp", 1.4)
	act(moe, "stiff", "happy")
	await w(0.4)
	await hop(moe, Vector2(170, -64), 130, 0.6).finished
	act(moe, "flop", "happy")
	moe.position = Vector2(60, -56)
	moe.z_index = 4
	sfx("thud")
	moe.expression = "normal"
	await say()
	postal.set_anim("chop")
	postal.speed = 0.4
	await w(0.3)
	sfx("stamp", 0.7)
	shake(12)
	postal.set_anim("write")
	postal.speed = 1.0
	await say()
	moe.expression = "sad"
	await say()
	sfx("slide_down")
	go(moe, Vector2(330, -100), 0.5, Tween.TRANS_QUAD, Tween.EASE_IN)
	to(moe, "scale", Vector2(0.25, 0.25), 0.5)
	await w(0.5)
	moe.visible = false
	s_.visible = false
	sfx("gulp")
	to(chute, "scale", Vector2(1.12, 0.92), 0.12)
	await w(0.12)
	to(chute, "scale", Vector2.ONE, 0.3, Tween.TRANS_BACK, Tween.EASE_OUT)
	postal.expression = "bored"
	await w(0.6)

func parrot() -> void:
	var b: Critter = a("parrot", -230, "idle", "normal")
	b.position.y = -20
	b.scale = Vector2.ONE * 1.15
	hold(b, moe, "r", Vector2(0, 6))
	act(moe, "point", "sly")
	await say()
	drop(b)
	b.set_anim("flap")
	sfx("flap")
	await hop(b, Vector2(-60, FLOOR), 130, 0.7).finished
	b.set_anim("idle")
	b.facing = -1
	var m := p("mic", -110, -72, 1.0, 6)
	p("spot", -60, FLOOR, 0.9, -1)
	sfx("click", 0.6)
	sfx("squeak", 0.7)
	for i in 5:
		var h := person(-880 + i * 78, [Pal.LANTERN, Pal.TEAL, Pal.CHILLI, Pal.PLUM_LIGHT, Color("8fb84a")][i], "write", 1.0, ["cap", "bun", "", "tophat", "cap"][i], "happy")
		go(h, Vector2(h.position.x + 110, FLOOR), 0.6)
	look(Vector2(-240, -170), 1.45, 0.6)
	act(moe, "stiff", "shock")
	moe.z_index = 5
	b.look = Vector2(0.4, -0.2)
	await say()
	act(moe, "shout", "panic")
	await say()
	b.set_anim("flap")
	m.rotation = 0.1
	act(moe, "hide", "sad")
	await say()

func boat() -> void:
	var b := p("boat", -190, -10, 0.7, 5)
	pop(b)
	act(moe, "offer", "sly")
	await say()
	sfx("steam")
	for i in 5:
		sfx("squeak", 0.5 + i * 0.1)
		to(b, "scale", Vector2.ONE * (1.1 + i * 0.75), 0.45, Tween.TRANS_BACK, Tween.EASE_OUT)
		go(b, Vector2(-150 + i * 36, -30 - i * 26), 0.4)
		shake(5 + i * 3)
		if i == 1:
			act(moe, "stiff", "worried")
			say()
		if i == 3: to(moe, "scale", Vector2(0.6, 1.1), 0.3)
		await w(0.62)
	while speaking(): await w(0.05)
	sfx("pop", 0.4)
	sfx("boom")
	flash()
	cut("track", Vector2(0, -240), 1.0)
	shake(30)
	p("big_carriage", -1080, 50, 1.0, 0)
	p("big_carriage", 1080, 50, 1.0, 0)
	p("big_boat", 0, 62, 1.1, 3)
	moe = a("moe", -190, "celebrate", "shock")
	moe.position.y = -130
	postal = a("person", 130, "write", "bored", -1, "cap")
	postal.coat = Color("37506b")
	postal.position.y = -130
	cast["postal"] = postal
	sfx("train_horn", 1.2)
	for i in 6: p("suitcase", -330 + i * 130, -226 + (i % 2) * 14, 0.5, 2)
	await w(1.0)
	act(moe, "stiff", "worried")
	look(Vector2(60, -230), 1.4, 0.7)
	await say()
