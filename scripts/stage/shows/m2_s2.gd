extends Show
## 2.2 Inspector Mild
var moe: Actor
var mild: Actor
var punch: Prop

func set_stage() -> void:
	scenery("corridor")
	p("door_small", 520, FLOOR, 1.6, -1)
	for x: float in [-560.0, -430.0]: p("seat", x, -38, 1.0, -1)
	mild = a("mild", 260, "idle", "bored", -1)
	moe = a("moe", -230, "idle", "worried")
	frame(Vector2(10, -210), 1.25)

func intro() -> void:
	mild.position.x = 520
	mild.scale = Vector2(0.3, 1)
	mild.visible = false
	for i in 4:
		sfx("step", 0.6)
		shake(2)
		await w(0.42)
	sfx("creak", 0.8)
	mild.visible = true
	to(mild, "scale", Vector2.ONE, 0.7, Tween.TRANS_BACK, Tween.EASE_OUT)
	await walk(mild, 260, 1.5)
	mild.facing = -1
	await say()
	act(moe, "shrug", "worried")
	await say()

func library() -> void:
	var c := p("card", 0, 0, 0.6, 5)
	hold(c, moe, "r", Vector2(22, -6))
	act(moe, "offer", "sly")
	await say()
	await walk(mild, 60, 1.0)
	mild.facing = -1
	act(mild, "think", "bored")
	hold(c, mild, "r", Vector2(14, -14))
	look(Vector2(-20, -230), 1.9, 1.4)
	sfx("crickets")
	await w(1.6)
	moe.expression = "worried"
	sfx("tick")
	await w(0.6)
	act(mild, "point", "bored")
	sfx("stamp", 1.6)
	fx("confetti", Vector2(0, -200), 6, 0.4)
	await say()
	look(Vector2(60, -210), 1.25, 0.7)
	walk(mild, -900, 3.4)
	act(moe, "celebrate", "happy")
	await say()
	await walk(moe, 520, 1.0)

func suitcase() -> void:
	var c := p("suitcase", -230, -20, 1.5, 5)
	pop(c)
	sfx("pop")
	moe.visible = false
	sfx("zip")
	await say()
	await walk(mild, -60, 1.0)
	mild.facing = -1
	act(mild, "offer", "bored")
	sfx("stamp")
	var l := p("label", -230, -30, 0.7, 6)
	l.label = "ANTARCTICA"
	await say()
	for i in 3:
		cut(["track", "sky", "snow"][i], Vector2(0, -190), 1.2)
		c = p("suitcase", -520, -60, 1.3, 5)
		l = p("label", 0, 6, 0.55, 6)
		l.label = "ANTARCTICA"
		l.reparent(c, false)
		if i == 1:
			var pl := p("plane", -520, -190, 1.0, 1)
			go(pl, Vector2(560, -190), 0.9, Tween.TRANS_LINEAR)
			c.position.y = -60
		sfx(["engine", "whoosh", "slide_down"][i])
		if i < 2: await go(c, Vector2(560, -60), 0.9, Tween.TRANS_LINEAR).finished
	await hop(c, Vector2(-60, -10), 260, 0.8).finished
	sfx("thud")
	fx("snow", Vector2(-60, 20), 26)
	var pen: Actor = a("penguin", 520, "walk", "bored", -1)
	var b := p("clipboard", 0, 0, 0.8, 6)
	hold(b, pen, "r", Vector2(10, 0))
	go(pen, Vector2(150, FLOOR), 1.0, Tween.TRANS_LINEAR)
	await w(1.0)
	act(pen, "offer", "bored")
	look(Vector2(30, -120), 1.7, 0.5)
	await say()
	moe = a("moe", -60, "idle", "shock")
	moe.z_index = 4
	moe.position.y = 60
	sfx("pop")
	fx("snow", Vector2(-60, -120), 12)
	await say()

func seat() -> void:
	act(moe, "sit", "worried")
	moe.position.y = FLOOR
	sfx("creak", 1.4)
	var cover := p("seat", -240, -44, 1.15, -1)
	cover.visible = false
	await say()
	var man: Humanoid = a("giant", 900, "walk", "bored", -1, "tophat")
	man.scale = Vector2.ONE * 0.72
	cast["largeman"] = man
	mild.visible = false
	for i in 4:
		sfx("thud", 0.7)
		shake(9)
		go(man, Vector2(900 - (i + 1) * 280, FLOOR), 0.42, Tween.TRANS_LINEAR)
		await w(0.42)
	man.facing = 1
	man.expression = "happy"
	man.set_anim("sit")
	sfx("creak", 0.6)
	go(man, Vector2(-215, FLOOR - 46), 0.35)
	await w(0.3)
	sfx("splat")
	shake(20)
	act(moe, "squashed", "squash")
	moe.z_index = 6
	var n := p("newspaper", 0, 0, 1.0, 8)
	hold(n, man, "r", Vector2(6, -20))
	look(Vector2(-140, -200), 1.3, 0.5)
	await say()
	look(Vector2(-230, -60), 2.3, 0.6)
	await say()

func tooslow() -> void:
	await walk(mild, -40, 1.0)
	mild.facing = -1
	act(mild, "write", "bored")
	var tk := p("ticket", 0, 0, 0.8, 5)
	hold(tk, mild, "r", Vector2(10, 0))
	to(tk, "level", 1.0, 5.0, Tween.TRANS_LINEAR)
	say()
	await w(1.1)
	var wr := p("wraps", -230, FLOOR, 1.0, 6)
	to(wr, "level", 1.0, 3.6, Tween.TRANS_LINEAR)
	act(moe, "stiff", "shock")
	while speaking():
		sfx("page", randf_range(0.8, 1.3), -6)
		await w(0.35)
	look(Vector2(-140, -190), 1.8, 0.7)
	while wr.level < 1.0: await w(0.05)
	await say()
	act(mild, "idle", "bored")
	await w(0.6)
	await say()
	await w(0.2)
