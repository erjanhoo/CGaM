extends Node2D

const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const CAPTION := "Нажмите E"
var show_border := true
var border := PackedVector2Array()
var caption_at := Vector2.ZERO
var text_value := CAPTION


func _ready() -> void:
	z_index = 6
	material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	hide()


func configure(rect: Rect2, corner: float = 0.0, caption_below := false, prompt := CAPTION) -> void:
	text_value = prompt
	var a := rect.position
	var b := rect.end
	border = PackedVector2Array([
		a + Vector2(corner, 0), Vector2(b.x - corner, a.y), Vector2(b.x, a.y + corner),
		b - Vector2(0, corner), b - Vector2(corner, 0), Vector2(a.x + corner, b.y),
		Vector2(a.x, b.y - corner), a + Vector2(0, corner), a + Vector2(corner, 0),
	])
	caption_at = Vector2(rect.get_center().x, b.y + 24.0 if caption_below else a.y - 12.0)
	queue_redraw()


func clear_player(feet: Vector2, top_limit := -INF) -> void:
	if not visible or border.is_empty():
		return
	var baseline := border[0].y - 12.0
	if absf(caption_at.x - feet.x) < 78.0:
		baseline = minf(baseline, floorf(feet.y) - 87.0)
	if baseline < top_limit:
		baseline = maxf(border[3].y + 26, feet.y + 28)
	if caption_at.y != baseline:
		caption_at.y = baseline
		queue_redraw()


func _draw() -> void:
	if border.is_empty():
		return
	if show_border:
		draw_polyline(border, Color(1, 1, 1, 0.12), 9.0, true)
		draw_polyline(border, Color(1, 1, 1, 0.30), 5.0, true)
		draw_polyline(border, Color.WHITE, 2.0, true)
	var width := FONT.get_string_size(text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var baseline := caption_at - Vector2(width * 0.5, 0)
	draw_string_outline(FONT, baseline, text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 7, Color("#15121a"))
	draw_string_outline(FONT, baseline, text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 2, Color.WHITE)
	draw_string(FONT, baseline, text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
