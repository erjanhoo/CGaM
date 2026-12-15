extends Node2D

const Detail = preload("res://story/surface_detail.gd")

const Layout = preload("res://story/hospital/hospital_layout.gd")
const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const BLACK := Color("#10151a")
const STEEL := Color("#515e62")
const LABEL := Color("#d1c295")
const TILE_COLORS := [Color("#32393a"), Color("#354043"), Color("#3b4545"), Color("#3f4541")]

var gate_open := false
var mark_readable := false
var slip_taken := false


func _draw() -> void:
	draw_rect(Rect2(-2000, -1600, 4000, 3200), Color("#0e1319"))
	_draw_floor()
	Detail.scatter(self,Rect2(-501,-152,971,393),"room",640)
	Detail.scatter(self,Rect2(-412,-86,817,246),"wet",9)
	_draw_walls()
	_draw_reception()
	_draw_ward()
	_draw_archive()


func _draw_floor() -> void:
	var floor_area := Rect2(-520, -182, 1040, 451)
	draw_rect(floor_area, Color("#222b30"))
	for row in 14:
		for column in 32:
			var at := Vector2(-518 + column * 32, -180 + row * 32)
			var seed := row * 47 + column * 31
			var tint: Color = TILE_COLORS[posmod(seed ^ (seed >> 3), TILE_COLORS.size())]
			draw_rect(Rect2(at, Vector2(30, 30)), tint)
			if seed % 5 == 0:
				draw_rect(Rect2(at + Vector2(5, 23), Vector2(12, 2)), tint.darkened(0.19))
			if seed % 7 == 0:
				draw_rect(Rect2(at + Vector2(2, 5), Vector2(5, 3)), tint.lightened(0.09))
			for fleck in 3:
				var x := 3 + (seed * (fleck + 3)) % 23
				var y := 3 + (seed * (fleck + 7)) % 22
				draw_rect(Rect2(at + Vector2(x, y), Vector2(2 + fleck % 2, 2)), tint.lightened(0.04))
			if seed % 13 == 0:
				draw_rect(Rect2(at + Vector2(1, 29), Vector2(12, 1)), tint.lightened(0.13))
	for y in [105, 111]:
		draw_rect(Rect2(-508, y, 1004, 2), Color("#6e6956"))
	draw_rect(Rect2(-458, 239, 107, 18), Color("#232d2d"))
	for x in range(-454, -356, 7):
		draw_rect(Rect2(x, 246, 4, 3), Color("#625744"))


func _draw_walls() -> void:
	var wall := Layout.NORTH_WALL
	draw_rect(wall, BLACK)
	draw_rect(Rect2(wall.position + Vector2(6, 7), Vector2(wall.size.x - 12, 48)), Color("#535f61"))
	draw_rect(Rect2(wall.position + Vector2(6, 55), Vector2(wall.size.x - 12, 38)), Color("#344649"))
	draw_rect(Rect2(-514, -227, 1028, 3), Color("#7b7e70"))
	draw_rect(Rect2(-514, -190, 1028, 5), Color("#171e23"))
	for x in range(-499, 508, 41):
		draw_rect(Rect2(x, -224, 2, 31), Color("#2c3a3f"))
	for x in [-466, -181, 42]:
		_window(Vector2(x, -267))
	for x in [-384, -124, 152, 364, 489]:
		draw_rect(Rect2(x, -268, 19, 7), BLACK)
		draw_rect(Rect2(x + 2, -266, 15, 3), Color("#c4c6a1"))
	for wall_piece: Rect2 in [Layout.PARTITION_NORTH, Layout.PARTITION_SOUTH]:
		draw_rect(wall_piece, BLACK)
		draw_rect(wall_piece.grow(-4), Color("#3d4a50"))
		draw_rect(Rect2(wall_piece.position + Vector2(5, 4), Vector2(4, wall_piece.size.y - 8)), STEEL)
	if gate_open:
		draw_rect(Rect2(-77, 37, 34, 4), STEEL)
		draw_rect(Rect2(-77, 141, 34, 4), STEEL)
	else:
		draw_rect(Layout.WARD_GATE, BLACK)
		draw_rect(Layout.WARD_GATE.grow(-4), STEEL)
		for y in range(45, 142, 12):
			draw_rect(Rect2(-72, y, 24, 3), Color("#242e32"))
		draw_rect(Rect2(-72, 93, 6, 8), Color("#ba8052"))
	draw_rect(Rect2(-520, 258, 1040, 11), BLACK)
	draw_rect(Rect2(-520, -182, 8, 440), BLACK)
	draw_rect(Rect2(512, -182, 8, 440), BLACK)
	_sign(Vector2(-440, 226), "ВЫХОД", 74)


