extends Show
## 2.7 Spoon-Bot
var moe: Actor
var bot: Critter
var door: Prop

func set_stage() -> void:
	scenery("corridor")
	door = p("big_steel", 520, FLOOR, 1.0, -1)
	bot = a("spoonbot", 240, "idle", "normal", -1)
	moe = a("moe", -310, "idle", "worried")
	frame(Vector2(30, -200), 1.25)

func intro() -> void:
	bot.set_anim("folded", true)
	frame(Vector2(240, -160), 1.7)
	sfx("robot")
	await w(0.5)
	bot.set_anim("idle")
	sfx("creak", 1.5)
	shake(6)
	look(Vector2(120, -210), 1.35, 1.0)
	await w(0.6)
	act(bot, "offer")
	await say()
	look(Vector2(-160, -190), 1.6, 0.5)
	await say()

func stir() -> void:
	var c := p("teacup", 0, 0, 0.45, 5)
	hold(c, moe, "r", Vector2(16, -14))
	await walk(moe, -110, 0.8)
	act(moe, "offer", "happy")
	await say()
	bot.expression = "shock"
	act(bot, "shake", "shock")
	sfx("rattle", 0.7, -8)
	await w(0.9)
	bot.position.x = 180
	act(bot, "stir", "worried")
	sfx("sparkle")
	look(Vector2(30, -210), 1.7, 0.7)
	await say()
	bot.expression = "happy"
	fx("hearts", Vector2(180, -330), 9)
	_tears()
	await say()
	door.level = 1.0
	sfx("ding")
	sfx("creak", 0.8)
	go(door, door.position + Vector2(0, -520), 0.9)
	look(Vector2(80, -200), 1.25, 0.6)
	say()
	await w(0.6)
	await walk(moe, 760, 1.8)

func _tears() -> void:
	for i in 10:
		var d := p("pea", 176 + (i % 2) * 40, -262, 0.7, 9)
		d.grey = 1.0
		_drip(d)
		sfx("squeak", 2.0, -16)
		await w(0.22)

func _drip(d: Prop) -> void:
	await go(d, d.position + Vector2(randf_range(-20, 20), 290), 0.6, Tween.TRANS_QUAD, Tween.EASE_IN).finished
	d.queue_free()

func magnet() -> void:
	var m := p("magnet", 0, 0, 0.85, 7)
	hold(m, moe, "head", Vector2(0, -96))
	m.rotation = PI
	sfx("click", 0.7)
	act(moe, "hips", "sly")
	await say()
	act(bot, "tilt", "normal")
	sfx("crickets")
	await w(0.6)
	await say()
	moe.expression = "worried"
	sfx("rattle")
	for i in 5:
		shake(4 + i * 3)
		await w(0.13)
	for i in 34:
		var s_ := p("spoon", [-900.0, 900.0][i % 2], randf_range(-600, 0), 0.8, 8)
		s_.rotation = randf() * TAU
		_stick(s_, Vector2(randf_range(-60, 60), randf_range(-250, 20)))
		if i % 2 == 0: sfx("ding", randf_range(1.2, 2.0), -10)
		if i == 10: act(moe, "stiff", "panic")
		await w(0.045)
	await w(0.35)
	shake(20)
	look(Vector2(-240, -170), 1.7, 0.6)
	await say()
	act(bot, "idle", "happy")
	look(Vector2(-40, -190), 1.3, 0.6)
	await say()

func _stick(s_: Prop, off: Vector2) -> void:
	await go(s_, moe.position + off, 0.32, Tween.TRANS_QUAD, Tween.EASE_IN).finished

func robotdance() -> void:
	act(moe, "robot", "sly")
	sfx("robot")
	await say()
	act(bot, "tilt", "worried")
	sfx("robot", 0.7)
	await w(0.5)
	bot.set_anim("walk")
	await go(bot, Vector2(-90, FLOOR), 0.8, Tween.TRANS_LINEAR).finished
	act(bot, "tilt", "worried")
	var b := p("toolbox", -170, FLOOR, 1.0, 5)
	pop(b)
	sfx("lock")
	await say()
	act(moe, "stiff", "panic")
	await say()
	act(bot, "stir", "normal")
	for i in 8:
		sfx(["lock", "bonk", "squeak", "stamp"][i % 4], randf_range(0.8, 1.5))
		fx("sparks", moe.position + Vector2(randf_range(-40, 40), randf_range(-160, 0)), 9)
		if i % 2: fx("dust", moe.position + Vector2(0, -60), 14, 1.2)
		shake(10)
		await w(0.16)
	var wh := p("wheels", 0, 0, 1.0, 1)
	wh.reparent(moe, false)
	wh.position = Vector2(4, 4)
	var l := p("powerlight", 0, 0, 1.0, 9)
	hold(l, moe, "head", Vector2(0, -104))
	var sp := p("spanner", 0, 0, 0.6, 6)
	hold(sp, bot, "r", Vector2(0, 0))
	act(moe, "stiff", "dizzy")
	act(bot, "idle", "happy")
	go(moe, Vector2(-420, FLOOR - 16), 2.6)
	sfx("robot")
	sfx("squeak", 0.8)
	look(Vector2(-190, -200), 1.5, 0.8)
	await say()

func tooslow() -> void:
	bot.set_anim("walk")
	await go(bot, Vector2(-40, FLOOR), 1.0, Tween.TRANS_LINEAR).finished
	act(bot, "offer", "normal")
	sfx("whoosh", 0.7)
	act(moe, "fall", "shock")
	await w(0.15)
	hop(moe, Vector2(-230, -170), 60, 0.3)
	shake(12)
	await w(0.35)
	act(bot, "hold_up", "happy")
	await say()
	cut("fridge", Vector2(0, -170), 1.5)
	sfx("thud", 0.6)
	moe = a("moe", 0, "hide", "worried")
	moe.scale = Vector2.ONE * 0.95
	var bx := p("box", 0, FLOOR, 1.0, 5)
	bx.scale = Vector2(1.15, 0.86)
	var l := p("label", 0, -10, 0.72, 6)
	l.label = "LEFTOVERS"
	sfx("stamp")
	p("sandwich", 260, 6, 1.2, 1)
	p("soup", -300, -6, 1.0, 1)
	p("bread", 470, -26, 0.9, 1)
	bot = a("spoonbot", 760, "idle", "happy", -1)
	await say()
	dark(0.45, 0.4, Color("14304a"))
	sfx("lock", 0.6)
	await w(0.5)
	moe.look = Vector2(1, 0.2)
	await say()
