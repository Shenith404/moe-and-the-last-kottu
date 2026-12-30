extends Show
## 1.6 The chef's mother
var moe: Actor
var amma: Actor
var spoon: Prop
var exit_: Prop

func set_stage() -> void:
	scenery("parlour")
	exit_ = p("door_small", 560, FLOOR, 1.5)
	p("big_table", 60, FLOOR, 0.72, 2).colour = Pal.WOOD
	for i in 5: p("dish", -120 + i * 88, -62, 0.8, 3)
	amma = a("amma", 330, "idle", "happy", -1)
	spoon = p("big_spoon", 290, 0, 0.9, 4)
	hold(spoon, amma, "r", Vector2(30, 40))
	moe = a("moe", -260, "idle", "worried")
	frame(Vector2(40, -170), 1.4)

func intro() -> void:
	frame(Vector2(60, -260), 1.1)
	dark(0.5, 0.01)
	say()
	sfx("thunder", 1.2, -8)
	await w(1.6)
	dark(0.0, 0.8)
	await look(Vector2(320, -110), 2.4, 1.2).finished
	while speaking(): await w(0.05)
	act(amma, "offer", "happy")
	await say()
	look(Vector2(-160, -160), 1.8, 0.5)
	act(moe, "shrug", "worried")
	await say()

func third() -> void:
	act(moe, "offer", "happy")
	await say()
	for i in 6:
		var d := p("dish", 60, -70, 0.8, 5)
		hop(d, Vector2(-240, -150), 90, 0.25)
		await w(0.25)
		d.queue_free()
		sfx("gulp", 1.2 - i * 0.07)
		moe.round_belly = (i + 1) / 6.0
		create_tween().tween_property(moe, "scale", Vector2.ONE, 0.15).from(Vector2(1.13, 0.9))
		await w(0.09)
	act(moe, "stiff", "happy")
	sfx("boing", 0.7)
	await w(0.35)
	await walk(amma, -130, 1.0)
	act(amma, "offer", "happy")
	fx("hearts", Vector2(-190, -200), 7)
	await say()
	exit_.visible = false
	sfx("creak")
	moe.z_index = 6
	var ball := Node2D.new()
	ball.position = moe.position + Vector2(0, -110)
	world.add_child(ball)
	moe.reparent(ball)
	look(Vector2(200, -170), 1.25, 1.0)
	sfx("rattle", 0.5, -6)
	say()
	to(ball, "rotation", TAU * 3, 2.7, Tween.TRANS_LINEAR)
	await go(ball, Vector2(980, -70), 2.7, Tween.TRANS_QUAD, Tween.EASE_IN).finished
	sfx("bonk")
	shake(10)

func full() -> void:
	act(moe, "shrug", "happy")
	await say()
	act(amma, "stiff", "shock")
	Sound.speaking = 0
	await w(0.9)
	sfx("thunder")
	flash(Pal.WHITE, 0.2)
	shake(26)
	await w(0.3)
	dark(0.72, 0.15)
	act(moe, "stiff", "panic")
	await say()
	look(Vector2(320, -110), 2.8, 1.0)
	amma.expression = "angry"
	await say()
	dark(1.0, 0.1)
	sfx("rattle")
	await w(0.8)
	for i in 40:
		p("dish", -560 + (i % 10) * 104 + (i / 10) * 20, 26 - (i / 10) * 62, 0.95, 5 if i / 10 < 2 else 1)
	amma.expression = "happy"
	act(amma, "offer")
	frame(Vector2(0, -150), 1.25)
	dark(0.0, 0.25)
	sfx("tada")
	act(moe, "panic", "panic")
	await say()

func _banana(who: Actor) -> Prop:
	var b := p("banana", 0, 0, 0.55, 8)
	b.rotation = 1.3
	hold(b, who, "head", Vector2(44, 8))
	return b

func do_call() -> void:
	var b := _banana(moe)
	act(moe, "think", "worried")
	sfx("ring")
	await say()
	await walk(amma, -150, 1.0)
	b.queue_free()
	b = _banana(amma)
	b.scale *= 0.9
	act(amma, "hold_up", "happy")
	spoon.visible = false
	sfx("pop")
	act(moe, "stiff", "shock")
	look(Vector2(-200, -150), 1.9, 0.6)
	await say()
	act(amma, "sing", "happy")
	await say()
	var c := p("clock", 0, -330, 1.3, 9)
	pop(c)
	sfx("rattle", 1.4, -8)
	look(Vector2(-60, -200), 1.35, 0.6)
	for i in 12:
		c.t += 9.0
		sfx("tick", 1.0 + i * 0.03)
		veil.color = Color(Pal.PLUM, 0.35 if i % 4 < 2 else 0.0)
		if i == 5: act(moe, "sit", "bored")
		if i == 9: act(moe, "faint", "tired")
		await w(0.12)
	veil.color = Color.TRANSPARENT
	await say()
