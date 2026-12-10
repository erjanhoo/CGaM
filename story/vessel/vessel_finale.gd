extends Control

const FONT = preload("res://assets/fonts/LanaPixel.ttf")


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0d1015"))
	var pixel := minf(size.x / 275.0, size.y / 148.0)
	draw_set_transform((size * Vector2(0.50, 0.41)).snapped(Vector2.ONE), 0.0, Vector2.ONE * pixel)
	draw_colored_polygon(PackedVector2Array([Vector2(123, -82), Vector2(35, -38), Vector2(-86, -41),
		Vector2(-90, 35), Vector2(28, 38), Vector2(117, -72)]), Color("#181b1f"))
	draw_colored_polygon(PackedVector2Array([Vector2(79, 62), Vector2(39, 44), Vector2(27, 32),
		Vector2(4, 28), Vector2(-2, 24), Vector2(-37, 22), Vector2(-48, 13), Vector2(-46, 8),
		Vector2(-55, 5), Vector2(-58, -2), Vector2(-53, -6), Vector2(-61, -11), Vector2(-63, -18),
		Vector2(-57, -21), Vector2(-40, -15), Vector2(-29, -16), Vector2(-38, -26), Vector2(-35, -31),
		Vector2(-24, -30), Vector2(-9, -16), Vector2(8, -12), Vector2(22, -4), Vector2(32, 11),
		Vector2(45, 17), Vector2(82, 30)]), Color("#775c50"))
	draw_colored_polygon(PackedVector2Array([Vector2(-55, -18), Vector2(-27, -10), Vector2(-8, -16),
		Vector2(13, -8), Vector2(29, 8), Vector2(37, 22), Vector2(25, 29), Vector2(4, 25),
		Vector2(-8, 20), Vector2(-40, 18), Vector2(-45, 11), Vector2(-31, 12), Vector2(-51, 4),
		Vector2(-53, -2), Vector2(-31, 5), Vector2(-29, 0), Vector2(-53, -9)]), Color("#a2806d"))
	draw_colored_polygon(PackedVector2Array([Vector2(39, 18), Vector2(106, 40), Vector2(106, 70),
		Vector2(71, 65), Vector2(31, 45), Vector2(25, 37)]), Color("#30383b"))
	draw_line(Vector2(38, 23), Vector2(27, 38), Color("#5b5350"), 3)
	_whale()
	_sailboat()


func _whale() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-53, -8), Vector2(-47, -11), Vector2(-45, -4),
		Vector2(-40, -6), Vector2(-28, -13), Vector2(-19, -12), Vector2(-12, -8), Vector2(-11, 0),
		Vector2(-17, 6), Vector2(-33, 9), Vector2(-43, 1), Vector2(-53, 3), Vector2(-57, -1)]), Color("#392c29"))
	draw_colored_polygon(PackedVector2Array([Vector2(-54, -1), Vector2(-48, -4), Vector2(-45, 0),
		Vector2(-29, -10), Vector2(-20, -10), Vector2(-13, -6), Vector2(-13, -1), Vector2(-21, 4),
		Vector2(-34, 6), Vector2(-42, -1), Vector2(-49, 3)]), Color("#d3b27c"))
	draw_rect(Rect2(-18, -6, 2, 2), Color("#443027"))
	draw_polyline(PackedVector2Array([Vector2(-34, 1), Vector2(-34, -4), Vector2(-27, -4),
		Vector2(-27, 3), Vector2(-39, 3)]), Color("#846749"), 1)


func _sailboat() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-13, 9), Vector2(22, 5), Vector2(29, 1),
		Vector2(22, 14), Vector2(9, 20), Vector2(-5, 19)]), Color("#432f29"))
	draw_colored_polygon(PackedVector2Array([Vector2(-11, 9), Vector2(25, 5), Vector2(19, 13),
		Vector2(7, 18), Vector2(-4, 16)]), Color("#c49668"))
	draw_line(Vector2(-8, 12), Vector2(22, 8), Color("#aa4e45"), 2)
	draw_line(Vector2(5, 8), Vector2(5, -17), Color("#4f3930"), 3)
	draw_colored_polygon(PackedVector2Array([Vector2(7, -17), Vector2(9, -14), Vector2(17, 4),
		Vector2(7, 6)]), Color("#c4b093"))
	draw_string(FONT, Vector2(8, 17), "J", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("#49332a"))
