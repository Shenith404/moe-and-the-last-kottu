extends Show
## 2.6 The train roof
var moe: Actor

func set_stage() -> void:
	scenery("roof")
	moe = a("moe", -200, "hide", "worried")
	moe.position.y = 0
	frame(Vector2(60, -190), 1.15)

func _bridge(x: float) -> Prop:
	return p("big_bridge", x, 0, 1.0, 4)

func intro() -> void:
	sfx("wind")
	moe.position.x = -330
	act(moe, "sneak", "panic")
	go(moe, Vector2(-200, 0), 2.0)
	await say()
	var b := _bridge(1500)
	sfx("whoosh")
	go(b, Vector2(-1600, -90), 0.8, Tween.TRANS_LINEAR)
	await w(0.38)
	act(moe, "hide", "shock")
	await say()

func trolley() -> void:
	var t := p("trolley", -200, -76, 1.25, 3)
	pop(t)
	act(moe, "surf", "happy")
	moe.position.y = -92
	_on = [moe, t]
	var pot := p("teacup", 0, 0, 0.35, 6)
	hold(pot, moe, "r", Vector2(0, -20))
	sfx("rattle", 1.3, -8)
	look(Vector2(900, -230), 1.1, 5.5, Tween.TRANS_LINEAR)
	say()
	go(t, Vector2(280, -76), 1.4, Tween.TRANS_LINEAR)
	await w(1.4)
	sfx("boing", 1.2)
	await hop(t, Vector2(620, -76), 190, 0.9).finished
	sfx("thud")
	fx("sparks", Vector2(620, 0), 12)
	say()
	var b := _bridge(1900)
	go(b, Vector2(-300, -70), 1.4, Tween.TRANS_LINEAR)
	go(t, Vector2(960, -76), 1.4, Tween.TRANS_LINEAR)
	await w(0.35)
	act(moe, "hide", "happy")
	sfx("whoosh", 0.8)
	await w(0.8)
	act(moe, "surf", "happy")
	await hop(t, Vector2(1240, -76), 150, 0.8).finished
	sfx("ding", 0.8)
	while speaking(): await w(0.05)
	act(moe, "offer", "happy")
	look(Vector2(1220, -220), 1.9, 0.6)
	await say()
	sfx("gulp", 1.4)
	await w(0.4)

var _on: Array = []

func _process(dt: float) -> void:
	super(dt)
	if _on.size() == 2 and is_instance_valid(_on[1]): _on[0].position = _on[1].position + Vector2(0, -22)

func kite() -> void:
	var k := p("kite", -120, -250, 1.1, 6)
	pop(k)
	hold(k, moe, "r", Vector2(20, -90))
	act(moe, "hold_up", "happy")
	sfx("wind")
	sfx("flap")
	await w(0.5)
	go(moe, Vector2(-160, -330), 2.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	look(Vector2(20, -330), 1.05, 2.0)
	moe.set_anim("hold_up")
	await say()
	say()
	to(moe, "scale", Vector2.ONE * 0.05, 3.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	to(k, "scale", Vector2.ONE * 0.05, 3.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	go(moe, Vector2(330, -720), 3.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	sfx("slide_up", 0.7)
	await w(3.0)
	while speaking(): await w(0.05)
	drop(k)
	k.visible = false
	moe.visible = false
	var d := p("pea", 330, -720, 0.8, 6)
	d.colour = Pal.CREAM
	sfx("sparkle", 1.4, -8)
	fx("sparks", Vector2(330, -720), 5, 0.4)
	look(Vector2(200, -560), 1.5, 0.9)
	await say()
	await w(0.3)

func glue() -> void:
	var g := p("glue", 0, 0, 0.6, 6)
	hold(g, moe, "r", Vector2(16, 0))
	act(moe, "offer", "happy")
	sfx("splat")
	var puddle := p("tray", -190, 2, 0.7, -1)
	puddle.scale.y = 0.13
	await w(0.5)
	act(moe, "hips", "happy")
	sfx("wind")
	await say()
	g.queue_free()
	await say()
	var cal := p("calendar", 330, -330, 1.2, 9)
	pop(cal)
	var nest: Prop = null
	for i in 5:
		cal.label = ["FRIDAY", "SATURDAY", "SUNDAY", "MONDAY", "TUESDAY?"][i]
		sfx("page")
		veil.color = Color(Pal.INK, 0.4 if i % 2 else 0.0)
		if i == 1: act(moe, "stiff", "bored")
		if i == 2:
			for k in 3: _bird(k)
		if i == 3:
			nest = p("nest", 0, 0, 0.9, 8)
			hold(nest, moe, "head", Vector2(0, -96))
			sfx("pop")
		await w(0.45)
	veil.color = Color.TRANSPARENT
	look(Vector2(-140, -220), 1.7, 0.7)
	moe.expression = "tired"
	await say()

func _bird(k: int) -> void:
	var b := p("bird", 700, -500 + k * 60, 1.0, 9)
	b.scale.x = -1
	await hop(b, Vector2(-230 + k * 50, -322 - (k % 2) * 16), 60, 1.0 + k * 0.2).finished
	sfx("squeak", 1.8, -8)

func tooslow() -> void:
	act(moe, "idle", "normal")
	moe.facing = -1
	var b := _bridge(1500)
	b.level = 1.0
	b.position.y = 0
	sfx("train_horn", 1.3, -8)
	say()
	go(b, Vector2(330, 0), 1.6, Tween.TRANS_LINEAR)
	await w(1.3)
	moe.facing = 1
	moe.expression = "shock"
	slow(0.4)
	sfx("slide_down", 0.8)
	go(b, Vector2(120, 170), 0.5)
	await w(0.1)
	moe.set_anim("jump")
	hop(moe, Vector2(-190, 0), 170, 0.9)
	await w(0.35)
	slow(1.0)
	go(b, Vector2(-190, -110), 0.3)
	await w(0.25)
	sfx("bonk")
	shake(30)
	fx("stars", Vector2(-190, -330), 16)
	act(moe, "dizzy", "dizzy")
	while speaking(): await w(0.05)
	go(b, Vector2(260, -40), 0.8)
	await say()
	look(Vector2(100, -230), 1.4, 0.6)
	sfx("creak", 0.6)
	to(b, "rotation", 0.06, 0.4)
	await say()
