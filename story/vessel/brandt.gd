extends Node2D

var breath := 0.0


func _process(delta: float) -> void:
	breath = fposmod(breath + delta, 5.4)
	queue_redraw()


func _draw() -> void:
	var blink := breath > 5.22
	var coat_shift := 1 if breath < 2.6 else 0
	var outline := Color("#24272d")
	var linen := Color("#939ca1")
	var skin := Color("#b08e7b")
	draw_rect(Rect2(-14, -2, 26, 5), Color("#17202799"))
	draw_rect(Rect2(-9, -18, 8, 20), outline)
	draw_rect(Rect2(3, -18, 9, 20), outline)
	draw_colored_polygon(PackedVector2Array([Vector2(-13, -41), Vector2(-18, -29), Vector2(-15, -14),
		Vector2(13, -13), Vector2(17, -28), Vector2(12, -41)]), outline)
	draw_rect(Rect2(-11, -38, 22, 22), linen)
	draw_rect(Rect2(-15, -31, 7, 12), linen.darkened(0.16))
	draw_rect(Rect2(8, -32, 7, 12), linen.darkened(0.21))
	draw_rect(Rect2(-3, -36, 7, 20), Color("#658187"))
	draw_rect(Rect2(5, -34, 6, 3), Color("#b8aa87"))
	draw_rect(Rect2(-12, -57, 24, 17), outline)
	draw_rect(Rect2(-7, -54, 16, 16), skin)
	draw_rect(Rect2(-10, -57, 17, 7), Color("#645352"))
	draw_rect(Rect2(-11, -52, 5, 9), Color("#514646"))
	draw_rect(Rect2(0, -47, 2, 1 if blink else 2), outline)
	draw_rect(Rect2(6, -47, 2, 1 if blink else 2), outline)
	draw_rect(Rect2(2, -41, 5, 1), Color("#785a55"))
	draw_rect(Rect2(1, -30 + coat_shift, 14, 12), Color("#373d47"))
	draw_rect(Rect2(3, -29 + coat_shift, 10, 8), Color("#b4afa2"))
	draw_rect(Rect2(10, -23 + coat_shift, 5, 4), skin)
