extends Node
## The scene flow: intro, choice, result, then the next scene, a retry or an ending.
signal state_changed(state: int)
enum {MENU, INTRO, CHOOSE, RESULT, PANEL}

var state := MENU
var scene := {}
var result := {}
var time_left := 0.0
var show_speed := 1.0       ## tests raise this
var replaying := false
var stage: Node2D
var hud: Hud
var menus: Menus
var chaos: Chaos
var current: Show
var _opening := ""         ## the mission whose opening is playing
var _held := 0.0
var _seen_id := ""
var _skip_to: Callable
const QUIPS := [
	"A strong start.", "The cats are taking notes.", "Moe gets a plaster.", "The goose is not surprised.", "A new personal best.",
	"Saved for the family album.", "Amma says eat something.", "The parrot told everyone.", "Still faster than the queue.",
	"The judges want a refund.", "Somewhere, a goose is laughing.", "Practice makes... this.", "The kottu is getting cold.",
	"Moe calls this research.", "Even the door saw that.", "Bold. Wrong, but bold.",
]
const TRACKS := {
	"m1_s1": "market", "m1_s2": "goose", "m1_s3": "sneak", "m1_s4": "market", "m1_s5": "kitchen", "m1_s6": "warm", "m1_s7": "sneak",
	"m2_s1": "train", "m2_s2": "sneak", "m2_s3": "lullaby", "m2_s4": "warm", "m2_s5": "goose", "m2_s6": "chase", "m2_s7": "robot", "m2_s8": "baron",
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	stage = Node2D.new()
	stage.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(stage)
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	hud = Hud.new()
	layer.add_child(hud)
	hud.chosen.connect(choose)
	var silly := CanvasLayer.new()
	silly.layer = 12
	add_child(silly)
	chaos = Chaos.new()
	chaos.process_mode = Node.PROCESS_MODE_PAUSABLE
	silly.add_child(chaos)
	state_changed.connect(chaos.on_state)
	var top := CanvasLayer.new()
	top.layer = 20
	add_child(top)
	menus = Menus.new()
	menus.main = self
	top.add_child(menus)
	menus.apply_window()
	go_menu()
	if "--selfcheck" in OS.get_cmdline_user_args():
		var c: Node = load("res://scripts/core/self_check.gd").new()
		add_child(c)
		c.run.call_deferred(self)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: leave()

var _leaving := false
func leave() -> void:
	if _leaving: return
	_leaving = true
	stop_show()
	await Sound.hush()
	get_tree().quit()

func _set_state(s: int) -> void:
	state = s
	_held = 0.0
	state_changed.emit(s)

func _process(dt: float) -> void:
	if get_tree().paused: return
	if state == CHOOSE and time_left > 0.0:
		var before := time_left
		time_left -= dt
		if ceilf(before) != ceilf(time_left): Sound.effect("tick" if time_left > 3.0 else "ding", self, 1.0, -6.0)
		hud.set_timer(maxf(time_left, 0.0) / float(scene.timer))
		Sound.rush(1.0 - maxf(time_left, 0.0) / float(scene.timer))
		if time_left <= 0.0: choose(scene.too_slow.id)
	if state in [INTRO, RESULT]:
		var can := Save.seen(_seen_id)
		_held = _held + dt if can and Input.is_key_pressed(KEY_SPACE) else 0.0
		hud.set_skip(can, clampf(_held / 0.5, 0.0, 1.0))
		if _held >= 0.5: skip()

## Clicking on a character while choosing makes them jump.
func _input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	if state != CHOOSE or get_tree().paused or not is_instance_valid(current): return
	if e.position.y > get_viewport().get_visible_rect().size.y * 0.62: return
	var at: Vector2 = current.get_canvas_transform().affine_inverse() * e.position
	var best: Actor = null
	for n: Node in current.world.get_children():
		if n is Actor and n.visible:
			var d: Vector2 = at - n.position
			if absf(d.x) < 95.0 * absf(n.scale.x) and d.y < 30.0 and d.y > -340.0 * absf(n.scale.y):
				if best == null or absf(d.x) < absf(at.x - best.position.x): best = n
	if best: chaos.poke(best, current)

func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	if e.keycode == KEY_ESCAPE and state != MENU:
		menus.toggle_pause()
	elif state == CHOOSE and not get_tree().paused:
		var n: int = e.keycode - KEY_1
		if e.keycode >= KEY_KP_1 and e.keycode <= KEY_KP_5: n = e.keycode - KEY_KP_1
		if n >= 0 and n < scene.options.size(): choose(scene.options[n].id)

# ---------- shows ----------

func stop_show() -> void:
	if is_instance_valid(current):
		stage.remove_child(current)
		current.queue_free()
	current = null
	_opening = ""
	Sound.speaking = 0
	Engine.time_scale = 1.0

func _play(file: String, routine: String, ids: Array, seen_id: String, done: Callable) -> void:
	stop_show()
	hud.clear()
	_seen_id = seen_id
	var show: Show = load("res://scripts/stage/shows/%s.gd" % file).new()
	show.fast = show_speed
	current = show
	stage.add_child(show)
	_skip_to = done
	show.subtitle.connect(hud.show_line)
	show.subtitle_end.connect(hud.hide_line)
	show.bang.connect(chaos.word)
	show.finished.connect(func() -> void:
		if show == current:
			Save.mark_seen(seen_id)
			done.call())
	show.run("set_stage", routine, ids)

func skip() -> void:
	if not state in [INTRO, RESULT]: return
	var done := _skip_to
	done.call()

# ---------- flow ----------

func go_menu() -> void:
	get_tree().paused = false
	stop_show()
	hud.clear()
	replaying = false
	_set_state(MENU)
	Sound.music("menu")
	menus.open_main()

func start_mission(id: String) -> void:
	menus.close()
	get_tree().paused = false
	replaying = false
	var m := Story.mission(id)
	if id == "m2":
		var how: String = Save.data.last_m1_ending.trim_prefix("m1_s7_")
		var pick: Dictionary = m.openings[0]
		for o: Dictionary in m.openings:
			if o.after == how: pick = o
		_set_state(INTRO)
		Sound.music("warm" if how == "share" else "baron")
		_play("m2_open", pick.id.trim_prefix("m2_open_"), pick.lines, pick.id, start_scene.bind(m.scenes[0].id, true))
		_opening = id
	else:
		start_scene(m.scenes[0].id, true)

func start_scene(id: String, with_intro: bool) -> void:
	menus.close()
	get_tree().paused = false
	replaying = false
	scene = Story.scenes[id]
	result = {}
	Humanoid.plasters = clampi(int(Save.data.fails) / 3, 0, 4)
	Sound.rush(0.0)
	Save.data.resume = id
	Save.store()
	Sound.music(TRACKS.get(id, "market"))
	if with_intro:
		_set_state(INTRO)
		_play(id, "intro", scene.intro.lines, id + "_intro", offer)
	else:
		offer()

func offer() -> void:
	# The stage is rebuilt in its waiting position, so a skipped or finished intro looks the same.
	stop_show()
	var show: Show = load("res://scripts/stage/shows/%s.gd" % scene.id).new()
	current = show
	stage.add_child(show)
	show.set_stage()
	show.frame(show._cam_base + Vector2(0, 165), show.cam.zoom.x * 0.93)
	hud.show_cards(scene)
	time_left = float(scene.timer) if scene.timer > 0 and not Save.setting("no_timer") else 0.0
	hud.set_timer(1.0 if time_left > 0.0 else -1.0)
	_set_state(CHOOSE)

## Only the first call in a scene counts, however fast the player clicks.
func choose(id: String) -> void:
	if state != CHOOSE or get_tree().paused: return
	_set_state(RESULT)
	time_left = 0.0
	Sound.rush(0.3)          # the music runs a little faster while things go wrong
	result = Story.results[id]
	Sound.effect("click", self)
	_play(scene.id, id.trim_prefix(scene.id + "_"), result.lines, id, _result_done)

func _result_done() -> void:
	if state != RESULT: return
	_set_state(PANEL)
	stop_or_freeze()
	if replaying:
		go_menu()
		menus.open_gallery()
		return
	match result.result:
		"works": start_scene(result.next, true)
		"ending":
			Save.data.resume = ""
			if scene.mission == "m1": Save.data.last_m1_ending = result.id
			Save.find_result(result.id)
			Sound.effect("fanfare", self)
			chaos.judges(true)
			var next := [["Next mission", start_mission.bind("m2"), Pal.CHILLI], ["Menu", go_menu, Pal.TEAL_DARK]] if scene.mission == "m1" else [["Menu", go_menu, Pal.CHILLI]]
			next.append(["Try another", start_scene.bind(scene.id, false), Pal.TEAL_DARK])
			hud.show_result("Ending found!", result.title, result.joke, next, Pal.TEAL)
		_:
			Save.data.fails = int(Save.data.fails) + 1
			Save.find_result(result.id)
			Sound.tape_stop()
			Sound.effect("fail_" + "abcd"[randi() % 4], self, 1.0, -3.0)
			chaos.judges(false)
			hud.show_result("Fail number %d!  %s" % [Save.data.fails, QUIPS[(int(Save.data.fails) - 1) % QUIPS.size()]], result.title, result.joke, [["Try again", start_scene.bind(scene.id, false), Pal.CHILLI], ["Menu", go_menu, Pal.TEAL_DARK]])

## Leaves the last picture on screen behind the result panel, but stops its voices.
func stop_or_freeze() -> void:
	if is_instance_valid(current):
		current.process_mode = Node.PROCESS_MODE_DISABLED
	Sound.speaking = 0
	Engine.time_scale = 1.0

func replay(id: String) -> void:
	menus.close()
	get_tree().paused = false
	scene = Story.scenes[Story.owner_scene[id]]
	result = Story.results[id]
	replaying = true
	_set_state(RESULT)
	_play(scene.id, id.trim_prefix(scene.id + "_"), result.lines, id, _result_done)

func restart_scene() -> void:
	get_tree().paused = false
	if _opening != "": start_mission(_opening)
	elif replaying and not result.is_empty(): replay(result.id)
	elif scene.is_empty(): go_menu()
	else: start_scene(scene.id, false)
