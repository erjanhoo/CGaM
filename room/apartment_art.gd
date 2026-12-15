extends Node2D

const Detail = preload("res://story/surface_detail.gd")

const ROOM_W = 960
const ROOM_H = 640

const WOOD_TONES := [Color("#493c38"), Color("#55443b"), Color("#51423b"), Color("#453936")]
const BOOK_TONES := [Color("#793f39"), Color("#3a4a5a"), Color("#5e6043"), Color("#8f704d")]
const WALL := Color("#282a35")
const INK := Color("#211d24")
const BRASS := Color("#937251")
const BOOKSHELF := Rect2(280, -270, 120, 245)
const CASE_BOARD := Rect2(-130, -270, 178, 118)
const SOFA := Rect2(227, 71, 190, 86)
const LOW_TABLE := Rect2(257, 204, 107, 58)
const FILE_BOXES := Rect2(-405, 162, 103, 62)

func _draw() -> void:
	draw_wood_floor()
	Detail.scatter(self,Rect2(-425,-214,833,468),"room",365)
	draw_carpet()
	draw_walls()
	draw_desk()
	draw_documents()
	draw_empty_bottle()
	draw_bookshelf()
	_draw_case_board()
	draw_desk_lamp()
	_draw_desk_tools()
	draw_chair()
	_draw_living_area()
	draw_dust()


# WOODEN FLOOR
func draw_wood_floor() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 824
	var floor_bounds := Rect2(-480, -320, ROOM_W, ROOM_H)
	for y in range(-320, 320, 24):
		var offset := 48 if floori(y / 24.0) % 2 == 0 else 0
		for x in range(-576 + offset, 480, 96):
			var plank := Rect2(x, y, 96, 24).intersection(floor_bounds)
			if not plank.has_area():
				continue
			var color: Color = WOOD_TONES[random.randi_range(0, WOOD_TONES.size() - 1)]
			draw_rect(plank, Color("#302824"))
			draw_rect(Rect2(plank.position + Vector2(2, 2), plank.size - Vector2(2, 2)), color)
			draw_rect(Rect2(plank.position + Vector2(2, 2), Vector2(plank.size.x - 2, 2)), color.lightened(0.11))
			for i in range(10):
				var grain_x := random.randi_range(2, int(plank.size.x) - 4)
				var grain_y := random.randi_range(4, int(plank.size.y) - 2)
				var width := mini(random.randi_range(2, 19), int(plank.size.x) - grain_x)
				var tone := color.darkened(0.10) if i % 2 == 0 else color.lightened(0.06)
				draw_rect(Rect2(plank.position + Vector2(grain_x, grain_y), Vector2(width, 2)), tone)
			if plank.size.x > 25 and plank.size.y > 10:
				draw_rect(Rect2(plank.position + Vector2(6, 7), Vector2(2, 2)), Color("#322b2a"))
				draw_rect(Rect2(plank.position + Vector2(6, 17), Vector2(2, 2)), Color("#322b2a"))


func draw_carpet() -> void:
	var rug := Rect2(-186, -90, 372, 246)
	draw_rect(Rect2(rug.position + Vector2(4, 6), rug.size), Color("#30232a"))
	draw_rect(rug, Color("#654349"))
	draw_rect(rug.grow(-4), Color("#4b3038"))
	draw_rect(rug.grow(-12), Color("#693e44"))
	draw_rect(rug.grow(-16), Color("#56343d"))
	draw_rect(rug.grow(-26), Color("#886958"))
	draw_rect(rug.grow(-28), Color("#503239"))
	for x in range(-166, 178, 16):
		_draw_cross(Vector2(x, -70), BRASS)
		_draw_cross(Vector2(x, 136), BRASS)
	for y in range(-54, 133, 16):
		_draw_cross(Vector2(-166, y), BRASS)
		_draw_cross(Vector2(166, y), BRASS)
	for x in range(-128, 146, 32):
		for y in range(-42, 126, 32):
			_draw_cross(Vector2(x, y), Color("#815761"))
	for x in range(-174, 182, 8):
		draw_rect(Rect2(x, -94, 4, 4), Color("#754f4b"))
		draw_rect(Rect2(x, 156, 4, 4), Color("#754f4b"))


func _draw_cross(center: Vector2, color: Color) -> void:
	draw_rect(Rect2(center + Vector2(-4, -2), Vector2(8, 4)), color)
	draw_rect(Rect2(center + Vector2(-2, -4), Vector2(4, 8)), color)


