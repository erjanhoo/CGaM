extends Control

signal level_changed(level: int)

const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const UI = preload("res://menu/interface_style.gd")
const GOLD := Color("#af834d")
const TRACK := Color("#25232b")
const NAMES := ["Срыв", "На грани", "Тревога", "Спокоен"]
const INK := [Color("#d06d70"), Color("#d06d70"), Color("#e2a367"), Color("#d9bf8e")]

var level := 3
var pulse := 0.0
var percent := 100
var filled := 1.0
var darkness_status: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(20, 20)
	size = Vector2(204, 59)
	set_process(false)


func show_darkness_risk(draining: bool, can_blackout := true, lantern_lit := false) -> void:
	if darkness_status == null:
		darkness_status = UI.label("", 15)
		darkness_status.position = Vector2(0, 68)
		darkness_status.add_theme_stylebox_override("normal", UI.frame(Color("#14131aee"), UI.EDGE, 6.0))
		add_child(darkness_status)
	var caption := "Темнота: рассудок падает" if draining else "Свет: рассудок стабилен"
	if lantern_lit:
		caption = "Фонарь: рассудок стабилен"
	if level == 1 and can_blackout and draining:
		caption += "\nПри нуле — потеря сознания"
	if darkness_status.text != caption:
		darkness_status.text = caption


func display_sanity(value: int) -> void:
	var previous := level
	percent = clampi(value, 0, 100)
	if value == 0:
		level = 0
	elif value <= 33:
		level = 1
	elif value >= 70 or (level == 3 and value > 66):
		level = 3
	elif value >= 37 or level != 1:
		level = 2
	if previous != level:
		pulse = 1.0
		level_changed.emit(level)
	set_process(true)


func _process(delta: float) -> void:
	pulse = move_toward(pulse, 0.0, delta * 2.0)
	filled = move_toward(filled, percent / 100.0, delta * 0.85)
	queue_redraw()
	if pulse == 0.0 and is_equal_approx(filled, percent / 100.0):
		set_process(false)


func _draw() -> void:
	var tint: Color = INK[level]
	draw_rect(Rect2(3, 3, size.x, size.y), Color("#090b13af"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#14131aee"))
	draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), GOLD.lerp(tint, pulse * 0.6), false, 1)
	draw_line(Vector2(10, 33), Vector2(size.x - 10, 33), Color("#5e4738"), 1)
	draw_string(FONT, Vector2(11, 22), "РАССУДОК", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ebe0c7"))
	draw_string(FONT, Vector2(90, 22), NAMES[level], HORIZONTAL_ALIGNMENT_RIGHT, 66, 14, tint)
	draw_string(FONT, Vector2(160, 22), "%d%%" % percent, HORIZONTAL_ALIGNMENT_RIGHT, 33, 14, Color("#ebe0c7"))
	var track := Rect2(Vector2(11, 42), Vector2(size.x - 22, 7))
	draw_rect(track, TRACK)
	draw_rect(Rect2(track.position, Vector2(roundf(track.size.x * filled), track.size.y)), tint)
	for threshold in [0.33, 0.70]:
		var x := roundf(track.position.x + threshold * track.size.x)
		draw_line(Vector2(x, 40), Vector2(x, 51), Color("#14131a"), 2)
