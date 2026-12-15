extends Node2D

const Detail = preload("res://story/surface_detail.gd")

const Layout = preload("res://story/street/street_layout.gd")
const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const INK := Color("#12131d")
const MARKING := Color("#565048")
var station := false


func _draw() -> void:
	_draw_ground()
	_draw_building()
	_draw_parked_car(Layout.car(station), false)
	if station:
		for car in Layout.STATION_CARS:
			_draw_parked_car(car, true)
	else:
		_draw_parked_car(Vector2(468, 130), false, Color("#3d363b"))
	_draw_utilities()


func _draw_ground() -> void:
	draw_rect(Rect2(-640, -380, 1280, 760), Color("#252631"))
	draw_rect(Rect2(-640, -125, 1280, 74), Color("#393943"))
	draw_rect(Rect2(-640, 166, 1280, 68), Color("#3a3942"))
	draw_rect(Rect2(-640, -53, 1280, 219), Color("#22252f"))
	draw_rect(Rect2(-640, -53, 1280, 7), Color("#65606a"))
	draw_rect(Rect2(-640, 162, 1280, 6), Color("#6a6470"))
	draw_rect(Rect2(-640, -48, 1280, 5), Color("#151925"))
	draw_rect(Rect2(-640, 168, 1280, 4), Color("#4b464d"))
	draw_rect(Rect2(-640, 267, 1280, 113), Color("#20262e"))
	draw_rect(Rect2(-640, 234, 1280, 5), Color("#252933"))
	draw_rect(Rect2(-640, 239, 1280, 29), Color("#2a2b32"))
	for x in range(-625, 627, 22):
		var shift := posmod(x * 17, 21)
		draw_rect(Rect2(x, 278 + shift, 17, 5), Color("#272e33"))
		draw_rect(Rect2(x + 5, 285 + shift, 12, 3), Color("#191f28"))

	for x in range(-628, 636, 40):
		draw_rect(Rect2(x, -123, 2, 66), Color("#272933"))
		draw_rect(Rect2(x, 172, 2, 61), Color("#282a35"))
		draw_rect(Rect2(x, -106, 35, 2), Color("#45444e"))
		draw_rect(Rect2(x, 191, 35, 2), Color("#46444c"))
	for x in range(-622, 600, 108):
		draw_rect(Rect2(x, 59, 54, 4), MARKING)
		draw_rect(Rect2(x + 3, 63, 48, 2), Color("#373640"))

	var grit := RandomNumberGenerator.new()
	grit.seed = 813 if station else 560
	for i in 440:
		var pixel := Vector2(grit.randi_range(-316, 315) * 2, grit.randi_range(-25, 80) * 2)
		var shade := Color("#2b2f39") if i % 3 else Color("#1c1e27")
		draw_rect(Rect2(pixel, Vector2(grit.randi_range(1, 7) * 2, 2)), shade)
	for p in [Vector2(-530, 97), Vector2(-130, 20), Vector2(34, 140),
			Vector2(264, 26), Vector2(443, 116), Vector2(-304, 26)]:
		draw_rect(Rect2(p, Vector2(54, 13)), Color("#191d29"))
		draw_rect(Rect2(p + Vector2(-10, 4), Vector2(75, 7)), Color("#1d2632"))
		draw_rect(Rect2(p + Vector2(7, 5), Vector2(35, 2)), Color("#4a4552"))
		draw_rect(Rect2(p + Vector2(24, 10), Vector2(23, 2)), Color("#393741"))
	for x in [-472, -218, 119, 382, 562]:
		_draw_drain(Vector2(x, 151))
	for x in [-578, -208, 154, 415]:
		var seam := PackedVector2Array([Vector2(x, 98), Vector2(x + 16, 114),
			Vector2(x + 13, 122), Vector2(x + 38, 138)])
		draw_polyline(seam, Color("#1a1d28"), 2)
	Detail.scatter(self,Rect2(-580,-20,1140,150),"wet",18)
	Detail.scatter(self,Rect2(-603,170,1190,41),"forest",14)
	for lamp in Layout.LAMPS:
		if lamp[1]:
			Detail.lamp(self,lamp[0]+Vector2(-7,15))
	for entry in Layout.LAMPS:
		if entry[1]:
			var reflection: Vector2 = entry[0] + Vector2(14, -20)
			for i in 6:
				var width := (i % 3 + 1) * 7
				draw_rect(Rect2(reflection + Vector2(i * 3, i * 4), Vector2(width, 2)),
					Color("#574745") if i % 2 == 0 else Color("#47404a"))

	if station:
		draw_rect(Rect2(123, -163, 471, 105), Color("#2d303d"))
		for x in [120, 301, 493, 589]:
			draw_rect(Rect2(x, -143, 3, 84), Color("#55545e"))
		for y in range(-57, 166, 17):
			draw_rect(Rect2(-212, y, 74, 7), Color("#4b4d56"))
		for x in [137, 311, 484]:
			draw_rect(Rect2(x, -153, 95, 4), Color("#494b54"))
		draw_rect(Rect2(397, 184, 186, 84), Color("#2f313b"))
		draw_rect(Rect2(397, 184, 4, 84), Color("#56535a"))
		draw_rect(Rect2(579, 184, 4, 84), Color("#56535a"))
		draw_rect(Rect2(397, 264, 186, 4), Color("#56535a"))
	else:
		_draw_side_building(Rect2(205, -335, 285, 207))
		for x in [-507, 9, 555]:
			_draw_planter(Vector2(x, -163))