func draw_walls() -> void:
	draw_rect(Rect2(-480, -320, 960, 32), WALL)
	draw_rect(Rect2(-480, 288, 960, 32), WALL)
	draw_rect(Rect2(-480, -320, 32, 640), WALL)
	draw_rect(Rect2(448, -320, 32, 640), WALL)
	for x in range(-448, 446, 32):
		draw_rect(Rect2(x, -312, 30, 20), Color("#353541"))
		draw_rect(Rect2(x, -312, 30, 2), Color("#41414b"))
		draw_rect(Rect2(x + 1, 296, 28, 18), Color("#333440"))
	for y in range(-286, 286, 32):
		draw_rect(Rect2(-472, y, 18, 30), Color("#353541"))
		draw_rect(Rect2(454, y, 18, 30), Color("#353541"))
	draw_rect(Rect2(-448, -290, 896, 6), Color("#674f40"))
	draw_rect(Rect2(-448, -290, 896, 2), Color("#8a6a50"))
	draw_rect(Rect2(-448, -284, 896, 4), Color("#342a29"))
	draw_rect(Rect2(-450, -286, 4, 576), Color("#51423b"))
	draw_rect(Rect2(446, -286, 4, 576), Color("#51423b"))
	draw_rect(Rect2(-46, 282, 92, 38), Color("#2c2429"))
	draw_rect(Rect2(-40, 286, 80, 30), Color("#57443b"))
	draw_rect(Rect2(-36, 286, 72, 3), Color("#765a46"))
	draw_rect(Rect2(25, 302, 7, 4), BRASS)


# DETECTIVE'S DESK
func draw_desk() -> void:
	var desk = Rect2(-365, -235, 230, 105)

	draw_rect(Rect2(desk.position + Vector2(6, 10), desk.size), INK)
	draw_rect(desk, Color("#38271f"))
	draw_rect(desk.grow(-6), Color("#77533b"))
	draw_rect(desk.grow(-12), Color("#62432f"))
	draw_rect(Rect2(-355, -228, 210, 4), Color("#8e6447"))
	for i in range(12):
		var x := -350 + ((41 * i) % 162)
		var y := -221 + ((17 * i) % 74)
		draw_rect(Rect2(x, y, 26 + ((7 * i) % 20), 2), Color("#705039"))

	# Desk drawers
	draw_rect(
		Rect2(-355, -128, 65, 15),
		Color("#493023")
	)
	draw_rect(Rect2(-326, -122, 6, 4), BRASS)


# SCATTERED DOCUMENTS
func draw_documents() -> void:
	for i in range(7):
		var x = -343 + (i % 4) * 48
		var y = -220 + floori(i / 4.0) * 38

		draw_rect(
			Rect2(x + 2, y + 2, 32, 26),
			Color("#43382f")
		)

		draw_rect(Rect2(x, y, 32, 26), Color("#c2ae8e"))
		draw_rect(Rect2(x, y, 32, 2), Color("#d2bd9a"))
		for line in range(3):
			draw_line(
				Vector2(x + 5, y + 7 + line * 5),
				Vector2(x + 25, y + 7 + line * 5),
				Color("#665a50"),
				1.0
			)


# Empty bottle lying on the desk.
func draw_empty_bottle() -> void:
	draw_set_transform(Vector2(-240, -189), -0.36)
	draw_rect(Rect2(-16, -7, 31, 14), Color("#293638"))
	draw_rect(Rect2(14, -3, 11, 6), Color("#334344"))
	draw_rect(Rect2(23, -4, 3, 8), Color("#475356"))
	draw_rect(Rect2(-7, -6, 13, 12), Color("#777262"))
	draw_line(Vector2(-15, -5), Vector2(11, -5), Color("#56635e"), 1.2)
	draw_line(Vector2(-15, 5), Vector2(9, 5), Color("#202a2b"), 1.2)
	draw_set_transform(Vector2.ZERO)


