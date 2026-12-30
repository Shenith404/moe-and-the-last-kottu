extends Show
## 1.3 Cat gang alley
var moe: Actor
var boss: Critter
var cats: Array[Critter] = []
var gate: Prop

func set_stage() -> void:
	scenery("alley")
	gate = p("big_gate", 330)
	gate.scale = Vector2(1.5, 1.4)
	for i in 5:
		var c: Critter = a("cat", [150, 300, 420, 545, 670][i], "idle", ["normal", "bored", "sly", "bored", "sly"][i], -1)
		c.coat = [Color("ff9f3f"), Color("8b8b91"), Color("fff0d2"), Color("6b4a3a"), Color("5b4a6b")][i]
		c.scale = Vector2.ONE * [1.25, 1.0, 0.92, 1.05, 0.9][i]
		c.clock = i * 0.7
		cats.append(c)
	boss = cats[0]
	cast["cat"] = boss
	moe = a("moe", -290, "idle", "worried")
	frame(Vector2(20, -180), 1.35)

func intro() -> void:
	veil.color = Color(Pal.INK, 0.85)
	var eyes: Array = []
	for i in 7:
		var e := p("dot", -70 + i * 85, -90 - (i * 47) % 130, 0.7, 40)
		e.visible = false
		eyes.append(e)
	say()
	await w(1.0)
	for e: Prop in eyes:
		e.visible = true
		sfx("tick_low", randf_range(0.8, 1.4))
		await w(0.16)
	while speaking(): await w(0.05)
	for e: Prop in eyes: e.queue_free()
	dark(0.0, 0.3)
	sfx("meow", 0.7)
	look(Vector2(150, -120), 1.9, 0.6)
	await say()
	look(Vector2(-60, -170), 1.45, 0.5)
	act(moe, "shrug", "worried")
	await say()

func fishtax() -> void:
	var f := p("fish", -200, -140, 0.7, 5)
	hold(f, moe, "r", Vector2(28, 0))
	act(moe, "offer", "worried")
	await walk(moe, -40, 1.0)
	act(moe, "offer")
	boss.prop_hat = "cap"
	var m := p("magnifier", 100, -160, 0.8, 6)
	hold(m, boss, "r", Vector2(18, -10))
	act(boss, "point", "normal")
	look(Vector2(70, -130), 1.9, 0.6)
	await say()
	act(moe, "stiff", "worried")
	await say()
	m.queue_free()
	drop(f)
	go(f, Vector2(90, -20), 0.2)
	act(boss, "stamp")
	say()
	for i in 3:
		await w(0.3)
		sfx("stamp", 0.9 + i * 0.1)
		shake(7)
	var r := p("ticket", 60, -120, 0.6, 7)
	to(r, "level", 0.35, 0.5)
	while speaking(): await w(0.05)
	sfx("creak")
	go(gate, gate.position + Vector2(0, -460), 1.1)
	look(Vector2(140, -190), 1.3, 0.8)
	act(moe, "idle", "happy")
	say()
	for c in cats:
		if c != boss: walk(c, c.position.x + (90 if c.position.x > 100 else -40), 0.8)
	await w(0.4)
	r.queue_free()
	await walk(moe, 700, 2.6)

func laser() -> void:
	var l := p("laser", -200, -140, 0.55, 5)
	hold(l, moe, "r", Vector2(26, 0))
	act(moe, "point", "sly")
	var d := p("dot", 260, -330, 1.3, 9)
	say()
	for q: Vector2 in [Vector2(60, -400), Vector2(420, -260), Vector2(160, -200), Vector2(330, -420)]:
		var side := signf(q.x - boss.position.x)
		for c in cats:
			c.facing = side
			c.look = Vector2(0.6, -0.8)
		sfx("squeak", randf_range(1.2, 1.6), -9)
		await go(d, q, 0.5).finished
	act(moe, "surf", "happy")
	for c in cats:
		c.facing = -1
		c.look = Vector2(0.8, -0.3)
	await go(d, moe.position + Vector2(20, -195), 1.0).finished
	act(moe, "stiff", "normal")
	d.scale = Vector2.ONE * 0.85
	hold(d, moe, "head", Vector2(10, 21))
	look(Vector2(-250, -190), 2.4, 0.5)
	await w(0.4)
	await say()
	moe.look = Vector2(1, 0.7)
	moe.expression = "worried"
	await say()
	await _pounce()

func bark() -> void:
	act(moe, "shout", "angry")
	sfx("bark")
	shake(8)
	await say()
	act(moe, "idle", "happy")
	sfx("crickets")
	for i in cats.size(): cats[i].facing = 1.0 if i % 2 else -1.0
	await w(0.9)
	for c in cats: c.facing = -1
	boss.prop_hat = "glasses"
	var b := p("big_board", 10, FLOOR, 1.0, -1)
	pop(b)
	sfx("pop")
	act(boss, "point", "bored")
	look(Vector2(-60, -170), 1.7, 0.6)
	await say()
	act(moe, "shout", "worried")
	sfx("bark", 1.7)
	await say()
	act(moe, "stiff", "worried")
	boss.expression = "tired"
	boss.set_anim("tilt")
	await say()
	await _pounce()

func _pounce() -> void:
	for c in cats: act(c, "pounce", "angry")
	sfx("meow", 1.3)
	sfx("meow", 0.9)
	look(Vector2(-200, -150), 1.5, 0.3)
	for i in cats.size(): hop(cats[i], Vector2(-350 + i * 32, FLOOR), 210, 0.45 + i * 0.05)
	await w(0.42)
	act(moe, "squashed", "squash")
	for i in 6:
		sfx(["bonk", "thud", "meow"][i % 3], randf_range(0.9, 1.5))
		fx("dust", Vector2(randf_range(-390, -190), randf_range(-90, 20)), 16, 1.2)
		fx("stars", Vector2(randf_range(-390, -190), -80), 5)
		shake(18)
		await w(0.17)
	for i in cats.size(): act(cats[i], "idle", "happy")
	await w(0.8)