func _draw_building() -> void:
	var building := Layout.building(station)
	var x := building.position.x
	var y := building.position.y
	draw_rect(Rect2(building.position + Vector2(8, 8), building.size), INK)
	draw_rect(building, Color("#3e4654") if station else Color("#45404a"))
	draw_rect(Rect2(x, y, building.size.x, 77), Color("#252b38"))
	draw_rect(Rect2(x, y + 73, building.size.x, 10), Color("#5a5660"))
	draw_rect(Rect2(x + 7, y + 7, building.size.x - 14, 4), Color("#333949"))
	draw_rect(Rect2(x + 7, y + 67, building.size.x - 14, 4), Color("#1e2331"))
	for vent_x in range(int(x + 45), int(building.end.x - 42), 155):
		var vent := Vector2(vent_x, y + 28)
		draw_rect(Rect2(vent + Vector2(4, 7), Vector2(46, 28)), Color("#202330"))
		draw_rect(Rect2(vent, Vector2(46, 28)), Color("#424758"))
		draw_rect(Rect2(vent + Vector2(2, 2), Vector2(42, 4)), Color("#555867"))
		for slot in range(9, 25, 5):
			draw_rect(Rect2(vent + Vector2(6, slot), Vector2(34, 2)), Color("#292d3b"))
	draw_rect(Rect2(x + 6, y + 86, building.size.x - 12, 4), Color("#25252f"))
	draw_rect(Rect2(x + 6, building.end.y - 18, building.size.x - 12, 16), Color("#303543"))
	for row in range(int(y) + 94, int(building.end.y) - 20, 13):
		for col in range(int(x) + 6, int(building.end.x) - 17, 28):
			var shift := 7 if row % 2 == 0 else 0
			draw_rect(Rect2(col + shift, row, 16, 2), Color("#52515d"))
	var door := Layout.entrance(station)
	for column in range(int(x + 25), int(building.end.x - 62), 83):
		if absf(column + 27 - door.x) > 72.0:
			_draw_window(Vector2(column, y + 108), (column / 2) % 3 != 0)
	_draw_entry(door)
	if station:
		draw_rect(Rect2(door.x - 114, y + 93, 228, 33), Color("#202639"))
		draw_rect(Rect2(door.x - 112, y + 94, 224, 3), Color("#786c59"))
		draw_string(FONT, Vector2(door.x - 107, y + 119), "ПОЛИЦИЯ",
			HORIZONTAL_ALIGNMENT_CENTER, 214.0, 26, Color("#d9c5a5"))
	else:
		draw_rect(Rect2(door.x + 47, door.y - 57, 27, 28), Color("#282430"))
		draw_string(FONT, Vector2(door.x + 51, door.y - 36), "12",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#a99683"))


func _draw_side_building(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position + Vector2(7, 5), rect.size), INK)
	draw_rect(rect, Color("#383643"))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 65)), Color("#272633"))
	draw_rect(Rect2(rect.position + Vector2(0, 65), Vector2(rect.size.x, 8)), Color("#554954"))
	for x in [225, 310, 395]:
		_draw_window(Vector2(x, -237), x == 310)
	draw_rect(Rect2(253, -162, 173, 8), Color("#504650"))


