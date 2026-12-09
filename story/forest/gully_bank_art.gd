extends Node2D

const STONES := [
	Rect2(794, -78, 112, 53), Rect2(514, -43, 100, 43), Rect2(366, 75, 77, 27),
	Rect2(108, -99, 80, 67), Rect2(-142, 5, 81, 58), Rect2(-390, -64, 105, 57),
	Rect2(-622, -96, 98, 68), Rect2(-900, 65, 74, 35),
]
const THRESHOLDS := [726.0, 263.0, -397.0]
const SPAWN := Vector2(967, 108)
const END := -1040.0
const WATER := Color("#1e2c3b")
const DIRT := Color("#292b32")
const EDGE := Color("#3f4145")


func _draw() -> void:
	draw_rect(Rect2(-1192, -350, 2384, 700), Color("#171d25"))
	_draw_water()
	var trail := PackedVector2Array([Vector2(-1163, -109), Vector2(-989, -80), Vector2(-881, -92),
		Vector2(-663, -97), Vector2(-410, -100), Vector2(-198, -94), Vector2(30, -97),
		Vector2(266, -86), Vector2(525, -82), Vector2(768, -90), Vector2(1114, -108),
		Vector2(1132, 197), Vector2(907, 186), Vector2(680, 186), Vector2(451, 211),
		Vector2(144, 195), Vector2(-61, 170), Vector2(-380, 174), Vector2(-723, 186),
		Vector2(-1004, 142), Vector2(-1163, 156)])
	draw_colored_polygon(trail, DIRT)
	_draw_terrain_grain()
	_draw_riverbank(trail)
	_draw_trees()
	for stone in STONES:
		_draw_rock(stone)
	_draw_crawlspace()
	_draw_slope()


func _draw_water() -> void:
	draw_rect(Rect2(-1200, 154, 2400, 196), WATER)
	var random := RandomNumberGenerator.new()
	random.seed = 13511
	for n in range(650):
		var x := random.randi_range(-309, 309) * 4
		var y := random.randi_range(45, 87) * 4
		var color := Color("#314758") if n % 7 == 0 else Color("#273747")
		draw_rect(Rect2(x, y, 4 * random.randi_range(4, 17), 2), color)
	for x in range(-1053, 1080, 103):
		var y := 225.0 + posmod(x, 31)
		draw_rect(Rect2(x, y, 32, 2), Color("#466173"))
		draw_rect(Rect2(x + 19, y + 11, 41, 2), Color("#374f61"))


func _draw_terrain_grain() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 778817
	var dirt_colors := [Color("#313339"), Color("#23262e"), Color("#3d3c3f"), Color("#29262d")]
	for n in range(1410):
		var x := random.randi_range(-286, 281) * 4
		var y := random.randi_range(-19, 37) * 4
		draw_rect(Rect2(x, y, random.randi_range(2, 11) * 2, 2), dirt_colors[n % dirt_colors.size()])
	for i in range(-142, 133, 7):
		var x := i * 8
		var y := 116.0 + sin(float(i) * 0.19) * 12.0
		draw_rect(Rect2(x, y, 15, 2), Color("#454247"))
		draw_rect(Rect2(x + 9, y + 6, 18, 3), Color("#211e28"))


func _draw_riverbank(trail: PackedVector2Array) -> void:
	var coast := PackedVector2Array()
	for i in range(11, trail.size()):
		coast.append(trail[i])
	draw_polyline(coast, EDGE, 6)
	for x in range(-1132, 1132, 32):
		var y := 185.0 + sin(float(x) * 0.006) * 14.0
		draw_rect(Rect2(x, y, 22, 3), Color("#3a464a"))
		draw_rect(Rect2(x + 9, y + 7, 27, 2), Color("#344958"))


func _draw_trees() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 731
	for x in range(-1152, 1193, 60):
		var p := Vector2(x + random.randi_range(-19, 19), random.randi_range(-150, -101))
		draw_colored_polygon(PackedVector2Array([p + Vector2(-28, 18), p + Vector2(-18, -104),
			p + Vector2(19, -126), p + Vector2(29, 4), p + Vector2(39, 20), p + Vector2(2, 28)]), Color("#20262a"))
		var trunk := Rect2(p + Vector2(-9, -86), Vector2(14, 95))
		draw_rect(trunk, Color("#302b31"))
		draw_rect(Rect2(trunk.position + Vector2(1, 0), Vector2(3, 87)), Color("#473b3d"))
		draw_line(p + Vector2(-31, -108), p + Vector2(35, -120), Color("#1c262a"), 21)
		draw_line(p + Vector2(-24, -132), p + Vector2(39, -126), Color("#253033"), 12)
		draw_rect(Rect2(p + Vector2(-26, 21), Vector2(49, 7)), Color("#22292d"))
	for x in range(-1100, 1090, 41):
		var y := 149.0 + sin(float(x) * 0.029) * 13.0
		draw_rect(Rect2(x, y, 23, 3), Color("#353b3b"))
		draw_line(Vector2(x + 7, y), Vector2(x + 13, y - 16), Color("#465047"), 2)


func _draw_rock(rect: Rect2) -> void:
	var x := rect.position.x
	var y := rect.position.y
	var w := rect.size.x
	var h := rect.size.y
	var slab := PackedVector2Array([Vector2(x - 3, y + 8), Vector2(x + w * 0.37, y - 8), Vector2(x + w - 12, y + 2),
		Vector2(x + w + 5, y + h * 0.62), Vector2(x + w - 5, y + h), Vector2(x + 5, y + h)])
	draw_colored_polygon(slab, Color("#22232e"))
	draw_colored_polygon(PackedVector2Array([Vector2(x + 1, y + 10), Vector2(x + w * 0.37, y - 6),
		Vector2(x + w - 13, y + 3), Vector2(x + w - 6, y + h * 0.48), Vector2(x + 9, y + h * 0.7)]), Color("#4b4851"))
	draw_polyline(PackedVector2Array([Vector2(x + 7, y + 11), Vector2(x + w * 0.4, y - 3),
		Vector2(x + w - 20, y + 7)]), Color("#69636c"), 3)


func _draw_crawlspace() -> void:
	var p := SPAWN + Vector2(59, 18)
	_draw_rock(Rect2(p + Vector2(-31, -66), Vector2(94, 65)))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-3, 3), p + Vector2(16, -21), p + Vector2(47, -22),
		p + Vector2(58, 14), p + Vector2(8, 17)]), Color("#13121d"))
	draw_polyline(PackedVector2Array([p + Vector2(-7, 3), p + Vector2(14, -22), p + Vector2(43, -24)]), Color("#5b4a55"), 4)


func _draw_slope() -> void:
	for i in range(5):
		var x := END + 105.0 - i * 25.0
		draw_polyline(PackedVector2Array([Vector2(x + 14, 119), Vector2(x - 2, 77), Vector2(x + 9, 42)]), Color("#5d5659"), 4)
