extends Show
## 2.8 Baron Bland (three endings)
var moe: Actor
var baron: Humanoid
var recipe: Prop

func set_stage() -> void:
	scenery("baron")
	var d := p("big_desk", 330, FLOOR, 1.0, -1)
	d.grey = 1.0
	baron = a("bland", 220, "idle", "tired", -1)
	baron.grey = 1.0
	recipe = p("recipe", 0, 0, 0.75, 5)
	hold(recipe, baron, "r", Vector2(16, -16))
	moe = a("moe", -300, "idle", "normal")
	moe.grey = 0.35
	frame(Vector2(0, -200), 1.35)

func intro() -> void:
	frame(Vector2(220, -240), 2.1)
	await say()
	act(baron, "hold_up", "tired")
	await say()
	look(Vector2(-60, -200), 1.5, 0.6)
	act(moe, "hips", "angry")
	await say()

# ---------- endings ----------

func swap() -> void:
	var fake := p("manual", 0, 0, 0.75, 5)
	hold(fake, moe, "l", Vector2(0, 0))
	act(moe, "point", "sly")
	await walk(moe, -40, 1.0)
	act(moe, "point", "sly")
	await say()
	baron.facing = 1
	baron.look = Vector2(0.6, -1)
	await say()
	sfx("whoosh", 1.5)
	hold(recipe, moe, "r", Vector2(8, -8))
	hold(fake, baron, "r", Vector2(16, -16))
	moe.expression = "happy"
	await say()
	baron.facing = -1
	act(moe, "stiff", "normal")
	recipe.visible = false
	await w(0.3)
	act(baron, "hips", "happy")
	await walk(baron, 900, 1.8)
	cut("lair", Vector2(0, -190), 1.35)
	flash()
	baron = a("bland", -230, "write", "tired")
	baron.grey = 1.0
	fake = p("manual", 0, 0, 0.9, 5)
	hold(fake, baron, "r", Vector2(16, -16))
	await say()
	for i in 6:
		sfx(["lock", "bonk", "stamp"][i % 3], randf_range(0.8, 1.4))
		fx("dust", Vector2(130, -40), 9)
		await w(0.16)
	var ch := p("chair", 130, FLOOR, 1.25, 1)
	ch.grey = 1.0
	pop(ch)
	sfx("tada", 0.8)
	p("spot", 130, FLOOR, 0.9, -1)
	var side := a("moe", -720, "hide", "happy")
	side.z_index = 5
	cast["moe"] = side
	act(baron, "celebrate", "happy")
	await say()
	await walk(baron, 120, 0.8)
	baron.set_anim("sit")
	baron.position.y = FLOOR - 58
	baron.z_index = 2
	sfx("creak", 1.2)
	for i in 6:
		to(ch, "rotation", 0.05 * (1 if i % 2 else -1), 0.12)
		await w(0.13)
	await say()
	await w(0.4)
	sfx("crash")
	shake(20)
	ch.visible = false
	for i in 5:
		var leg := p("spanner", 130, -40, 0.7, 3)
		leg.grey = 1.0
		hop(leg, Vector2(-150 + i * 140, 30), 160 + i * 20, 0.6)
	baron.position.y = FLOOR
	act(baron, "squashed", "tired")
	fx("dust", Vector2(130, 10), 26, 1.3)
	await w(1.0)
	cut("market", Vector2(0, -190), 1.3)
	Sound.music("warm")
	moe = a("moe", -60, "hold_up", "happy")
	recipe = p("recipe", 0, 0, 0.9, 5)
	hold(recipe, moe, "r", Vector2(0, -34))
	a("clang", 230, "celebrate", "happy", -1)
	a("amma", -300, "celebrate", "happy")
	a("honk", 470, "salute", "happy", -1)
	fx("confetti", Vector2(0, -430), 50, 1.2)
	await say()
	await w(0.5)

