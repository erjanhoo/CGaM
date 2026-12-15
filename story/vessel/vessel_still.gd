extends Control

const CAB = preload("res://assets/replacements/car/sedan_cabin.png")
const RAIN = preload("res://assets/replacements/car/sedan_windshield_rain.png")
const WHALE = preload("res://assets/replacements/car/sedan_wooden_whale.png")
const WRECK = preload("res://assets/replacements/wreck/wreck_cabin_base.png")
const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const INK := Color("#191b21")

var subject: StringName
var rain_time := 0.0
var motion_scale := 1.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _process(delta: float) -> void:
	if subject in [&"road", &"car"]:
		rain_time += delta * motion_scale
		queue_redraw()


func _draw() -> void:
	if size.x < 2.0 or size.y < 2.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0b0f17"))
	var zoom := minf(size.x / 384.0, size.y / 216.0)
	draw_set_transform(((size - Vector2(384, 216) * zoom) * 0.5).round(), 0.0, Vector2.ONE * zoom)
	match subject:
		&"road": _road()
		&"car": _car()
		&"cove": _cove()
		&"crib": _crib()
		&"vessel_map": _map()
		&"vessel_photo": _photo()


func _road() -> void:
	draw_rect(Rect2(0, 0, 384, 216), Color("#1c2431"))
	for i in 16:
		var cloud := Vector2(posmod(i * 67, 367) - 18, 16 + posmod(i * 41, 49))
		draw_rect(Rect2(cloud, Vector2(40 + i % 5 * 10, 4 + i % 4)), Color("#343d4d72"))
		draw_rect(Rect2(cloud + Vector2(19, 4), Vector2(31 + i % 5 * 5, 4)), Color("#343d4d55"))
	draw_rect(Rect2(0, 78, 384, 138), Color("#162530"))
	draw_rect(Rect2(0, 78, 384, 3), Color("#5e6e753a"))
	_shape([Vector2(0, 131), Vector2(48, 103), Vector2(65, 116), Vector2(97, 107),
		Vector2(139, 112), Vector2(183, 104), Vector2(230, 114), Vector2(325, 105),
		Vector2(384, 106), Vector2(384, 216), Vector2(0, 216)], Color("#26252b"))
	_shape([Vector2(20, 191), Vector2(71, 137), Vector2(134, 120), Vector2(154, 112),
		Vector2(197, 120), Vector2(219, 110), Vector2(272, 111), Vector2(183, 164),
		Vector2(134, 216), Vector2(0, 216)], Color("#33313a"))
	_shape([Vector2(311, 216), Vector2(272, 177), Vector2(269, 157), Vector2(287, 128),
		Vector2(332, 110), Vector2(384, 102), Vector2(384, 216)], Color("#191d26"))
	_shape([Vector2(96, 216), Vector2(179, 142), Vector2(259, 109), Vector2(273, 106),
		Vector2(243, 137), Vector2(236, 177), Vector2(265, 216)], Color("#424752"))
	_shape([Vector2(111, 216), Vector2(184, 151), Vector2(267, 107), Vector2(233, 150),
		Vector2(227, 172), Vector2(250, 216)], Color("#655f59"))
	_shape([Vector2(132, 216), Vector2(180, 166), Vector2(246, 126), Vector2(220, 171),
		Vector2(229, 216)], Color("#806f5d"))
	draw_polyline(PackedVector2Array([Vector2(94, 215), Vector2(177, 142), Vector2(259, 110)]),
		Color("#9a8265"), 1.0)
	for i in 42:
		var y := float(137 + posmod(i * 19, 74))
		var side := 87.0 - (y - 134.0) * 0.50
		var x := side + posmod(i * 61, 53)
		draw_rect(Rect2(x, y, 3 + i % 6, 2), Color("#514b4b"))
		draw_rect(Rect2(263 + posmod(i * 73, 110), y, 4 + i % 8, 2), Color("#373943"))
		var sea := Vector2(posmod(i * 77, 318), 82 + posmod(i * 13, 21))
		draw_rect(Rect2(sea, Vector2(4 + i % 6 * 3, 1)), Color("#536570"))
	for i in 9:
		var y := 149.0 + i * 7.0
		draw_rect(Rect2(175 - i * 6, y, 9 + i, 1), Color("#a9987b70"))
	_draw_rain()
	_shape([Vector2(0, 203), Vector2(81, 192), Vector2(201, 192), Vector2(384, 207),
		Vector2(384, 216), Vector2(0, 216)], INK)


