class_name Menus
extends Control
## Main menu, mission select, gallery, settings, credits and pause.
var main: Node
var page := ""
var _body: Control
var _back: Callable

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func close() -> void:
	page = ""
	if is_instance_valid(_body):
		_body.visible = false      # so a second fast click cannot reach it
		_body.queue_free()
	_body = null

func _sheet(name_: String, see_through := false) -> VBoxContainer:
	close()
	page = name_
	_body = Control.new()
	_body.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_body)
	if see_through:
		var shade := ColorRect.new()
		shade.color = Color(Pal.INK, 0.8)
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		_body.add_child(shade)
	else:
		_body.add_child(MenuArt.new())
		if name_ != "main":
			var dim := ColorRect.new()
			dim.color = Color(Pal.INK, 0.62)
			dim.set_anchors_preset(Control.PRESET_FULL_RECT)
			_body.add_child(dim)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	_body.add_child(mid)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	mid.add_child(box)
	return box

func _focus(n: Control) -> void:
	n.grab_focus.call_deferred()

func open_main() -> void:
	var box := _sheet("main")
	(box.get_parent() as Control).anchor_right = 0.52
	var t := UiKit.label("Moe and the\nLast Kottu", 92, Pal.CREAM)
	t.add_theme_constant_override("outline_size", 24)
	t.add_theme_color_override("font_outline_color", Pal.INK)
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	box.add_child(t)
	var hold := VBoxContainer.new()
	hold.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hold.add_theme_constant_override("separation", 13)
	box.add_child(hold)
	var first: Button
	if Save.data.resume in Story.scenes:
		first = UiKit.button("Continue", func() -> void: main.start_scene(Save.data.resume, true), Pal.LANTERN)
		hold.add_child(first)
	var play := UiKit.button("Play", open_missions)
	hold.add_child(play)
	hold.add_child(UiKit.button("Gallery", open_gallery, Pal.TEAL_DARK))
	hold.add_child(UiKit.button("Settings", open_settings, Pal.TEAL_DARK))
	hold.add_child(UiKit.button("Credits", open_credits, Pal.TEAL_DARK))
	hold.add_child(UiKit.button("Quit", func() -> void: get_tree().quit(), Pal.PLUM_LIGHT))
	_focus(first if first else play)
	if Save.notice != "":
		var n := UiKit.label(Save.notice, 26, Pal.INK)
		n.add_theme_stylebox_override("normal", UiKit.box(Pal.GLOW, 14))
		n.custom_minimum_size.x = 720
		box.add_child(n)

func open_missions() -> void:
	var box := _sheet("missions", false)
	box.add_child(UiKit.label("Choose a mission", 64))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	box.add_child(row)
	var first: Button
	for m: Dictionary in Story.missions:
		var open := Save.mission_open(m.id)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiKit.box(Pal.CREAM, 30, 8, Pal.INK, 34))
		var col := VBoxContainer.new()
		col.custom_minimum_size = Vector2(600, 430)
		col.add_theme_constant_override("separation", 20)
		card.add_child(col)
		col.add_child(UiKit.label("Mission " + m.id.trim_prefix("m"), 30, Pal.CHILLI))
		col.add_child(UiKit.label(m.title, 52, Pal.INK))
		var blurb := UiKit.label(m.blurb if open else "Finish Mission 1 with any ending to unlock this mission.", 28, Pal.PLUM_MID)
		blurb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		col.add_child(blurb)
		var b := UiKit.button("Play" if open else "Locked", main.start_mission.bind(m.id))
		b.disabled = not open
		col.add_child(b)
		if first == null: first = b
		row.add_child(card)
	_add_back(box, open_main)
	_focus(first)

func _add_back(box: Control, where: Callable) -> void:
	_back = where
	var b := UiKit.button("Back", where, Pal.PLUM_LIGHT, 32, 300)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(b)

func open_gallery() -> void:
	var box := _sheet("gallery")
	var got := 0
	for id in Story.gallery: if Save.has(id): got += 1
	box.add_child(UiKit.label("Gallery  %d / %d" % [got, Story.gallery.size()], 56))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1500, 720)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	box.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	scroll.add_child(grid)
	var first: Button
	for id in Story.gallery:
		var r: Dictionary = Story.results[id]
		var found := Save.has(id)
		var tone: Color = {"ending": Pal.TEAL, "slow": Pal.BRASS}.get(r.result, Pal.CHILLI)
		var b := UiKit.button("", main.replay.bind(id), Pal.CREAM if found else Pal.PLUM, 24, 354)
		b.custom_minimum_size.y = 214
		b.disabled = not found
		b.add_theme_stylebox_override("normal", UiKit.box(Pal.CREAM, 20, 7, tone, 10))
		b.add_theme_stylebox_override("disabled", UiKit.box(Pal.PLUM, 20, 5, Pal.PLUM_LIGHT, 10))
		var col := VBoxContainer.new()
		col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(col)
		var kind: String = {"ending": "ENDING", "slow": "TOO SLOW"}.get(r.result, "FAIL")
		for part: Array in ([[kind, 18, tone.darkened(0.25)], [r.title, 29, Pal.INK], [r.joke, 21, Pal.PLUM_MID]] if found else [[kind, 18, Pal.CREAM_DARK], ["?", 40, Pal.CREAM], [r.hint, 22, Pal.CREAM_DARK]]):
			var l := UiKit.label(part[0], part[1], part[2])
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			col.add_child(l)
		grid.add_child(b)
		if found and first == null: first = b
	_add_back(box, open_main)
	_focus(first if first else box.get_child(-1))