# BOOKSHELF
func draw_bookshelf() -> void:
	draw_rect(Rect2(284, -263, 119, 241), INK)
	draw_rect(BOOKSHELF, Color("#2a1b18"))
	draw_rect(BOOKSHELF.grow(-7), Color("#68432e"))

	for row in range(3):
		var yy := -249 + row * 60

		draw_rect(
			Rect2(290, yy + 43, 100, 7),
			Color("#251916")
		)

		for book in range(7):
			var height := 25 + ((book * 7 + row * 9) % 16)
			var x := 294 + book * 13
			var bottom := yy + 42
			var color: Color = BOOK_TONES[(book + row) % BOOK_TONES.size()]
			draw_rect(Rect2(x, bottom - height, 10, height), color)
			draw_rect(Rect2(x, bottom - height, 2, height), color.lightened(0.22))
			draw_rect(Rect2(x + 3, bottom - 12, 5, 2), BRASS)
			draw_rect(Rect2(x + 8, bottom - height, 2, height), color.darkened(0.35))

	draw_rect(Rect2(287, -72, 106, 39), Color("#392822"))
	draw_rect(Rect2(287, -72, 106, 4), Color("#805b43"))
	for x in [290, 342]:
		draw_rect(Rect2(x, -64, 48, 27), Color("#624838"))
		draw_rect(Rect2(x + 2, -63, 44, 3), Color("#806149"))
		draw_rect(Rect2(x + 16, -55, 15, 7), Color("#a08b69"))
		draw_rect(Rect2(x + 19, -53, 9, 3), Color("#594c44"))
	draw_rect(Rect2(284, -33, 112, 6), Color("#503629"))


func _draw_case_board() -> void:
	var board := CASE_BOARD
	draw_rect(Rect2(board.position + Vector2(4, 6), board.size), INK)
	draw_rect(board, Color("#5e4236"))
	draw_rect(board.grow(-4), Color("#8c6650"))
	draw_rect(board.grow(-8), Color("#584239"))

	var map := Rect2(-88, -253, 71, 66)
	draw_rect(map, Color("#a89a72"))
	for y in range(-249, -191, 10):
		draw_rect(Rect2(-84, y, 63, 2), Color("#938468"))
	for x in range(-82, -20, 12):
		draw_rect(Rect2(x, -250, 2, 59), Color("#938468"))
	draw_polyline(PackedVector2Array([
		Vector2(-82, -235), Vector2(-65, -239), Vector2(-54, -224),
		Vector2(-46, -214), Vector2(-27, -213), Vector2(-19, -201),
	]), Color("#59666a"), 2)
	draw_polyline(PackedVector2Array([
		Vector2(-77, -202), Vector2(-65, -214), Vector2(-49, -211),
		Vector2(-43, -231), Vector2(-28, -240),
	]), Color("#ded0a0"), 2)
	_draw_case_photo(Rect2(-121, -252, 29, 30), Color("#626572"))
	_draw_case_photo(Rect2(1, -248, 33, 31), Color("#545e59"))
	_draw_case_photo(Rect2(-7, -200, 29, 32), Color("#5a5355"))
	_draw_index_card(Rect2(-116, -207, 34, 34))
	_draw_index_card(Rect2(-70, -180, 47, 19))

	var pins := PackedVector2Array([
		Vector2(-107, -246), Vector2(-55, -225), Vector2(16, -240),
		Vector2(8, -192), Vector2(-100, -203), Vector2(-51, -175),
	])
	for links in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(1, 3), Vector2i(4, 1), Vector2i(3, 5)]:
		draw_line(pins[links.x], pins[links.y], Color("#9b403d"), 2)
	for pin in pins:
		draw_rect(Rect2(pin - Vector2(2, 2), Vector2(4, 4)), Color("#cf6550"))
		draw_rect(Rect2(pin - Vector2(2, 2), Vector2(2, 2)), Color("#eca581"))


func _draw_living_area() -> void:
	draw_rect(Rect2(SOFA.position + Vector2(5, 8), SOFA.size), INK)
	draw_rect(SOFA, Color("#373837"))
	draw_rect(SOFA.grow(-5), Color("#53564b"))
	draw_rect(Rect2(238, 80, 172, 14), Color("#6d6b56"))
	for x in [244, 301, 358]:
		draw_rect(Rect2(x, 104, 51, 41), Color("#676551"))
		draw_rect(Rect2(x + 2, 105, 46, 3), Color("#79725e"))
		draw_rect(Rect2(x + 4, 141, 44, 3), Color("#474b42"))
	draw_rect(Rect2(228, 94, 12, 55), Color("#4b4c43"))
	draw_rect(Rect2(404, 94, 12, 55), Color("#4b4c43"))
	draw_colored_polygon(PackedVector2Array([Vector2(371, 82), Vector2(397, 83), Vector2(396, 132),
		Vector2(374, 151), Vector2(367, 121)]), Color("#585058"))
	for y in range(89, 137, 8):
		draw_rect(Rect2(372, y, 18, 2), Color("#756771"))
	draw_rect(Rect2(LOW_TABLE.position + Vector2(4, 7), LOW_TABLE.size), INK)
	draw_rect(LOW_TABLE, Color("#5a4236"))
	draw_rect(LOW_TABLE.grow(-5), Color("#765443"))
	_draw_index_card(Rect2(279, 218, 32, 22))
	draw_rect(Rect2(319, 212, 17, 15), Color("#a79a81"))
	draw_rect(Rect2(324, 215, 8, 8), Color("#483a35"))
	draw_rect(Rect2(336, 216, 6, 7), Color("#a79a81"), false, 2)
	for i in 2:
		var box := Rect2(FILE_BOXES.position + Vector2(i * 44, (1 - i) * 15), Vector2(59, 44))
		draw_rect(Rect2(box.position + Vector2(4, 5), box.size), INK)
		draw_rect(box, Color("#6f604f"))
		draw_rect(Rect2(box.position, Vector2(59, 7)), Color("#a18a65"))
		_draw_index_card(Rect2(box.position + Vector2(9, 15), Vector2(23, 18)))