func _draw_rain() -> void:
	for i in 48:
		var x := fposmod(i * 53 + 7 - rain_time * (21.0 + i % 4 * 6.0), 384.0)
		var y := fposmod(i * 59 + 20 + rain_time * (82.0 + i % 7 * 14.0), 188.0)
		var at := Vector2(floorf(x), floorf(y))
		draw_line(at, at + Vector2(-2, 7 + i % 8), Color(0.53, 0.63, 0.69, 0.13 + (i % 5) * 0.03), 1.0)


func _car() -> void:
	draw_texture(CAB, Vector2.ZERO)
	draw_texture(RAIN, Vector2.ZERO, Color(1.0, 1.0, 1.0, 0.48))
	for index in 13:
		var x := float(50 + posmod(index * 41, 285))
		var y := fposmod(index * 23.0 + rain_time * (47.0 + index * 2.2), 90.0)
		draw_line(Vector2(x, floorf(y)), Vector2(x - 3, minf(94.0, floorf(y) + 8)), Color("#8ea6b34a"), 1.0)
	draw_texture_rect_region(WHALE, Rect2(248, 91, 32, 16), Rect2(232, 134, 72, 38))
	draw_rect(Rect2(143, 8, 99, 45), INK)
	draw_rect(Rect2(147, 11, 91, 38), Color("#514c55"))
	draw_rect(Rect2(151, 14, 83, 31), Color("#292e38"))
	_shape([Vector2(179, 42), Vector2(176, 29), Vector2(182, 17), Vector2(204, 17),
		Vector2(211, 29), Vector2(207, 42)], Color("#625557"))
	draw_polyline(PackedVector2Array([Vector2(181, 21), Vector2(199, 34), Vector2(205, 21)]), Color("#967972"), 2.0)
	draw_rect(Rect2(198, 32, 8, 4), Color("#ae9182"))
	draw_rect(Rect2(268, 134, 39, 21), Color("#916f48"))
	draw_polyline(PackedVector2Array([Vector2(268, 134), Vector2(289, 144), Vector2(307, 134)]), Color("#634c38"), 1.0)


func _cove() -> void:
	draw_rect(Rect2(0, 0, 384, 216), Color("#1c2633"))
	draw_rect(Rect2(0, 105, 384, 111), Color("#2c3b42"))
	_shape([Vector2(0, 99), Vector2(37, 94), Vector2(63, 76), Vector2(130, 81),
		Vector2(167, 111), Vector2(223, 117), Vector2(326, 78), Vector2(384, 84),
		Vector2(384, 139), Vector2(0, 139)], Color("#171b25"))
	for i in 25:
		var at := Vector2(posmod(i * 37 + 11, 355), 104 + posmod(i * 23 + 4, 94))
		draw_rect(Rect2(at, Vector2(12 + i % 5 * 3, 2)), Color("#66767955"))
	for i in 5:
		draw_rect(Rect2(94 + i * 17, 98 + i * 2, 3, 3), Color("#c78a5d"))
	_shape([Vector2(0, 192), Vector2(111, 184), Vector2(277, 200), Vector2(384, 187),
		Vector2(384, 216), Vector2(0, 216)], Color("#1b1e25"))


