class_name OptionCard
extends Button
## One big option card: icon, name and number key.
var icon_prop: Prop
var _hover := 0.0

static func make(option: Dictionary, number: int) -> OptionCard:
	var c := OptionCard.new()
	c.custom_minimum_size = Vector2(300, 318)
	c.focus_mode = Control.FOCUS_ALL
	c.add_theme_stylebox_override("normal", UiKit.box(Pal.CREAM, 26, 7, Pal.INK))
	c.add_theme_stylebox_override("hover", UiKit.box(Pal.WHITE, 26, 9, Pal.LANTERN))
	c.add_theme_stylebox_override("pressed", UiKit.box(Pal.CREAM_DARK, 26, 9, Pal.CHILLI))
	c.add_theme_stylebox_override("focus", UiKit.box(Color.TRANSPARENT, 26, 9, Pal.LANTERN))
	var patch := Panel.new()
	patch.add_theme_stylebox_override("panel", UiKit.box(Pal.PLUM_MID, 18))
	patch.position = Vector2(20, 20)
	patch.size = Vector2(260, 184)
	patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	patch.clip_contents = true
	c.add_child(patch)
	c.icon_prop = Prop.new()
	c.icon_prop.kind = option.icon
	c.icon_prop.position = Vector2(130, 94)
	c.icon_prop.scale = Vector2.ONE * 0.84
	c.icon_prop.level = 0.25
	patch.add_child(c.icon_prop)
	var l := UiKit.label(option.name, 29, Pal.INK)
	l.position = Vector2(16, 208)
	l.size = Vector2(268, 100)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(l)
	var badge := UiKit.label(str(number), 26, Pal.WHITE)
	badge.add_theme_stylebox_override("normal", UiKit.box(Pal.CHILLI, 24, 4, Pal.INK, 2))
	badge.position = Vector2(-12, -12)
	badge.size = Vector2(50, 48)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(badge)
	c.mouse_entered.connect(c.grab_focus)
	c.focus_entered.connect(func() -> void: Sound.effect("hover", c, 1.0, -8.0))
	return c

func _process(dt: float) -> void:
	_hover = move_toward(_hover, 1.0 if has_focus() else 0.0, dt * 7.0)
	pivot_offset = size * 0.5
	scale = Vector2.ONE * (1.0 + _hover * 0.05)
	icon_prop.rotation = sin(Time.get_ticks_msec() * 0.006) * 0.09 * _hover
	icon_prop.scale = Vector2.ONE * (0.84 + _hover * 0.1)
