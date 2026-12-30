class_name Hud
extends Control
## Everything drawn over the stage while playing: subtitles, cards, timer, skip hint, result panel.
signal chosen(option_id: String)

var _sub: PanelContainer
var _sub_text: RichTextLabel
var _cards: HBoxContainer
var _title: Label
var _timer: ProgressBar
var _skip: Label
var _panel: Control
var _read_time := 0.0      ## how much longer the subtitle must stay to be readable
var _line_over := false

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	_sub = PanelContainer.new()
	_sub.add_theme_stylebox_override("panel", UiKit.box(Color(Pal.INK, 0.86), 18, 0, Pal.CREAM, 14))
	_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub.visible = false
	add_child(_sub)
	_sub_text = RichTextLabel.new()
	_sub_text.bbcode_enabled = true
	_sub_text.fit_content = true
	_sub_text.scroll_active = false
	_sub_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_text.add_theme_font_override("normal_font", UiKit.bold())
	_sub_text.add_theme_font_override("bold_font", UiKit.bold())
	_sub_text.add_theme_color_override("default_color", Pal.WHITE)
	_sub.add_child(_sub_text)
	_title = UiKit.label("", 40, Pal.CREAM)
	_title.add_theme_constant_override("outline_size", 14)
	_title.add_theme_color_override("font_outline_color", Pal.INK)
	_title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_title.offset_top = 26
	_title.visible = false
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title)
	_timer = ProgressBar.new()
	_timer.show_percentage = false
	_timer.max_value = 1.0
	_timer.step = 0.001
	_timer.add_theme_stylebox_override("background", UiKit.box(Pal.INK, 16, 4, Pal.CREAM, 0))
	_timer.visible = false
	_timer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_timer)
	_skip = UiKit.label("Hold SPACE to skip", 26, Pal.CREAM)
	_skip.add_theme_stylebox_override("normal", UiKit.box(Color(Pal.INK, 0.75), 14, 0, Pal.CREAM, 10))
	_skip.autowrap_mode = TextServer.AUTOWRAP_OFF
	_skip.visible = false
	_skip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_skip)

func _process(dt: float) -> void:
	if not get_tree().paused: _read_time -= dt
	if _line_over and _read_time <= 0.0: _sub.visible = false
	_timer.size = Vector2(620, 32)
	_timer.position = Vector2((size.x - 620) * 0.5, 100)
	_skip.position = Vector2(size.x - _skip.size.x - 30, 30)
	if _sub.visible: _place_sub()

func _place_sub() -> void:
	var wide := minf(size.x - 160.0, 1240.0)
	_sub_text.custom_minimum_size.x = wide - 28.0
	_sub.custom_minimum_size.x = wide
	_sub.size = Vector2(wide, 0)
	_sub.position = Vector2((size.x - wide) * 0.5, size.y - _sub.size.y - 38)

# ---------- subtitles ----------

func show_line(line: Dictionary, _secs := 0.0) -> void:
	if not Save.setting("subtitles"): return
	var px: int = [30, 38, 50][int(Save.setting("subtitle_size"))]
	_sub_text.add_theme_font_size_override("normal_font_size", px)
	_sub_text.add_theme_font_size_override("bold_font_size", px)
	var tone: Color = {"moe": Pal.TEAL.lightened(0.25), "narrator": Pal.GLOW, "clang": Color("ff8d85"), "bland": Color("c9c9cc")}.get(line.character, Pal.LANTERN)
	_sub_text.text = "[center][color=#%s]%s:[/color] %s[/center]" % [tone.to_html(false), Story.NAMES.get(line.character, line.character), line.text]
	_sub.visible = true
	_line_over = false
	_read_time = clampf(0.5 + line.text.split(" ").size() * 0.22, 1.2, 4.0)
	_place_sub()

func hide_line() -> void:
	_line_over = true

# ---------- choices ----------

func show_cards(scene: Dictionary) -> void:
	clear()
	_title.text = "What should Moe do?"
	_title.visible = true
	_cards = HBoxContainer.new()
	_cards.add_theme_constant_override("separation", 32)
	_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cards.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_cards.offset_top = -368
	_cards.offset_bottom = -50
	add_child(_cards)
	var i := 0
	for o: Dictionary in scene.options:
		i += 1
		var c := OptionCard.make(o, i)
		c.pressed.connect(func() -> void: chosen.emit(o.id))
		_cards.add_child(c)
		c.modulate.a = 0.0
		var t := c.create_tween()
		t.tween_interval(i * 0.06)
		t.tween_property(c, "modulate:a", 1.0, 0.15)
	_cards.get_child(0).grab_focus.call_deferred()

func set_timer(part: float) -> void:
	_timer.visible = part >= 0.0
	if part < 0.0: return
	_timer.value = part
	var c := Pal.TEAL if part > 0.5 else (Pal.LANTERN if part > 0.25 else Pal.CHILLI)
	_timer.add_theme_stylebox_override("fill", UiKit.box(c, 14, 4, Pal.CREAM, 0))

func set_skip(on: bool, part := 0.0) -> void:
	_skip.visible = on
	_skip.modulate = Pal.CREAM.lerp(Pal.LANTERN, part)
	_skip.text = "Hold SPACE to skip" if part <= 0.0 else "Skipping" + ".".repeat(1 + int(part * 3))

# ---------- results ----------

## buttons: array of [text, Callable, colour]
func show_result(heading: String, title: String, joke: String, buttons: Array, tone := Pal.CHILLI) -> void:
	clear()
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	var shade := ColorRect.new()
	shade.color = Color(Pal.INK, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(shade)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(mid)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.box(Pal.CREAM, 36, 10, tone, 48))
	mid.add_child(card)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 860
	box.add_theme_constant_override("separation", 20)
	card.add_child(box)
	box.add_child(UiKit.label(heading, 32, tone.darkened(0.15)))
	box.add_child(UiKit.label(title, 74, Pal.INK))
	box.add_child(UiKit.label(joke, 36, Pal.PLUM_MID))
	var gap := Control.new()
	gap.custom_minimum_size.y = 14
	box.add_child(gap)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 26)
	box.add_child(row)
	for b: Array in buttons:
		row.add_child(UiKit.button(b[0], b[1], b[2], 36, 340))
	row.get_child(0).grab_focus.call_deferred()
	card.pivot_offset = Vector2(478, 260)
	card.scale = Vector2.ONE * 0.6
	card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Gives the keyboard back to the cards or buttons after the pause menu closes.
func refocus() -> void:
	for n: Node in [_cards, _panel]:
		if is_instance_valid(n):
			for b in n.find_children("*", "BaseButton", true, false):
				b.grab_focus.call_deferred()
				return

func clear() -> void:
	_sub.visible = false
	_title.visible = false
	_timer.visible = false
	_skip.visible = false
	for n: Node in [_cards, _panel]:
		if is_instance_valid(n):
			n.visible = false
			n.queue_free()
	_cards = null
	_panel = null
