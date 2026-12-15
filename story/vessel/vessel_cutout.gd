extends Node2D

var subject: StringName
var gait := 0.0
var moving := false


func _process(delta: float) -> void:
	if moving:
		gait += delta * 15.0
		queue_redraw()


func _draw() -> void:
	match subject:
		&"dory": _dory()
		&"dana": _dana()


func _dory() -> void:
	var shape := PackedVector2Array([Vector2(-77, 10), Vector2(-64, -8), Vector2(-39, -17),
		Vector2(37, -17), Vector2(63, -8), Vector2(78, 2), Vector2(61, 12), Vector2(-55, 16)])
	draw_colored_polygon(shape, Color("#271e21"))
	draw_polyline(shape, Color("#8c6c51"), 3.0)
	draw_line(Vector2(-49, -7), Vector2(50, -8), Color("#594338"), 4.0)
	draw_line(Vector2(-30, -12), Vector2(-30, 11), Color("#9e7b58"), 3.0)
	draw_line(Vector2(35, -14), Vector2(35, 10), Color("#947355"), 3.0)
	for at in [-42, 40]:
		var sweep := sin(gait + at) * 13.0
		draw_line(Vector2(at, -8), Vector2(at - 15 + sweep, 35), Color("#816951"), 2.0)
		draw_rect(Rect2(at - 19 + sweep, 31, 9, 4), Color("#ae8c66"))


func _dana() -> void:
	var step := roundf(sin(gait) * 3.0)
	draw_rect(Rect2(-16, -4, 31, 8), Color("#151b20a0"))
	draw_rect(Rect2(-7, -18, 6, 20 + step), Color("#232728"))
	draw_rect(Rect2(3, -18, 6, 20 - step), Color("#232728"))
	draw_colored_polygon(PackedVector2Array([Vector2(-13, -36), Vector2(-4, -44), Vector2(11, -42),
		Vector2(15, -29), Vector2(10, -17), Vector2(-11, -17)]), Color("#55584e"))
	draw_rect(Rect2(-14, -36 + step, 5, 15), Color("#a6987a"))
	draw_rect(Rect2(10, -34 - step, 5, 14), Color("#877b67"))
	draw_rect(Rect2(-6, -54, 17, 14), Color("#35292a"))
	draw_rect(Rect2(-2, -51, 12, 12), Color("#afa082"))
	draw_rect(Rect2(6, -46, 3, 1), Color("#4d4240"))
