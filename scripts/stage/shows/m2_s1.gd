extends Show
## 2.1 Catch the train
var moe: Actor
var cars: Array = []

func set_stage() -> void:
	scenery("station")
	_train(420)
	moe = a("moe", -360, "idle", "worried")
	frame(Vector2(0, -210), 1.15)

func _train(x: float) -> void:
	cars.clear()
	for i in 3:
		var c := p("big_carriage", x + i * 920, 224, 1.0, 1)
		cars.append(c)

func _roll(dx: float, s: float) -> void:
	for c: Prop in cars: go(c, c.position + Vector2(dx, 0), s, Tween.TRANS_QUAD, Tween.EASE_IN)

func intro() -> void:
	frame(Vector2(500, -250), 1.0)
	sfx("train_horn")
	for i in 4: fx("steam", Vector2(100 + i * 260, -180), 10, 1.6)
	say()
	await w(1.8)
	look(Vector2(0, -210), 1.15, 1.6)
	moe.position.x = -1100
	moe.set_anim("run")
	go(moe, Vector2(-360, FLOOR), 1.8, Tween.TRANS_LINEAR)
	while speaking(): await w(0.05)
	act(moe, "panic", "panic")
	await say()

func ramp() -> void:
	sfx("engine")
	act(moe, "run", "happy")
	await go(moe, Vector2(-800, FLOOR), 0.6, Tween.TRANS_LINEAR).finished
	cut("track", Vector2(0, -300), 0.95)
	cars.clear()
	for i in 2: cars.append(p("big_carriage", 520 + i * 920, 70, 1.0, 1))
	var r := p("big_ramp", -260, 40, 1.4, 2)
	var tk := p("big_tuktuk", -1300, 40, 1.1, 4)
	tk.colour = Pal.CHILLI
	tk.level = 1.0
	var d := person(0, Pal.LANTERN, "sit", 1.0, "cap", "bored")
	cast["driver"] = d
	d.scale = Vector2.ONE * 0.72
	d.z_index = 3
	moe = a("moe", 0, "sit", "happy")
	moe.scale = Vector2.ONE * 0.72
	moe.z_index = 3
	_ride = [tk, d, moe]
	await go(tk, Vector2(-560, 40), 0.7, Tween.TRANS_LINEAR).finished
	to(tk, "rotation", -0.42, 0.2)
	await go(tk, Vector2(-40, -230), 0.35, Tween.TRANS_LINEAR).finished
	sfx("slide_up")
	slow(0.35)
	go(r, Vector2(-1700, 40), 0.6, Tween.TRANS_LINEAR)
	look(Vector2(150, -460), 1.5, 0.35)
	hop(tk, Vector2(420, -320), 260, 1.9)
	to(tk, "rotation", 0.1, 1.8)
	say(0.0)
	while speaking(): await get_tree().process_frame
	d.facing = -1
	d.expression = "bored"
	d.set_anim("offer")
	await say()
	slow(1.0)
	while tk.position.y < -322: await w(0.05)
	sfx("thud")
	shake(24)
	fx("dust", Vector2(420, -330), 22)
	look(Vector2(360, -330), 1.2, 0.6)
	await say()

var _ride: Array = []

func _process(dt: float) -> void:
	super(dt)
	if _ride.size() == 3 and is_instance_valid(_ride[0]):
		var m: Transform2D = _ride[0].transform
		_ride[1].position = m * Vector2(18, -52)
		_ride[2].position = m * Vector2(-66, -52)
		_ride[1].rotation = _ride[0].rotation
		_ride[2].rotation = _ride[0].rotation

func pogo() -> void:
	cut("track", Vector2(0, -260), 1.0)
	cars.clear()
	cars.append(p("big_carriage", 620, 40, 1.0, 0))
	moe = a("moe", -300, "stiff", "happy")
	var s_ := p("pogo", 0, 0, 1.1, 3)
	_pogo = s_
	say()
	for i in 5:
		sfx("boing", 0.9 + i * 0.07)
		moe.expression = "happy" if i < 4 else "sly"
		if i == 3:
			act(moe, "hold_up")
			moe.facing = 1
		await hop(moe, Vector2(-300 + (i + 1) * 45, -20), 240 + i * 24, 0.72).finished
		fx("dust", Vector2(moe.position.x, 20), 6)
	var tun := p("big_tunnel", 1500, 40, 1.0, 2)
	go(tun, Vector2(170, 40), 2.1, Tween.TRANS_LINEAR)
	say()
	for i in 2:
		sfx("boing", 1.3)
		await hop(moe, Vector2(-60, -20), 300, 0.75).finished
	moe.expression = "shock"
	sfx("boing", 1.4)
	hop(moe, Vector2(-70, -20), 760, 1.2)
	await w(0.55)
	_pogo = null
	create_tween().tween_property(s_, "position", Vector2(-800, 500), 0.6)
	sfx("bonk")
	sfx("crash", 0.8, -8)
	shake(36)
	fx("stars", Vector2(-20, -520), 18, 1.4)
	var flat := a("moe", 0, "stiff", "squash")
	moe.visible = false
	moe = flat
	cast["moe"] = flat
	flat.position = Vector2(150, -390)
	flat.scale = Vector2(1.15, 0.85)
	flat.z_index = 6
	while speaking(): await w(0.05)
	look(Vector2(150, -480), 1.7, 0.6)
	await w(0.3)
	await say()
	sfx("slide_down")
	await go(flat, Vector2(150, 40), 1.2).finished

var _pogo: Prop

func _physics_process(_dt: float) -> void:
	if is_instance_valid(_pogo) and is_instance_valid(moe): _pogo.position = moe.position + Vector2(0, -60)

func hook() -> void:
	var h := p("hook", 0, 0, 0.7, 5)
	hold(h, moe, "r", Vector2(0, -40))
	act(moe, "hold_up", "sly")
	await w(0.5)
	sfx("whoosh")
	act(moe, "point", "happy")
	drop(h)
	await hop(h, Vector2(-560, -330), 160, 0.5).finished
	sfx("ding")
	await say()
	cut("track", Vector2(-100, -300), 0.85)
	cars.clear()
	cars.append(p("big_carriage", 620, 50, 1.0, 1))
	var st := p("big_station", -1300, 60, 1.0, 1)
	moe = a("moe", -20, "fly", "shock")
	moe.position = Vector2(10, -60)
	sfx("creak", 0.5)
	shake(24)
	act(moe, "fall", "panic")
	hop(moe, Vector2(-60, -100), 60, 3.0)
	go(st, Vector2(-520, 60), 1.8)
	sfx("train_horn")
	var pas := person(-760, Pal.TEAL, "sit", 1.0, "tophat", "bored")
	pas.z_index = 3
	var bench := p("seat", -768, 0, 1.0, 2)
	go(bench, Vector2(-648, -4), 1.8)
	go(pas, Vector2(-640, 44), 1.8)
	await w(1.0)
	await say()
	look(Vector2(-440, -300), 1.2, 0.7)
	for i in 4: fx("dust", Vector2(-760 + i * 160, 60), 10, 1.2)
	sfx("ding", 0.8)
	await w(0.25)
	sfx("ding", 0.65)
	await say()
	sfx("rattle", 0.7, -8)
	await w(0.6)