func _draw_window(p: Vector2, lit: bool) -> void:
	draw_rect(Rect2(p - Vector2(2, 2), Vector2(57, 47)), INK)
	draw_rect(Rect2(p, Vector2(53, 43)), Color("#71666b"))
	draw_rect(Rect2(p + Vector2(4, 4), Vector2(45, 34)), Color("#706044") if lit else Color("#252e40"))
	if lit:
		draw_rect(Rect2(p + Vector2(8, 7), Vector2(35, 28)), Color("#a68a56"))
	draw_rect(Rect2(p + Vector2(24, 3), Vector2(4, 36)), Color("#423849"))
	draw_rect(Rect2(p + Vector2(2, 19), Vector2(48, 4)), Color("#423849"))
	draw_rect(Rect2(p + Vector2(-4, 40), Vector2(61, 5)), Color("#282531"))
	draw_rect(Rect2(p + Vector2(-3, 45), Vector2(57, 3)), Color("#584d53"))


func _draw_entry(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 48, p.y - 4, 96, 28), Color("#4d4953"))
	draw_rect(Rect2(p.x - 50, p.y + 17, 100, 4), Color("#777283"))
	draw_rect(Rect2(p.x - 43, p.y + 7, 86, 4), Color("#66606a"))
	draw_rect(Rect2(p.x - 37, p.y - 68, 74, 70), Color("#232331"))
	draw_rect(Rect2(p.x - 31, p.y - 61, 62, 59), Color("#4c505b"))
	draw_rect(Rect2(p.x - 24, p.y - 53, 20, 28), Color("#777052"))
	draw_rect(Rect2(p.x + 4, p.y - 53, 20, 28), Color("#797359"))
	draw_rect(Rect2(p.x - 2, p.y - 62, 4, 61), Color("#292a39"))
	draw_rect(Rect2(p.x + 5, p.y - 17, 9, 3), Color("#aa8d5b"))