func _draw_reception() -> void:
	var desk := Layout.DESK
	draw_rect(Rect2(desk.position + Vector2(7, 6), desk.size + Vector2(4, 8)), Color("#161f27"))
	draw_rect(desk, BLACK)
	draw_rect(desk.grow(-4), Color("#69594a"))
	draw_rect(Rect2(desk.position + Vector2(4, 35), Vector2(desk.size.x - 8, 21)), Color("#403932"))
	draw_rect(Rect2(desk.position + Vector2(6, 32), Vector2(desk.size.x - 12, 3)), Color("#8b7656"))
	var register: Rect2 = Layout.TARGETS[&"register"]
	draw_rect(register, Color("#302923"))
	draw_rect(register.grow(-4), Color("#b4a582"))
	draw_rect(Rect2(-321, -144, 2, 27), Color("#71614c"))
	for y in [-140, -134, -128, -122]:
		draw_rect(Rect2(-335, y, 10, 1), Color("#776750"))
		draw_rect(Rect2(-314, y, 13, 1), Color("#776750"))
	draw_rect(Rect2(-420, -143, 28, 19), BLACK)
	draw_rect(Rect2(-416, -141, 20, 6), Color("#545e5b"))
	draw_rect(Rect2(-260, -139, 21, 22), Color("#a3a386"))
	draw_rect(Rect2(-257, -135, 13, 2), Color("#6c6858"))
	_sign(Vector2(-399, -248), "РЕГИСТРАТУРА", 150)
	draw_rect(Layout.BENCH, BLACK)
	draw_rect(Layout.BENCH.grow(-4), Color("#6a5850"))
	for y in [105, 126, 146]:
		draw_rect(Rect2(-474, y, 37, 2), Color("#a38967"))
	for i in 3:
		var x := Layout.WAITING_SEATS.position.x + i * 41
		draw_rect(Rect2(x, 204, 32, 23), BLACK)
		draw_rect(Rect2(x + 2, 206, 28, 14), Color("#526156"))
		draw_rect(Rect2(x + 3, 206, 26, 3), Color("#6c7668"))
		draw_rect(Rect2(x + 4, 224, 4, 5), Color("#222d35"))
		draw_rect(Rect2(x + 24, 224, 4, 5), Color("#222d35"))
	draw_rect(Layout.RADIATOR, BLACK)
	draw_rect(Rect2(-184, -156, 49, 19), Color("#5e696a"))
	for x in range(-181, -138, 7):
		draw_rect(Rect2(x, -155, 3, 17), Color("#384347"))
	draw_rect(Rect2(-205, -139, 19, 4), Color("#626258"))