func _crib() -> void:
	draw_rect(Rect2(0, 0, 384, 216), Color("#28252d"))
	var cover := PackedVector2Array([Vector2(30, 131), Vector2(93, 76), Vector2(253, 75),
		Vector2(346, 145), Vector2(304, 216), Vector2(16, 216)])
	draw_colored_polygon(cover, Color("#827970"))
	draw_polyline(cover, Color("#40363a"), 7.0)
	for index in 9:
		draw_rect(Rect2(32 + index * 36, 149, 9, 67), Color("#534341"))
		draw_rect(Rect2(33 + index * 36, 153, 2, 63), Color("#a78672"))
	draw_rect(Rect2(28, 146, 308, 11), Color("#654e48"))
	_shape([Vector2(130, 127), Vector2(210, 127), Vector2(196, 142), Vector2(140, 142)], Color("#714b3d"))
	draw_line(Vector2(167, 93), Vector2(167, 129), Color("#9c7752"), 2.0)
	_shape([Vector2(169, 94), Vector2(198, 121), Vector2(169, 121)], Color("#bca990"))
	draw_line(Vector2(138, 130), Vector2(205, 130), Color("#a64e43"), 2.0)
	_shape([Vector2(384, 16), Vector2(270, 36), Vector2(202, 66), Vector2(190, 85),
		Vector2(198, 94), Vector2(222, 87), Vector2(254, 84), Vector2(326, 64), Vector2(384, 51)], Color("#866950"))
	draw_polyline(PackedVector2Array([Vector2(268, 56), Vector2(224, 68), Vector2(200, 84)]), Color("#b49976"), 3.0)


func _map() -> void:
	draw_rect(Rect2(4, 5, 376, 205), Color("#cfbd93"))
	draw_rect(Rect2(10, 11, 364, 193), Color("#b9a87f"), false, 1)
	var blue := Color("#677880")
	var land := Color("#cfbd93")
	draw_rect(Rect2(246, 15, 125, 185), blue)
	_shape([Vector2(249, 15), Vector2(287, 15), Vector2(279, 52), Vector2(301, 81),
		Vector2(278, 94), Vector2(261, 112), Vector2(282, 145), Vector2(271, 169),
		Vector2(284, 200), Vector2(238, 200), Vector2(238, 15)], land)
	var route := PackedVector2Array([Vector2(55, 151), Vector2(137, 151), Vector2(177, 129),
		Vector2(240, 129), Vector2(271, 91), Vector2(304, 91), Vector2(289, 37)])
	draw_polyline(route, Color("#8d483d"), 3.0)
	for at in [Vector2(142, 151), Vector2(240, 129), Vector2(302, 92), Vector2(289, 37)]:
		draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 7)), INK)
	draw_string(FONT, Vector2(25, 39), "ИННСМУТ", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)
	draw_string(FONT, Vector2(28, 178), "Уотер-стрит", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, INK)
	draw_string(FONT, Vector2(143, 117), "Завод Халлорана", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	draw_string(FONT, Vector2(311, 90), "Причал", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	draw_string(FONT, Vector2(302, 48), "Устье", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, INK)
	draw_string(FONT, Vector2(29, 65), "Карта со стены палаты 7", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)


func _photo() -> void:
	draw_rect(Rect2(26, 7, 332, 202), Color("#d7c7a5"))
	draw_rect(Rect2(38, 18, 308, 161), Color("#2b2830"))
	draw_texture_rect_region(WRECK, Rect2(38, 18, 308, 161), Rect2(330, 33, 620, 324), Color("#c9b393"))
	draw_polyline(PackedVector2Array([Vector2(259, 146), Vector2(247, 134), Vector2(258, 119),
		Vector2(275, 120), Vector2(285, 135), Vector2(277, 152), Vector2(253, 155),
		Vector2(241, 134), Vector2(252, 110), Vector2(282, 108), Vector2(295, 126)]), Color("#ab7763"), 2)
	draw_string(FONT, Vector2(46, 197), "N417AR   •   Камера 02   •   06:14", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)


func _shape(points: Array[Vector2], color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)
