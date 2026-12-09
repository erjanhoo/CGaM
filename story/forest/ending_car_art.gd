extends Node2D

const INK := Color("#111923")
const METAL := Color("#212933")
const GOLD := Color("#a97648")
const WOOD := Color("#8a583d")


func _draw() -> void:
	draw_rect(Rect2(0, 0, 384, 216), Color("#18232d"))
	_shape([Vector2(43, 0), Vector2(343, 0), Vector2(379, 91), Vector2(17, 91)], Color("#263542"))
	_windshield()
	_shape([Vector2(0, 92), Vector2(88, 73), Vector2(312, 77), Vector2(384, 96),
		Vector2(384, 216), Vector2(0, 216)], METAL)
	draw_line(Vector2(0, 99), Vector2(384, 99), Color("#3a3f44"), 2)
	_shape([Vector2(0, 107), Vector2(61, 100), Vector2(126, 119), Vector2(116, 163),
		Vector2(46, 203), Vector2(0, 189)], INK)
	draw_arc(Vector2(64, 154), 42, 0, TAU, 45, Color("#343238"), 7)
	draw_arc(Vector2(64, 154), 39, 3.08, 5.95, 21, Color("#6e5447"), 2)
	draw_circle(Vector2(64, 154), 16, Color("#2c2c34"))
	draw_line(Vector2(27, 137), Vector2(102, 154), Color("#37323a"), 5)
	_dashboard()
	_hand()
	_whale()
	var rng := RandomNumberGenerator.new()
	rng.seed = 914
	for i in 78:
		var x := rng.randi_range(122, 371)
		var y := rng.randi_range(102, 212)
		draw_rect(Rect2(x, y, rng.randi_range(1, 4), 1), Color(0.56, 0.43, 0.35, 0.11))


func _windshield() -> void:
	for n in 22:
		var x := 17 + n * 18
		var height := 12 + posmod(n * 79, 62)
		draw_polyline(PackedVector2Array([Vector2(x, 86), Vector2(x + 1, 45),
			Vector2(x + 2, 54 - height)]), Color("#17292e"), 3)
		draw_line(Vector2(x, 59), Vector2(x - 10, 42 - posmod(n * 17, 22)), Color("#1b2e34"), 1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 477
	for i in 136:
		var x := rng.randi_range(13, 371)
		var y := rng.randi_range(5, 92)
		var rain_tint := Color(0.50, 0.64, 0.68, 0.27 if i % 7 == 0 else 0.13)
		draw_line(Vector2(x, y), Vector2(x - 1, y + rng.randi_range(1, 6)), rain_tint, 1)
	draw_line(Vector2(0, 97), Vector2(43, 0), INK, 14)
	draw_line(Vector2(383, 101), Vector2(344, 0), INK, 14)
	draw_line(Vector2(48, 87), Vector2(181, 46), Color("#111a23"), 2)


func _dashboard() -> void:
	draw_rect(Rect2(107, 102, 158, 14), Color("#141922"))
	for x in range(116, 262, 7):
		draw_rect(Rect2(x, 106, 4, 5), Color("#373940"))
	draw_rect(Rect2(285, 102, 66, 22), Color("#151921"))
	draw_rect(Rect2(288, 105, 44, 10), Color("#4c3c3a"))
	draw_rect(Rect2(291, 107, 38, 5), GOLD.darkened(0.45))
	for x in range(293, 324, 6):
		draw_rect(Rect2(x, 108, 3, 2), GOLD)
	draw_circle(Vector2(342, 112), 5, Color("#584341"))
	draw_circle(Vector2(342, 112), 2, GOLD.darkened(0.28))


func _hand() -> void:
	_shape([Vector2(180, 216), Vector2(167, 188), Vector2(170, 178), Vector2(220, 167),
		Vector2(280, 182), Vector2(307, 216)], Color("#2c2932"))
	_shape([Vector2(186, 214), Vector2(179, 193), Vector2(182, 181), Vector2(218, 174),
		Vector2(261, 183), Vector2(276, 211)], Color("#544137"))
	_shape([Vector2(185, 183), Vector2(181, 169), Vector2(188, 155), Vector2(201, 145),
		Vector2(211, 146), Vector2(216, 154), Vector2(230, 143), Vector2(255, 134),
		Vector2(265, 135), Vector2(267, 142), Vector2(283, 143), Vector2(287, 149),
		Vector2(276, 157), Vector2(286, 160), Vector2(286, 167), Vector2(273, 170),
		Vector2(279, 179), Vector2(258, 186), Vector2(192, 193)], Color("#956449"))
	_shape([Vector2(189, 174), Vector2(193, 162), Vector2(205, 153), Vector2(217, 159),
		Vector2(231, 149), Vector2(260, 139), Vector2(260, 143), Vector2(239, 154),
		Vector2(272, 147), Vector2(273, 150), Vector2(245, 162), Vector2(278, 159),
		Vector2(278, 164), Vector2(246, 171), Vector2(270, 174), Vector2(253, 180),
		Vector2(209, 184), Vector2(195, 184)], Color("#bc8861"))
	draw_polyline(PackedVector2Array([Vector2(202, 181), Vector2(216, 171), Vector2(237, 174)]),
		Color("#815342"), 2)
	draw_line(Vector2(191, 190), Vector2(242, 182), Color("#715347"), 2)


func _whale() -> void:
	_shape([Vector2(201, 156), Vector2(194, 149), Vector2(195, 142), Vector2(202, 136),
		Vector2(218, 134), Vector2(233, 137), Vector2(246, 143), Vector2(259, 141),
		Vector2(264, 133), Vector2(274, 128), Vector2(270, 136), Vector2(281, 137),
		Vector2(273, 144), Vector2(263, 146), Vector2(254, 153), Vector2(233, 161),
		Vector2(217, 166), Vector2(207, 162)], Color("#31242a"))
	_shape([Vector2(201, 151), Vector2(197, 144), Vector2(205, 138), Vector2(217, 137),
		Vector2(233, 140), Vector2(246, 145), Vector2(260, 143), Vector2(268, 134),
		Vector2(275, 139), Vector2(264, 143), Vector2(252, 150), Vector2(233, 158),
		Vector2(217, 162), Vector2(207, 159)], WOOD)
	draw_polyline(PackedVector2Array([Vector2(200, 144), Vector2(208, 140), Vector2(220, 140),
		Vector2(235, 143), Vector2(246, 147), Vector2(259, 143)]), Color("#bf8651"), 2)
	draw_rect(Rect2(205, 145, 3, 3), Color("#32262a"))
	draw_line(Vector2(201, 151), Vector2(210, 153), Color("#574032"), 1)
	draw_polyline(PackedVector2Array([Vector2(231, 149), Vector2(234, 150), Vector2(235, 154),
		Vector2(232, 157), Vector2(227, 156), Vector2(225, 152), Vector2(227, 149),
		Vector2(231, 148), Vector2(231, 151), Vector2(228, 152)]), Color("#492f2d"), 1)


func _shape(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)
