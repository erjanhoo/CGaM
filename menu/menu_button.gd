extends Button

const Typography = preload("res://menu/menu_type.gd")
const BUTTON_SHADER = preload("res://menu/menu_button_art.gdshader")

var surface: ShaderMaterial
var motion: Tween
var caption: Label


func configure(title: String, art: Texture2D, area: Rect2, highlighted_art: bool = false) -> void:
	# Keep native text available to accessibility tools and draw the Russian caption above the frame.
	text = title
	add_theme_font_size_override("font_size", 1)
	for item in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(item, StyleBoxEmpty.new())
	for item in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color",
			"font_focus_color", "font_disabled_color", "font_outline_color"]:
		add_theme_color_override(item, Color.TRANSPARENT)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var atlas := AtlasTexture.new()
	atlas.atlas = art
	atlas.region = area
	atlas.filter_clip = true
	surface = ShaderMaterial.new()
	surface.shader = BUTTON_SHADER
	var art_size := art.get_size()
	surface.set_shader_parameter("crop", Vector4(area.position.x / art_size.x, area.position.y / art_size.y,
			area.size.x / art_size.x, area.size.y / art_size.y))
	surface.set_shader_parameter("baked_highlight", highlighted_art)
	surface.set_shader_parameter("frame_only", true)

	var graphic := TextureRect.new()
	graphic.texture = atlas
	graphic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	graphic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	graphic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	graphic.material = surface
	add_child(graphic)
	graphic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption = Label.new()
	caption.text = title
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.clip_text = true
	caption.add_theme_font_override("font", Typography.face())
	add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.offset_left = 6.0
	caption.offset_right = -6.0
	mouse_entered.connect(refresh)
	mouse_exited.connect(refresh)
	focus_entered.connect(refresh)
	focus_exited.connect(refresh)
	resized.connect(_size_changed)
	button_down.connect(_press_in)
	button_up.connect(_press_out)
	_size_changed()
	refresh()


func set_available(value: bool) -> void:
	disabled = not value
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if value else Control.CURSOR_ARROW
	refresh()


func refresh() -> void:
	var mode := 0
	if disabled:
		mode = 3
	elif button_pressed:
		mode = 2
	elif is_hovered() or has_focus():
		mode = 1
	if surface:
		surface.set_shader_parameter("tone", mode)
	if caption:
		var ink := Color("#8f816d") if disabled else Color("#f5e2c1")
		caption.add_theme_color_override("font_color", ink)
	queue_redraw()


func _draw() -> void:
	if disabled or not (button_pressed or is_hovered() or has_focus()):
		return
	var edge_x := size.x * 0.024
	var edge_y := size.y * 0.13
	var left := size.x * 0.008
	var top := size.y * 0.035
	var right := size.x - left
	var bottom := size.y - top
	var fill := Color("#70502d") if button_pressed else Color("#483626")
	draw_colored_polygon(PackedVector2Array([
		Vector2(edge_x, top), Vector2(right - edge_x, top), Vector2(right - edge_x, edge_y),
		Vector2(right, edge_y), Vector2(right, bottom - edge_y), Vector2(right - edge_x, bottom - edge_y),
		Vector2(right - edge_x, bottom), Vector2(edge_x, bottom), Vector2(edge_x, bottom - edge_y),
		Vector2(left, bottom - edge_y), Vector2(left, edge_y), Vector2(edge_x, edge_y),
	]), fill)


func _press_in() -> void:
	refresh()
	_animate_scale(Vector2(0.985, 0.94), 0.055)


func _press_out() -> void:
	refresh()
	_animate_scale(Vector2.ONE, 0.11)


func _animate_scale(target: Vector2, seconds: float) -> void:
	if motion and motion.is_running():
		motion.kill()
	motion = create_tween()
	motion.tween_property(self, "scale", target, seconds).set_trans(Tween.TRANS_SINE)


func _size_changed() -> void:
	pivot_offset = size * 0.5
	if caption:
		caption.add_theme_font_size_override("font_size", maxi(8, roundi(size.y * 0.49)))
	queue_redraw()