func spicy() -> void:
	var s_ := p("spoon", 0, 0, 0.9, 6)
	var b := p("plate", 0, 0, 0.3, 7)
	hold(s_, moe, "r", Vector2(26, 0))
	hold(b, moe, "r", Vector2(62, -10))
	await walk(moe, 20, 1.1)
	act(moe, "offer", "happy")
	await say()
	act(baron, "think", "tired")
	await say()
	b.visible = false
	sfx("crunch", 1.4, -8)
	baron.set_anim("stiff")
	Sound.music("")
	look(Vector2(210, -230), 2.3, 1.2)
	await w(0.7)
	await say()
	sfx("heart")
	await w(0.5)
	sfx("heart", 1.2)
	baron.extra = "joy"
	baron.expression = "shock"
	to(baron, "grey", 0.0, 1.8)
	sfx("slide_up", 0.6)
	shake(6)
	await say()
	# colour bursts across the whole train
	cut("baroncolour", Vector2(60, -200), 1.35)
	flash(Pal.GLOW, 0.6)
	Sound.music("kitchen")
	sfx("boom")
	sfx("tada")
	shake(30)
	p("big_desk", 330, FLOOR, 1.0, -1)
	baron = a("bland", 220, "celebrate", "happy", -1, "joy")
	moe = a("moe", -110, "celebrate", "happy")
	for x: float in [-330.0, 60.0, 440.0]: fx("confetti", Vector2(x, -400), 36, 1.2)
	var wave := p("shockwave", 220, -200, 1.0, 8)
	to(wave, "level", 1.0, 1.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	await w(0.5)
	act(baron, "dance", "happy")
	await say()
	act(moe, "dance", "happy")
	await say()
	cut("track", Vector2(0, -230), 0.8)
	var cols := [Pal.CHILLI_DARK, Pal.TEAL, Pal.LANTERN]
	for i in 3:
		var c := p("big_carriage", -960 + i * 920, 50, 1.0, 1)
		c.colour = Pal.GREY
		_paint(c, cols[i], 0.4 + i * 0.4)
	sfx("train_horn")
	baron = a("bland", 60, "celebrate", "happy", 1, "joy")
	baron.position.y = -330
	moe = a("moe", -120, "celebrate", "happy")
	moe.position.y = -330
	look(Vector2(0, -300), 0.95, 3.0)
	await say()
	await w(0.7)

func _paint(c: Prop, col: Color, delay: float) -> void:
	await w(delay)
	c.colour = col
	sfx("sparkle", 1.0 + delay * 0.3)
	fx("confetti", c.position + Vector2(0, -380), 24)
	hop(c, c.position, 34, 0.3)

func split() -> void:
	act(baron, "hold_up", "tired")
	say()
	await w(0.8)
	hold(recipe, moe, "l", Vector2(0, 0))
	recipe.scale = Vector2.ONE * 0.6
	act(moe, "sneak", "sly")
	await go(moe, Vector2(-620, FLOOR), 1.6).finished
	while speaking(): await w(0.05)
	cut("track", Vector2(0, -210), 1.15)
	var mine := p("big_carriage", 480, 50, 1.0, 1)
	var his := p("big_carriage", -480, 50, 1.0, 1)
	his.colour = Pal.GREY
	baron = a("bland", -200, "hold_up", "tired")
	baron.grey = 1.0
	baron.position.y = -10
	baron.z_index = 4
	moe = a("moe", 190, "hide", "sly", -1)
	moe.position.y = -10
	moe.z_index = 4
	var pin := p("lever", 0, -30, 0.8, 5)
	await say()
	pin.level = 1.0
	sfx("lock", 0.5)
	sfx("bonk", 0.6)
	shake(12)
	fx("sparks", Vector2(0, -20), 18)
	act(moe, "hold_up", "happy")
	go(his, Vector2(-1500, 50), 7.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	go(baron, Vector2(-1220, -10), 7.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	go(pin, Vector2(-1020, -30), 7.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	await say()
	look(Vector2(-330, -210), 1.0, 2.0)
	await say()
	look(Vector2(240, -210), 1.5, 0.8)
	recipe = p("recipe", 0, 0, 0.75, 6)
	hold(recipe, moe, "r", Vector2(0, -30))
	act(moe, "celebrate", "happy")
	sfx("tada")
	mine.z_index = 1
	await say()
	cut("sunrise", Vector2(0, -230), 1.0)
	Sound.music("warm")
	his = p("big_carriage", 500, 62, 0.62, 1)
	his.colour = Pal.GREY
	baron = a("bland", 200, "hold_up", "tired", -1)
	baron.grey = 1.0
	baron.scale = Vector2.ONE * 0.62
	baron.position.y = 26
	baron.z_index = 3
	go(his, Vector2(330, 62), 9.0, Tween.TRANS_LINEAR)
	go(baron, Vector2(30, 26), 9.0, Tween.TRANS_LINEAR)
	fx("steam", Vector2(500, -190), 6)
	await say()
	await w(0.6)
	look(Vector2(120, -170), 1.4, 2.2)
	await say()
	sfx("crickets")
	await w(1.0)

# ---------- fails ----------

func do_dance() -> void:
	act(moe, "dance", "sly")
	Sound.music("kitchen")
	await say()
	await w(0.6)
	act(moe, "hips", "sly")
	var c := p("teacup", 0, 0, 0.4, 5)
	hold(c, baron, "l", Vector2(0, -10))
	sfx("ding", 1.4)
	recipe.visible = false
	await say()
	dark(0.35, 0.3, Color("2a1440"))
	var ball := p("mirrorball", 160, -900, 0.9, 6)
	await go(ball, Vector2(160, -430), 0.6, Tween.TRANS_BOUNCE, Tween.EASE_OUT).finished
	for x: float in [-200.0, 160.0, 460.0]: p("spot", x, FLOOR, 1.0, -1)
	dark(0.0, 0.6)
	act(baron, "dance", "tired")
	baron.speed = 1.6
	sfx("tada")
	look(Vector2(140, -210), 1.5, 0.4)
	for i in 3:
		to(baron, "scale", Vector2(-1, 1), 0.14)
		await w(0.15)
		to(baron, "scale", Vector2.ONE, 0.14)
		fx("stars", Vector2(220, -200), 9)
		sfx("whoosh", 1.2 + i * 0.2)
		await w(0.25)
	act(moe, "stiff", "shock")
	say()
	for i in 3:
		var j := person(-640 + i * 120, [Pal.TEAL, Pal.CHILLI, Pal.LANTERN][i], "hold_up", 1.0, ["bun", "tophat", "cap"][i], "shock")
		var sc := p("score", 0, 0, 0.8, 7)
		sc.level = 1.0
		hold(sc, j, "r", Vector2(0, -60))
	look(Vector2(-120, -200), 1.1, 0.8)
	while speaking(): await w(0.05)
	for i in 3:
		act(world.get_children().filter(func(n: Node) -> bool: return n is Humanoid and n.who == "person")[i], "faint", "squash")
		sfx("thud", 1.0 + i * 0.15)
		await w(0.2)
	c.visible = true
	act(moe, "shrug", "sad")
	await say()

func button() -> void:
	var b := p("button", 0, -10, 1.35, 5)
	pop(b)
	sfx("ding", 0.7)
	look(Vector2(-60, -190), 1.6, 0.5)
	await walk(moe, -140, 0.6)
	act(moe, "hold_up", "angry")
	await say()
	act(moe, "point", "angry")
	hop(moe, Vector2(-110, FLOOR), 90, 0.4)
	await w(0.36)
	b.level = 1.0
	sfx("thud")
	shake(22)
	Sound.music("")
	act(baron, "stiff", "shock")
	act(moe, "hide", "squash")
	await w(1.3)
	sfx("toot")
	await w(0.9)
	b.level = 0.0
	act(moe, "stiff", "shock")
	for i in 4:
		var h := person(-760 + i * 90, [Pal.TEAL, Pal.LANTERN, Pal.CHILLI, Pal.PLUM_LIGHT][i], "stiff", 1.0, ["cap", "bun", "tophat", ""][i], "bored")
		h.grey = 0.8
		go(h, Vector2(h.position.x + 260, FLOOR), 0.5)
	look(Vector2(-130, -200), 1.2, 0.8)
	await say()
	sfx("crickets")
	await w(0.8)
	act(baron, "hips", "tired")
	await say()
