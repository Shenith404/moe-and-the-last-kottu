extends Show
## Mission 2 opening: three versions, chosen by the Mission 1 ending.
var moe: Actor

func do_a() -> void:
	cut("bedroom", Vector2(-120, -200), 1.35)
	moe = a("moe", -480, "sit", "worried")
	moe.position.y = -70
	p("bed_quilt", -490, -110, 1.0, 3)
	say()
	await w(1.4)
	hop(moe, Vector2(-190, FLOOR), 90, 0.6)
	await w(0.6)
	act(moe, "sneak", "worried")
	go(moe, Vector2(120, FLOOR), 3.0, Tween.TRANS_LINEAR)
	while speaking(): await w(0.05)
	sfx("creak")
	moe.expression = "shock"
	moe.speed = 0.0
	await w(0.7)
	moe.speed = 1.0
	moe.expression = "worried"
	await say()
	await _villain()

func do_b() -> void:
	cut("market", Vector2(0, -180), 1.35)
	var tk := p("big_tuktuk", 120, FLOOR, 1.35)
	tk.colour = Pal.TEAL
	tk.rotation = 0.09
	moe = a("moe", -240, "hips", "sly")
	say()
	for i in 6:
		fx("steam", Vector2(250, -80), 9, 1.2)
		sfx("steam", 0.8, -10)
		await w(0.45)
	while speaking(): await w(0.05)
	await say()
	sfx("crash", 1.2, -5)
	shake(9)
	to(tk, "rotation", -0.13, 0.25)
	fx("dust", Vector2(230, 30), 16)
	await w(0.5)
	sfx("toot", 0.7)
	moe.expression = "worried"
	await w(0.4)
	await _villain()

func do_c() -> void:
	cut("station", Vector2(0, -190), 1.3)
	var who := [["clang", -480], ["amma", -120], ["honk", -640], ["granny", 330]]
	for q: Array in who: a(q[0], q[1], "celebrate" if q[0] != "honk" else "salute", "happy", 1.0 if q[1] < 0 else -1.0)
	for i in 5: person(400 + i * 95, [Pal.TEAL, Pal.LANTERN, Pal.PLUM_LIGHT, Color("8fb84a"), Pal.CHILLI][i], "celebrate", -1.0, ["bun", "cap", "", "tophat", "bun"][i], "happy")
	for i in 2: a("cat", -330 + i * 75, "hold_up", "happy")
	moe = a("moe", 60, "idle", "happy", -1)
	fx("confetti", Vector2(0, -480), 40)
	await say()
	act(cast["amma"], "offer", "happy")
	var boxes := p("lunchboxes", 0, 0, 0.55, 5)
	hold(boxes, moe, "r", Vector2(16, -8))
	act(moe, "offer", "shock")
	look(Vector2(-20, -160), 1.8, 0.6)
	sfx("rattle", 1.2, -8)
	await say()
	await _villain()

func _villain() -> void:
	cut("baron", Vector2(0, -190), 1.6)
	sfx("train_horn", 0.8, -4)
	var b: Humanoid = a("bland", 40, "hold_up", "tired")
	b.grey = 1.0
	var r := p("recipe", 0, 0, 0.8, 5)
	hold(r, b, "r", Vector2(0, -34))
	look(Vector2(40, -230), 2.0, 4.0)
	await say()