func _draw_case_photo(rect: Rect2, shade: Color) -> void:
	draw_rect(Rect2(rect.position + Vector2(2, 2), rect.size), INK)
	draw_rect(rect, Color("#b7ac91"))
	var image := rect.grow(-3)
	image.size.y -= 3
	draw_rect(image, shade)
	draw_rect(Rect2(image.position + Vector2(3, 9), Vector2(5, image.size.y - 10)), shade.darkened(0.45))
	draw_rect(Rect2(image.position + Vector2(9, 5), Vector2(6, image.size.y - 6)), shade.darkened(0.35))
	draw_rect(Rect2(image.position + Vector2(15, 11), Vector2(6, image.size.y - 12)), shade.darkened(0.5))


func _draw_index_card(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position + Vector2(2, 2), rect.size), INK)
	draw_rect(rect, Color("#b9a575"))
	for y in range(6, int(rect.size.y) - 3, 6):
		var width := rect.size.x - 9 - (y % 5)
		draw_rect(Rect2(rect.position + Vector2(4, y), Vector2(width, 2)), Color("#70614c"))


func _draw_desk_tools() -> void:
	# Open casebook with a red pencil, plus a small magnifier.
	draw_rect(Rect2(-326, -181, 57, 32), INK)
	draw_rect(Rect2(-324, -183, 53, 30), Color("#7a5e48"))
	draw_rect(Rect2(-322, -182, 22, 25), Color("#bfa989"))
	draw_rect(Rect2(-298, -182, 24, 25), Color("#cbb797"))
	for y in range(-176, -160, 5):
		draw_rect(Rect2(-319, y, 15, 2), Color("#746253"))
		draw_rect(Rect2(-294, y, 16, 2), Color("#746253"))
	draw_line(Vector2(-318, -155), Vector2(-281, -173), Color("#8f4942"), 3)
	draw_rect(Rect2(-232, -157, 13, 4), Color("#9a7754"))
	draw_circle(Vector2(-238, -160), 9, INK)
	draw_circle(Vector2(-238, -160), 6, Color("#62706c"))
	draw_rect(Rect2(-242, -164, 6, 2), Color("#8b9c95"))


# The desk lamp is off in the present-day room.
func draw_desk_lamp() -> void:
	var p := Vector2(-340, -190)
	draw_rect(Rect2(p + Vector2(-12, -8), Vector2(24, 16)), Color("#332c2c"))
	draw_rect(Rect2(p + Vector2(-8, -12), Vector2(16, 24)), Color("#332c2c"))
	draw_rect(Rect2(p + Vector2(-7, -7), Vector2(14, 12)), Color("#706458"))
	draw_rect(Rect2(p + Vector2(-5, -5), Vector2(10, 3)), Color("#897b62"))


func draw_dust() -> void:
	var flecks := RandomNumberGenerator.new()
	flecks.seed = 213
	for i in 310:
		var p := Vector2(flecks.randi_range(-220, 220), flecks.randi_range(-141, 140)) * 2.0
		draw_rect(Rect2(p, Vector2(2, 2)), Color(0.61, 0.60, 0.54, flecks.randf_range(0.13, 0.32)))


# CHAIR
func draw_chair() -> void:
	draw_rect(
		Rect2(-280, -95, 70, 50),
		Color("#332624")
	)

	draw_rect(
		Rect2(-270, -90, 50, 36),
		Color("#62463a")
	)
	draw_rect(Rect2(-270, -92, 50, 4), Color("#846153"))
	draw_rect(Rect2(-270, -66, 50, 8), Color("#49342f"))
	for x in range(-265, -221, 10):
		draw_rect(Rect2(x, -86, 2, 19), Color("#594036"))
