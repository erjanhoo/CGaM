extends Control

signal level_changed(level: int)

const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const GOLD := Color("#af834d")
const TRACK := Color("#1e1d25")
const NAMES := ["Срыв", "На грани", "Тревога", "Спокоен"]
const INK := [Color("#d06d70"), Color("#d06d70"), Color("#e2a367"), Color("#d9bf8e")]

var level := 3
var pulse := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(20, 20)
	size = Vector2(186, 53)
	set_process(false)


func display_sanity(value: int) -> void:
	var previous := level
	if value <= 33:
		level = 1
	elif value >= 70 or (level == 3 and value > 66):
		level = 3
	elif value >= 37:
		level = 2
	if previous != level:
		pulse = 1.0
		set_process(true)
		level_changed.emit(level)
	queue_redraw()


func _process(delta: float) -> void:
	pulse = move_toward(pulse, 0.0, delta * 2.0)
	queue_redraw()
	if pulse == 0.0:
		set_process(false)


func _draw() -> void:
	var tint: Color = INK[level]
	draw_rect(Rect2(3, 3, size.x, size.y), Color("#090b13af"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#14131aee"))
	draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), GOLD.lerp(tint, pulse * 0.6), false, 2)
	draw_line(Vector2(10, 27), Vector2(size.x - 10, 27), Color("#5e4738"), 1)
	draw_string(FONT, Vector2(10, 18), "РАССУДОК", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ebe0c7"))
	draw_string(FONT, Vector2(90, 18), NAMES[level], HORIZONTAL_ALIGNMENT_RIGHT, 85, 13, tint)
	for i in 3:
		var left := 10.0 + i * 56.0
		var segment := PackedVector2Array([
			Vector2(left + 4, 34), Vector2(left + 52, 34), Vector2(left + 48, 44), Vector2(left, 44),
		])
		draw_colored_polygon(segment, tint.lerp(Color("#fff3d3"), pulse * 0.24) if i < level else TRACK)
		var edge := segment.duplicate()
		edge.append(segment[0])
		draw_polyline(edge, Color("#715540") if i < level else Color("#47383a"), 1.0)
