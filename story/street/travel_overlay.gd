extends CanvasLayer

const SCENE_FONT = preload("res://assets/fonts/LanaPixel.ttf")
const DOOR_PAUSE := 1.5
var hint := Label.new()
var black := ColorRect.new()
var warning: Label
var pressure: ProgressBar


func _ready() -> void:
	layer = 20
	add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	hint.offset_left = -346.0
	hint.offset_top = 20.0
	hint.offset_right = -20.0
	hint.offset_bottom = 67.0
	hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.add_theme_font_override("font", SCENE_FONT)
	hint.add_theme_font_size_override("font_size", 21)
	hint.add_theme_color_override("font_color", Color("#f2dfb9"))
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#161219ed")
	background.border_color = Color("#c99851")
	background.set_border_width_all(2)
	background.set_corner_radius_all(3)
	background.content_margin_left = 10.0
	background.content_margin_right = 10.0
	background.content_margin_top = 6.0
	background.content_margin_bottom = 6.0
	hint.add_theme_stylebox_override("normal", background)
	get_viewport().size_changed.connect(_layout_hint)
	_layout_hint()
	add_child(black)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.color = Color.BLACK
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _layout_hint() -> void:
	var width := get_viewport().get_visible_rect().size.x
	hint.offset_left = -minf(364.0, maxf(154.0, width - 253.0)) - 20.0
	hint.add_theme_font_size_override("font_size", 18 if width < 800.0 else 21)


func show_pressure(caption: String, value: float) -> void:
	if warning == null:
		warning = Label.new()
		warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warning.add_theme_font_override("font", SCENE_FONT)
		warning.add_theme_font_size_override("font_size", 18)
		warning.add_theme_color_override("font_color", Color("#ffd3bb"))
		warning.add_theme_color_override("font_outline_color", Color("#161219"))
		warning.add_theme_constant_override("outline_size", 6)
		warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(warning)
		move_child(warning, black.get_index())
		warning.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		warning.offset_left = -125
		warning.offset_right = 125
		warning.offset_top = 78
		warning.offset_bottom = 104
		pressure = ProgressBar.new()
		pressure.max_value = 1.0
		pressure.show_percentage = false
		pressure.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pressure)
		move_child(pressure, black.get_index())
		pressure.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		pressure.offset_left = -78
		pressure.offset_right = 78
		pressure.offset_top = 107
		pressure.offset_bottom = 114
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("#c06565")
		pressure.add_theme_stylebox_override("fill", fill)
	warning.text = caption
	warning.visible = value > 0.0
	pressure.value = value
	pressure.visible = warning.visible


func fade_to(alpha: float, seconds: float) -> void:
	var transition := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	transition.tween_property(black, "color:a", alpha, seconds)
	await transition.finished


func fade_out_at_door() -> void:
	await fade_to(1.0, 1.0)
	await get_tree().create_timer(DOOR_PAUSE, false).timeout
