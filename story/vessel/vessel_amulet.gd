extends Control

const UI = preload("res://menu/interface_style.gd")
var strength := 0.0
var phase := 0.0


func update_signal(value: float, delta: float) -> void:
	strength = move_toward(strength, value, delta * 3.0)
	phase += delta * 7.0
	queue_redraw()


func _draw() -> void:
	var tone := UI.HUD_GOLD.lerp(Color("#df8e75"), strength * (0.74 + sin(phase) * 0.26))
	UI.draw_hud_frame(self, tone)
	draw_polyline(PackedVector2Array([Vector2(15, 6), Vector2(11, 12), Vector2(12, 20),
		Vector2(22, 22), Vector2(26, 15), Vector2(23, 8), Vector2(15, 6)]), tone, 1.5)
	draw_polyline(PackedVector2Array([Vector2(15, 17), Vector2(16, 12), Vector2(22, 12),
		Vector2(22, 17), Vector2(19, 17), Vector2(19, 14)]), tone, 1.1)
	draw_string(UI.FONT, Vector2(36, 19), "АМУЛЕТ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UI.HUD_INK)
	for index in 3:
		var fill := clampf(strength * 3.0 - index, 0.0, 1.0)
		draw_rect(Rect2(size.x - 43 + index * 10, 18 - index * 3, 5, 3 + index * 3),
			Color("#4e3e36").lerp(tone, fill))
