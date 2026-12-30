extends Show
## 1.2 Sergeant Honk, guard goose
var moe: Actor
var honk: Goose
var gate: Prop

func set_stage() -> void:
	scenery("market")
	gate = p("big_gate", 470)
	var s_ := p("big_sign", 760)
	s_.label = "KITCHEN"
	p("rope", 330)
	p("spot", 190)
	honk = a("honk", 190, "idle", "stern", -1)
	moe = a("moe", -330, "idle")
	frame(Vector2(0, -190), 1.3)

func intro() -> void:
	frame(Vector2(330, -260), 1.7)
	say()
	await w(1.0)
	await look(Vector2(210, -140), 2.1, 2.0).finished
	while speaking(): await w(0.05)
	look(Vector2(-60, -190), 1.35, 0.6)
	act(moe, "hips", "sly")
	await say()
	sfx("creak", 1.2)
	act(honk, "stare", "angry")
	look(Vector2(170, -160), 2.3, 0.5)
	await w(0.7)
	act(honk, "honk")
	act(moe, "stiff", "shock")
	shake(14)
	await say()

func lullaby() -> void:
	act(moe, "sing", "sing")
	var note := p("music", -200, -260, 0.6)
	hop(note, Vector2(60, -300), 60, 2.6)
	look(Vector2(-60, -190), 1.45, 2.0)
	say()
	await w(0.8)
	act(honk, "stare", "shock")
	for i in 3:
		sfx("crash", 1.3 + i * 0.2, -9)
		fx("sparks", Vector2(-240 + i * 230, -470), 8)
		shake(6)
		await w(0.55)
	while speaking(): await w(0.05)
	note.queue_free()
	honk.expression = "tired"
	await say()
	honk.expression = "sleep"
	await w(0.35)
	act(honk, "sleep")
	sfx("thud")
	fx("feathers", Vector2(190, -40), 12)
	shake(10)
	await w(0.5)
	act(moe, "idle", "happy")
	say()
	await w(0.5)
	sfx("creak")
	go(gate, gate.position + Vector2(0, -330), 1.0)
	await walk(moe, 640, 2.2, "sneak")

func costume() -> void:
	moe.extra = "goose"
	sfx("pop")
	fx("feathers", Vector2(-330, -90), 16)
	act(moe, "waddle", "happy")
	go(moe, Vector2(-70, FLOOR), 1.7, Tween.TRANS_LINEAR)
	await say()
	act(moe, "stiff", "happy")
	await w(0.5)
	act(honk, "love", "love")
	fx("hearts", Vector2(150, -190), 9)
	sfx("heart")
	look(Vector2(110, -160), 1.9, 0.5)
	await say()
	cut("wedding", Vector2(0, -190), 1.35)
	flash(Pal.WHITE)
	Sound.effect("tada", self)
	p("big_arch", 0, 34, 1.15)
	p("big_cake", 400, 40)
	moe = a("moe", -115, "stiff", "shock", 1, "veil")
	honk = a("honk", 95, "love", "love", -1)
	for i in 7:
		var g: Goose = a("honk", -760 + i * 70 if i < 4 else 560 + (i - 4) * 90, "idle", "happy", 1.0 if i < 4 else -1.0)
		g.scale = Vector2.ONE * 0.72
		g.sergeant = false
	cast["honk"] = honk
	await say()
	moe.look = Vector2(-1, 0.3)
	moe.expression = "panic"
	fx("confetti", Vector2(0, -420), 46, 1.2)
	await say()

func bread() -> void:
	var b := p("bread", -270, -110, 0.55)
	hold(b, moe, "r", Vector2(14, -8))
	act(moe, "offer", "sly")
	await say()
	act(honk, "stare", "shock")
	await w(0.7)
	act(honk, "honk", "happy")
	shake(20)
	sfx("honk_big")
	await say()
	await w(0.3)
	sfx("thunder")
	for i in 5:
		shake(9 + i * 4)
		await w(0.13)
	look(Vector2(0, -260), 1.05, 0.7)
	act(moe, "stiff", "shock")
	for i in 5:
		var g := p("goosecrowd", (i % 2) * 90 - 40, 430 + i * 12, 1.25, -5 + i)
		to(g, "position:y", -190.0 + i * 62.0, 0.9 + i * 0.12, Tween.TRANS_BACK, Tween.EASE_OUT)
		_bounce(g)
		sfx("honk", 0.8 + i * 0.13)
		await w(0.14)
	await w(0.5)
	await say()
	moe.z_index = 20
	b.z_index = 21
	look(Vector2(-300, -140), 1.9, 0.6)
	act(moe, "offer", "worried")
	await say()
	sfx("honk_big")
	sfx("honk", 1.3)
	fx("feathers", moe.position + Vector2(0, -120), 60, 1.6)
	act(moe, "squashed", "squash")
	shake(30)
	await w(0.6)

func _bounce(g: Prop) -> void:
	await w(1.3)
	var t := create_tween().set_loops(30)
	t.tween_property(g, "position:y", g.position.y - 14, 0.13)
	t.tween_property(g, "position:y", g.position.y, 0.13)

func tooslow() -> void:
	moe.expression = "worried"
	sfx("crickets")
	await walk(honk, -118, 1.8)
	act(honk, "stare", "angry")
	act(moe, "stiff", "shock")
	look(Vector2(-215, -170), 2.4, 1.4)
	await say()
	await w(0.8)
	act(honk, "honk")
	await say()
	await w(0.35)
	act(moe, "faint", "squash")
	sfx("thud")
	look(Vector2(-280, -110), 1.7, 0.4)
	fx("dust", Vector2(-420, 30), 12)
	shake(12)
	await w(0.5)
	await say()
