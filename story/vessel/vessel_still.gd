extends Control

const Film = preload("res://story/coast_film.gd")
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
	if subject in [&"road", &"car", &"cove", &"crib"]:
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
	draw_texture_rect_region(Film.CROSSING,Rect2(0,0,384,216),Film.frame(Film.CROSSING,0))
	_draw_rain()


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
	draw_texture_rect_region(Film.CROSSING,Rect2(0,0,384,216),Film.frame(Film.CROSSING,1))
	for i in 36:
		var x := floorf(91+fposmod(i*77.26+4*sin(i+rain_time),286))
		draw_rect(Rect2(x,152+i*7%48,3+i%6,1),Color(1,.8,.52,.12+.1*sin(i+rain_time*4)))


func _crib() -> void:
	draw_texture_rect_region(Film.CROSSING,Rect2(0,0,384,216),Film.frame(Film.CROSSING,2))
	for i in 9:
		draw_circle(Vector2(46,22),8+i*6,Color(1,.74,.3,.016+.006*sin(rain_time*6)))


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
