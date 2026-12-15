extends Control

signal level_changed(level: int)

const UI = preload("res://menu/interface_style.gd")
const TRACK := Color("#25232b")
const NAMES := ["Срыв", "На грани", "Тревога", "Спокоен"]
const INK := [Color("#d06d70"), Color("#d06d70"), Color("#e2a367"), Color("#d9bf8e")]

var level := 3
var pulse := 0.0
var percent := 100
var filled := 1.0
var darkness_status: Label


func _ready() -> void:
	add_to_group(&"sanity_hud")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = UI.HUD_ORIGIN
	size = Vector2(UI.HUD_WIDTH, UI.SANITY_HEIGHT)
	set_process(false)


func show_darkness_risk(draining: bool, can_blackout := true, lantern_lit := false) -> void:
	if darkness_status == null:
		darkness_status = UI.label("", 15)
		darkness_status.position = Vector2(0, UI.SANITY_HEIGHT + UI.LANTERN_HEIGHT + 2.0 * UI.HUD_GAP)
		darkness_status.add_theme_stylebox_override("normal", UI.frame(UI.HUD_SURFACE, UI.EDGE, 6.0))
		add_child(darkness_status)
	darkness_status.visible = draining and not lantern_lit
	var caption := "Темнота · Рассудок падает"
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
	UI.draw_hud_frame(self, UI.HUD_GOLD.lerp(tint, pulse * 0.6))
	draw_string(UI.FONT, Vector2(11, 22), "РАССУДОК", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UI.HUD_INK)
	draw_string(UI.FONT, Vector2(90, 22), NAMES[level], HORIZONTAL_ALIGNMENT_RIGHT, 66, 14, tint)
	draw_string(UI.FONT, Vector2(160, 22), "%d%%" % percent, HORIZONTAL_ALIGNMENT_RIGHT, 33, 14, UI.HUD_INK)
	var track := Rect2(Vector2(11, 28), Vector2(size.x - 22, 5))
	draw_rect(track, TRACK)
	draw_rect(Rect2(track.position, Vector2(roundf(track.size.x * filled), track.size.y)), tint)
	for threshold in [0.33, 0.70]:
		var x := roundf(track.position.x + threshold * track.size.x)
		draw_line(Vector2(x, 27), Vector2(x, 34), Color("#14131a"), 2)