func open_settings() -> void:
	var paused := page == "pause"
	var box := _sheet("settings", paused)
	box.add_child(UiKit.label("Settings", 60))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.box(Pal.CREAM, 30, 8, Pal.INK, 34))
	box.add_child(panel)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 60)
	grid.add_theme_constant_override("v_separation", 16)
	panel.add_child(grid)
	for q: Array in [["master", "All sound"], ["voice", "Voices"], ["music", "Music"], ["effects", "Effects"]]:
		grid.add_child(_row_label(q[1]))
		var s := HSlider.new()
		s.max_value = 1.0
		s.step = 0.05
		s.value = Save.setting(q[0])
		s.custom_minimum_size = Vector2(460, 50)
		s.add_theme_stylebox_override("slider", UiKit.box(Pal.PLUM_LIGHT, 8, 0, Pal.INK, 7))
		s.add_theme_stylebox_override("grabber_area", UiKit.box(Pal.CHILLI, 8, 0, Pal.INK, 7))
		s.add_theme_stylebox_override("grabber_area_highlight", UiKit.box(Pal.LANTERN, 8, 0, Pal.INK, 7))
		for part: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
			s.add_theme_icon_override(part, UiKit.knob(Pal.CREAM if part == "grabber" else Pal.GLOW))
		s.value_changed.connect(func(v: float) -> void: Save.set_setting(q[0], v))
		grid.add_child(s)
		if q[0] == "master": _focus(s)
	for q: Array in [["subtitles", "Subtitles"], ["no_timer", "No timer"], ["reduced", "Less shaking and flashing"], ["fullscreen", "Fullscreen"]]:
		grid.add_child(_row_label(q[1]))
		var b := UiKit.button("", func() -> void: pass, Pal.TEAL_DARK, 26, 200)
		b.text = "On" if Save.setting(q[0]) else "Off"
		b.pressed.connect(func() -> void:
			Save.set_setting(q[0], not Save.setting(q[0]))
			b.text = "On" if Save.setting(q[0]) else "Off"
			if q[0] == "fullscreen": apply_window())
		grid.add_child(b)
	grid.add_child(_row_label("Subtitle size"))
	var names := ["Small", "Medium", "Large"]
	var z := UiKit.button("", func() -> void: pass, Pal.TEAL_DARK, 26, 200)
	z.text = names[int(Save.setting("subtitle_size"))]
	z.pressed.connect(func() -> void:
		Save.set_setting("subtitle_size", (int(Save.setting("subtitle_size")) + 1) % 3)
		z.text = names[int(Save.setting("subtitle_size"))])
	grid.add_child(z)
	_add_back(box, open_pause if paused else open_main)

func _row_label(text: String) -> Label:
	var l := UiKit.label(text, 32, Pal.INK, false)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l

func open_credits() -> void:
	var box := _sheet("credits")
	box.add_child(UiKit.label("Credits", 60))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.box(Pal.CREAM, 30, 8, Pal.INK, 34))
	box.add_child(panel)
	var l := UiKit.label(FileAccess.get_file_as_string("res://data/credits.txt"), 27, Pal.INK)
	l.custom_minimum_size = Vector2(1100, 0)
	panel.add_child(l)
	_add_back(box, open_main)
	_focus(box.get_child(-1))

func open_pause() -> void:
	get_tree().paused = true
	var box := _sheet("pause", true)
	box.add_child(UiKit.label("Paused", 76))
	var first := UiKit.button("Carry on", toggle_pause)
	box.add_child(first)
	box.add_child(UiKit.button("Restart scene", main.restart_scene, Pal.TEAL_DARK))
	box.add_child(UiKit.button("Settings", open_settings, Pal.TEAL_DARK))
	box.add_child(UiKit.button("Main menu", main.go_menu, Pal.PLUM_LIGHT))
	_focus(first)

func toggle_pause() -> void:
	if get_tree().paused:
		close()
		get_tree().paused = false
		main.hud.refocus()
	else:
		open_pause()

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e.keycode == KEY_ESCAPE and page in ["missions", "gallery", "settings", "credits"]:
		get_viewport().set_input_as_handled()
		_back.call()

func apply_window() -> void:
	if DisplayServer.get_name() == "headless": return
	var full: bool = Save.setting("fullscreen")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