func _draw_parked_car(p: Vector2, police: bool, tone := Color("#53606b")) -> void:
	draw_set_transform(p)
	draw_rect(Rect2(-65, -28, 136, 61), Color("#141824"))
	for x in [-43, 33]:
		draw_rect(Rect2(x, -31, 14, 62), Color("#11121a"))
	var base := Color("#92919b") if police else tone
	draw_rect(Rect2(-67, -19, 134, 38), INK)
	draw_rect(Rect2(-59, -25, 117, 50), INK)
	draw_rect(Rect2(-61, -20, 122, 40), base)
	draw_rect(Rect2(-54, -23, 106, 46), base)
	draw_rect(Rect2(-56, -21, 110, 4), base.lightened(0.18))
	draw_rect(Rect2(-57, 16, 109, 6), base.darkened(0.26))
	draw_rect(Rect2(-32, -17, 61, 34), Color("#272d3b"))
	draw_rect(Rect2(-26, -17, 44, 34), base.darkened(0.12))
	draw_rect(Rect2(-19, -14, 31, 4), base.lightened(0.25))
	draw_rect(Rect2(-32, -13, 7, 26), Color("#3d5060"))
	draw_rect(Rect2(18, -13, 10, 26), Color("#465762"))
	draw_rect(Rect2(-62, -14, 4, 7), Color("#c1b285"))
	draw_rect(Rect2(-62, 8, 4, 7), Color("#c1b285"))
	draw_rect(Rect2(57, -15, 5, 7), Color("#703b46"))
	draw_rect(Rect2(57, 8, 5, 7), Color("#703b46"))
	if police:
		draw_rect(Rect2(-57, 15, 108, 7), Color("#354b70"))
		draw_rect(Rect2(-7, -18, 12, 36), Color("#292c40"))
		draw_rect(Rect2(-4, -15, 6, 12), Color("#6578a7"))
		draw_rect(Rect2(-4, 4, 6, 11), Color("#a25662"))
		draw_string(FONT, Vector2(26, 6), "ДПС", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#3b4356"))
	draw_set_transform(Vector2.ZERO)


func _draw_utilities() -> void:
	for i in range(Layout.POWER.size() - 1):
		var left: Vector2 = Layout.POWER[i] + Vector2(0, -105)
		var right: Vector2 = Layout.POWER[i + 1] + Vector2(0, -105)
		for cable in [0, 10]:
			draw_polyline(PackedVector2Array([left + Vector2(0, cable),
				left.lerp(right, 0.29) + Vector2(0, 13 + cable),
				left.lerp(right, 0.66) + Vector2(0, 15 + cable),
				right + Vector2(0, cable)]), Color("#131824"), 3)
	for pole in Layout.POWER:
		draw_rect(Rect2(pole + Vector2(-4, -112), Vector2(8, 117)), Color("#2b252d"))
		draw_rect(Rect2(pole + Vector2(-2, -109), Vector2(2, 110)), Color("#5a4641"))
		draw_rect(Rect2(pole + Vector2(-19, -108), Vector2(38, 5)), Color("#3c3239"))
		for x in [-14, 0, 14]:
			draw_rect(Rect2(pole + Vector2(x - 2, -114), Vector2(4, 7)), Color("#797482"))
		draw_rect(Rect2(pole + Vector2(-7, -2), Vector2(14, 7)), Color("#1d1c25"))
	for lamp in Layout.LAMPS:
		var q: Vector2 = lamp[0]
		draw_rect(Rect2(q + Vector2(-5, -5), Vector2(12, 9)), INK)
		draw_rect(Rect2(q + Vector2(-2, -73), Vector2(5, 70)), Color("#31303e"))
		draw_rect(Rect2(q + Vector2(-1, -71), Vector2(2, 64)), Color("#595260"))
		draw_rect(Rect2(q + Vector2(0, -77), Vector2(26, 5)), Color("#333544"))
		draw_rect(Rect2(q + Vector2(20, -77), Vector2(18, 8)), Color("#41424f"))
		draw_rect(Rect2(q + Vector2(22, -69), Vector2(14, 4)),
			Color("#ffe2a1") if lamp[1] else Color("#484956"))


func _draw_drain(p: Vector2) -> void:
	draw_rect(Rect2(p, Vector2(23, 10)), Color("#131824"))
	for x in range(3, 22, 4):
		draw_rect(Rect2(p + Vector2(x, 2), Vector2(2, 6)), Color("#484750"))


func _draw_planter(p: Vector2) -> void:
	draw_rect(Rect2(p, Vector2(62, 31)), Color("#2e3038"))
	draw_rect(Rect2(p + Vector2(3, 3), Vector2(56, 25)), Color("#524b51"))
	draw_rect(Rect2(p + Vector2(6, 6), Vector2(50, 19)), Color("#252d31"))
	for x in [8, 20, 31, 43]:
		draw_rect(Rect2(p + Vector2(x, 7), Vector2(12, 13)), Color("#333d39"))
