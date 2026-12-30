class_name UiKit
extends RefCounted
## Shared look for menus, cards and text.
static var _bold: Font

static func bold() -> Font:
	if _bold == null:
		var f := FontVariation.new()
		f.base_font = ThemeDB.fallback_font
		f.variation_embolden = 0.9
		_bold = f
	return _bold

static func label(text: String, size := 34, c := Pal.CREAM, centre := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", bold())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if centre: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func box(c: Color, radius := 22, edge := 0, edge_colour := Pal.CREAM, pad := 18) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = c
	b.set_corner_radius_all(radius)
	b.set_border_width_all(edge)
	b.border_color = edge_colour
	b.set_content_margin_all(pad)
	b.anti_aliasing_size = 1.2
	return b

static func button(text: String, action: Callable, c := Pal.CHILLI, size := 36, width := 420.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, size * 2.1)
	b.add_theme_font_override("font", bold())
	b.add_theme_font_size_override("font_size", size)
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Pal.INK if c.get_luminance() > 0.45 else Pal.WHITE)
	b.add_theme_stylebox_override("normal", box(c, 24, 5, Pal.INK, 10))
	b.add_theme_stylebox_override("hover", box(c.lightened(0.16), 24, 5, Pal.CREAM, 10))
	b.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, 24, 6, Pal.GLOW, 10))
	b.add_theme_stylebox_override("pressed", box(c.darkened(0.2), 24, 5, Pal.CREAM, 10))
	b.add_theme_stylebox_override("disabled", box(Pal.GREY_DARK, 24, 5, Pal.INK, 10))
	b.pressed.connect(func() -> void:
		Sound.effect("click", b.get_tree().root)
		action.call())
	b.mouse_entered.connect(func() -> void: if not b.disabled: b.grab_focus())
	return b

static var _knobs := {}

## A round slider handle.
static func knob(c: Color) -> Texture2D:
	if not _knobs.has(c):
		var im := Image.create(38, 38, false, Image.FORMAT_RGBA8)
		for y in 38:
			for x in 38:
				var d := Vector2(x - 18.5, y - 18.5).length()
				var col := Pal.INK.lerp(c, clampf(13.5 - d, 0.0, 1.0))
				col.a = clampf(18.5 - d, 0.0, 1.0)
				im.set_pixel(x, y, col)
		_knobs[c] = ImageTexture.create_from_image(im)
	return _knobs[c]
