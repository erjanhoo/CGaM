extends RefCounted

const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const GOLD := Color("#d0a367")
const IVORY := Color("#efe6d6")
const MUTED := Color("#b8ad9c")
const EDGE := Color("#715943")
const SURFACE := Color("#17171c")
const HUD_ORIGIN := Vector2(20, 20)
const HUD_WIDTH := 204.0
const HUD_GAP := 4.0
const SANITY_HEIGHT := 40.0
const LANTERN_HEIGHT := 27.0
const HUD_GOLD := Color("#af834d")
const HUD_INK := Color("#ebe0c7")
const HUD_SURFACE := Color("#14131aee")


static func draw_hud_frame(panel: Control, border := HUD_GOLD) -> void:
	panel.draw_rect(Rect2(Vector2(3, 3), panel.size), Color("#090b13af"))
	panel.draw_rect(Rect2(Vector2.ZERO, panel.size), HUD_SURFACE)
	panel.draw_rect(Rect2(Vector2.ONE, panel.size - Vector2(2, 2)), border, false, 1.5)


static func frame(fill: Color, border: Color, inset := 0.0, radius := 3) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, inset)
	return style


static func label(value: String, font_size: int, ink: Color = IVORY) -> Label:
	var result := Label.new()
	result.text = value
	result.add_theme_font_override("font", FONT)
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", ink)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


static func button(control: Button, font_size := 17) -> void:
	control.add_theme_font_override("font", FONT)
	control.add_theme_font_size_override("font_size", font_size)
	control.add_theme_color_override("font_color", IVORY)
	control.add_theme_color_override("font_hover_color", IVORY)
	control.add_theme_color_override("font_pressed_color", IVORY)
	control.add_theme_color_override("font_focus_color", IVORY)
	control.add_theme_color_override("font_disabled_color", MUTED)
	control.add_theme_stylebox_override("normal", frame(Color("#1c1a1e"), EDGE, 8.0))
	control.add_theme_stylebox_override("hover", frame(Color("#34291f"), GOLD, 8.0))
	control.add_theme_stylebox_override("pressed", frame(Color("#463320"), GOLD, 8.0))
	control.add_theme_stylebox_override("hover_pressed", frame(Color("#4d3823"), GOLD, 8.0))
	control.add_theme_stylebox_override("disabled", frame(Color("#1a191d"), Color("#403733"), 8.0))
	var focus := frame(Color.TRANSPARENT, Color("#f0d0a0"), 0.0)
	focus.set_border_width_all(2)
	control.add_theme_stylebox_override("focus", focus)
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func scrollbar(scroll: ScrollContainer) -> void:
	var bar := scroll.get_v_scroll_bar()
	bar.add_theme_stylebox_override("scroll", frame(Color("#17171c"), Color("#42372c"), 4.0))
	bar.add_theme_stylebox_override("grabber", frame(Color("#876545"), EDGE, 4.0))
	bar.add_theme_stylebox_override("grabber_highlight", frame(GOLD, EDGE, 4.0))
	bar.add_theme_stylebox_override("grabber_pressed", frame(GOLD.lightened(0.2), EDGE, 4.0))


static func slider(control: HSlider) -> void:
	control.add_theme_stylebox_override("slider", frame(Color("#2d2827"), EDGE, 4.0))
	control.add_theme_stylebox_override("grabber_area", frame(Color("#b28450"), EDGE, 4.0))
	control.add_theme_stylebox_override("grabber_area_highlight", frame(GOLD, EDGE, 4.0))
	control.add_theme_icon_override("grabber", _thumb(GOLD))
	control.add_theme_icon_override("grabber_highlight", _thumb(Color("#ffe3b6")))


static func _thumb(tint: Color) -> ImageTexture:
	var icon := Image.create_empty(15, 21, false, Image.FORMAT_RGBA8)
	icon.fill(Color.TRANSPARENT)
	icon.fill_rect(Rect2i(0, 1, 15, 19), Color("#493321"))
	icon.fill_rect(Rect2i(1, 0, 13, 21), tint)
	icon.fill_rect(Rect2i(3, 3, 9, 15), Color("#544130"))
	return ImageTexture.create_from_image(icon)