func _draw_ward() -> void:
	var bed := Layout.WARD_BED
	draw_rect(bed, BLACK)
	draw_rect(bed.grow(-4), Color("#797d69"))
	draw_rect(Rect2(27, -139, 95, 71), Color("#a19d87"))
	draw_rect(Rect2(28, -110, 93, 49), Color("#55675f"))
	draw_rect(Rect2(40, -106, 10, 33), Color("#4c5c56"))
	draw_rect(Rect2(94, -105, 9, 36), Color("#627369"))
	draw_rect(Rect2(30, -84, 89, 3), Color("#708274"))
	draw_rect(Rect2(32, -152, 85, 10), Color("#bcbaa0"))
	draw_rect(Rect2(30, -61, 88, 4), STEEL)
	var table := Layout.WARD_TABLE
	draw_rect(Rect2(table.position + Vector2(3, 5), table.size), BLACK)
	draw_rect(table, Color("#625b50"))
	draw_rect(table.grow(-4), Color("#857865"))
	draw_rect(Rect2(table.position + Vector2(12, 9), Vector2(11, 12)), Color("#b2b5a5"))
	draw_rect(Rect2(table.position + Vector2(15, 11), Vector2(6, 5)), Color("#454f4f"))
	var tracing_board := Layout.WARD_BOARD
	draw_rect(tracing_board, BLACK)
	draw_rect(tracing_board.grow(-3), Color("#4b5552"))
	var line := PackedVector2Array([Vector2(3, 11), Vector2(12, 8), Vector2(20, 13),
		Vector2(14, 17), Vector2(9, 13)])
	draw_polyline(Transform2D(0.0, tracing_board.position) * line, Color("#b5b5a4"), 2)
	_sign(Vector2(164, -268), "ПАЛАТА 07", 97)
	var board := Layout.MARK
	draw_rect(board.grow(4), Color("#4b5150"))
	draw_rect(board, Color("#5d635b"))
	for i in 7:
		draw_rect(Rect2(board.position + Vector2(2 + (i * 33) % 70, (i * 23) % 52),
			Vector2(5 + i * 2, 3)), Color("#535952"))
	var ink := Color("#dac394") if mark_readable else Color("#60645a")
	var spiral := PackedVector2Array([
		Vector2(331, -216), Vector2(337, -216), Vector2(337, -209), Vector2(325, -209),
		Vector2(325, -222), Vector2(344, -222), Vector2(344, -203), Vector2(319, -203),
		Vector2(319, -228), Vector2(349, -228), Vector2(349, -197),
	])
	draw_polyline(spiral, ink, 2)
	if mark_readable:
		draw_string(FONT, Vector2(352, -203), "07", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)


func _draw_archive() -> void:
	var door := Layout.ARCHIVE
	draw_rect(door.grow(3), BLACK)
	draw_rect(door, Color("#3c494e"))
	draw_rect(door.grow(-5), Color("#475356"))
	draw_rect(Rect2(466, -224, 7, 4), LABEL)
	draw_rect(Rect2(405, -189, 63, 5), BLACK)
	_sign(Vector2(400, -255), "АРХИВ", 76)
	if not slip_taken:
		draw_rect(Rect2(424, -184, 23, 9), Color("#bfb79a"))
		draw_rect(Rect2(429, -183, 9, 2), Color("#685e52"))
	var cabinet := Layout.FILE_CABINET
	draw_rect(cabinet, BLACK)
	draw_rect(cabinet.grow(-4), STEEL)
	for x in [327, 370, 413]:
		draw_rect(Rect2(x, 144, 36, 25), Color("#263339"))
		draw_rect(Rect2(x + 11, 149, 15, 3), LABEL)


func _window(at: Vector2) -> void:
	draw_rect(Rect2(at, Vector2(58, 54)), BLACK)
	draw_rect(Rect2(at + Vector2(4, 4), Vector2(50, 44)), Color("#30454e"))
	draw_rect(Rect2(at + Vector2(8, 8), Vector2(16, 25)), Color("#465963"))
	for x in [14, 28, 42]:
		draw_rect(Rect2(at + Vector2(x, 0), Vector2(3, 49)), Color("#18242c"))
	draw_rect(Rect2(at + Vector2(0, 29), Vector2(58, 3)), Color("#18242c"))


func _sign(at: Vector2, title: String, width: float) -> void:
	draw_rect(Rect2(at, Vector2(width, 21)), BLACK)
	draw_rect(Rect2(at + Vector2.ONE, Vector2(width - 2, 19)), Color("#50554d"))
	draw_string(FONT, at + Vector2(0, 15), title, HORIZONTAL_ALIGNMENT_CENTER, width, 14, LABEL)
