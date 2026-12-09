extends CanvasLayer

const SCENE_FONT = preload("res://assets/fonts/LanaPixel.ttf")
const DOOR_PAUSE := 1.5
var hint := Label.new()
var black := ColorRect.new()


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
	add_child(black)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.color = Color.BLACK
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE


func fade_to(alpha: float, seconds: float) -> void:
	var transition := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	transition.tween_property(black, "color:a", alpha, seconds)
	await transition.finished


func fade_out_at_door() -> void:
	await fade_to(1.0, 1.0)
	await get_tree().create_timer(DOOR_PAUSE).timeout
