extends Button

const UI = preload("res://menu/interface_style.gd")
const Catalog = preload("res://story/evidence_catalog.gd")

var kind: StringName
var tint: Color


func setup(card: Dictionary) -> void:
	kind = card.kind
	var source: Array = Catalog.TYPES[kind]
	tint = source[1]
	text = card.title
	tooltip_text = "%s · %s" % [source[0], card.detail]
	toggle_mode = true
	UI.button(self)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		add_theme_color_override(state, Color.TRANSPARENT)
	add_theme_stylebox_override("normal", UI.frame(Color("#25242a"), tint.darkened(0.59), 0.0))
	add_theme_stylebox_override("hover", UI.frame(Color("#302d32"), tint, 0.0))
	add_theme_stylebox_override("pressed", UI.frame(Color("#3c3228"), tint, 0.0))
	add_theme_stylebox_override("hover_pressed", UI.frame(Color("#3c3228"), tint, 0.0))
	var layout := VBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override("separation", 3)
	add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 10
	layout.offset_right = -10
	layout.offset_top = 10
	layout.offset_bottom = -7
	var badge := UI.label(source[0], 12, tint)
	badge.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	layout.add_child(badge)
	var name_label := UI.label(card.title, 19)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(name_label)
	var detail := UI.label(card.detail, 14, UI.MUTED)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(detail)


func _draw() -> void:
	if kind == &"":
		return
	var origin := Vector2(size.x - 28.0, 12.0)
	match kind:
		&"object":
			var tail := PackedVector2Array([origin, origin + Vector2(4, 0), origin + Vector2(7, 4),
				origin + Vector2(14, 1), origin + Vector2(14, 8), origin + Vector2(3, 8), origin + Vector2(1, 5)])
			draw_colored_polygon(tail, tint)
			draw_rect(Rect2(origin + Vector2(11, 4), Vector2(1, 1)), Color("#26252a"))
		&"document":
			draw_rect(Rect2(origin + Vector2(3, -2), Vector2(11, 13)), tint, false, 1)
			for delta in [2, 5, 8]:
				draw_rect(Rect2(origin + Vector2(6, delta), Vector2(5, 1)), tint)
		&"trace":
			var spiral := PackedVector2Array([origin + Vector2(7, 4), origin + Vector2(10, 4),
				origin + Vector2(10, 8), origin + Vector2(4, 8), origin + Vector2(4, 1),
				origin + Vector2(13, 1), origin + Vector2(13, 11), origin + Vector2(1, 11)])
			draw_polyline(spiral, tint, 1.5)
		&"memory":
			draw_polyline(PackedVector2Array([origin + Vector2(8, -2), origin + Vector2(14, 4),
				origin + Vector2(8, 10), origin + Vector2(2, 4), origin + Vector2(8, -2)]), tint, 1.5)
