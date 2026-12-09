extends Node2D

const HULL := Rect2(-458, -244, 916, 488)
const PANEL := Rect2(306, -56, 68, 114)
const SEATS := [
	Rect2(-250, -160, 86, 101), Rect2(-250, 73, 86, 105),
	Rect2(-108, -160, 86, 101), Rect2(-108, 73, 86, 105),
	Rect2(35, -160, 86, 101), Rect2(35, 73, 86, 105),
	Rect2(178, -160, 86, 101), Rect2(178, 73, 86, 105),
]
const MARKS := [
	Vector2(-124, 11), Vector2(-82, -5), Vector2(-40, 10), Vector2(2, -5),
	Vector2(49, 5), Vector2(94, -4), Vector2(139, 10), Vector2(188, 13), Vector2(232, 3), Vector2(283, 22),
]
const INK := Color("#15101a")
const PIXEL = preload("res://assets/fonts/LanaPixel.ttf")
var revealed := false
var opened := false
var ring_known := false


func _draw() -> void:
	draw_rect(Rect2(-620, -370, 1240, 740), Color("#100f18"))
	var shell := PackedVector2Array([Vector2(-470, 59), Vector2(-448, -191), Vector2(-368, -241),
		Vector2(358, -241), Vector2(433, -194), Vector2(456, -112), Vector2(470, 102), Vector2(440, 179),
		Vector2(368, 241), Vector2(-366, 241), Vector2(-440, 204)])
	draw_colored_polygon(shell, Color("#302b36"))
	draw_polyline(shell, Color("#393742"), 9)
	draw_rect(Rect2(-402, -194, 808, 390), Color("#282932"))
	draw_rect(Rect2(-379, -57, 759, 131), Color("#32323d"))
	_draw_floor()
	_draw_walls()
	_draw_doors()
	for i in SEATS.size():
		var seat: Rect2 = SEATS[i]
		_draw_seat(seat, i == 2)
		draw_string(PIXEL, seat.position + Vector2(56, 15), ["1A", "1B", "2A", "2B", "3A", "3B", "4A", "4B"][i],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8a8272"))
	_draw_cracks()
	if revealed:
		for i in MARKS.size():
			_draw_print(MARKS[i], -1.0 if i % 2 == 0 else 1.0)
		_draw_panel()
	if revealed:
		draw_rect(Rect2(-197, 120, 7, 3), Color("#67555b") if ring_known else Color("#938472"))


func _draw_floor() -> void:
	var palette := [Color("#3a3640"), Color("#282a34"), Color("#42404a"), Color("#30313c")]
	var random := RandomNumberGenerator.new()
	random.seed = 54721
	for n in range(1250):
		var point := Vector2(random.randi_range(-198, 198) * 2, random.randi_range(-94, 94) * 2)
		var size := Vector2(2.0 * random.randi_range(1, 6), 2.0)
		draw_rect(Rect2(point, size), palette[n % 4])
	for y in [-184, -139, -56, 71, 147, 184]:
		draw_line(Vector2(-396, y), Vector2(393, y), Color("#1d1e28"), 3)
	for x in range(-358, 371, 88):
		draw_line(Vector2(x, -54), Vector2(x + 7, 70), Color("#282530"), 2)
	for p in [Vector2(-349, 162), Vector2(-111, 34), Vector2(57, -12), Vector2(271, 144), Vector2(364, -92)]:
		draw_rect(Rect2(p, Vector2(36, 7)), Color("#25232b"))
		draw_rect(Rect2(p + Vector2(9, 3), Vector2(19, 2)), Color("#5a4c55"))


func _draw_walls() -> void:
	for y in [-224, 178]:
		draw_rect(Rect2(-388, y, 780, 48), Color("#46424b"))
		draw_rect(Rect2(-385, y + 6, 772, 3), Color("#6b5960"))
		draw_rect(Rect2(-385, y + 42, 772, 7), Color("#241c29"))
		for x in range(-362, 371, 72):
			draw_rect(Rect2(x, y + 12, 51, 23), Color("#1d1924"))
			draw_rect(Rect2(x + 3, y + 14, 47, 17), Color("#393945"))
			draw_line(Vector2(x + 4, y + 13), Vector2(x + 49, y + 13), Color("#60505d"), 2)
	_draw_window(Rect2(39, -213, 50, 24))
	_draw_window(Rect2(-104, -213, 50, 24))
	_draw_window(Rect2(254, -213, 50, 24))
	draw_polyline(PackedVector2Array([Vector2(267, -221), Vector2(279, -223),
		Vector2(284, -215), Vector2(277, -209), Vector2(272, -214), Vector2(276, -217)]), Color("#6b4852"), 2)


func _draw_window(window: Rect2) -> void:
	draw_rect(window, INK)
	draw_rect(window.grow(-4), Color("#554450"))
	var mid := window.get_center()
	draw_polyline(PackedVector2Array([Vector2(window.position.x + 6, mid.y + 6), mid + Vector2(-6, -4),
		mid + Vector2(1, 7), Vector2(window.end.x - 4, mid.y - 4)]), Color("#7e6370"), 2)


func _draw_doors() -> void:
	for x in [-425, 366]:
		var door := Rect2(x, 65 if x < 0 else -68, 56, 130)
		draw_rect(door, Color("#1e1924"))
		draw_rect(door.grow(-6), Color("#55505b"))
		draw_rect(Rect2(door.position + Vector2(8, 14), Vector2(36, 77)), Color("#373644"))
		draw_rect(Rect2(door.position + Vector2(34, 56), Vector2(9, 16)), Color("#93815f"))
		draw_line(door.position + Vector2(11, 18), door.end - Vector2(12, 17), Color("#6c545f"), 2)


func _draw_seat(seat: Rect2, wet: bool) -> void:
	draw_rect(Rect2(seat.position + Vector2(8, 8), seat.size), Color("#1a1924"))
	draw_rect(seat, INK)
	draw_rect(seat.grow(-5), Color("#47404a"))
	draw_rect(Rect2(seat.position + Vector2(9, 20), Vector2(66, 66)), Color("#53515d") if wet else Color("#5b4c53"))
	draw_rect(Rect2(seat.position + Vector2(8, 12), Vector2(70, 11)), Color("#715963"))
	draw_rect(Rect2(seat.position + Vector2(11, 79), Vector2(58, 9)), Color("#473840"))
	draw_rect(Rect2(seat.position + Vector2(5, 16), Vector2(6, 69)), Color("#797078"))
	draw_rect(Rect2(seat.position + Vector2(72, 16), Vector2(5, 69)), Color("#312e3a"))
	if wet:
		for offset in [Vector2(28, 24), Vector2(32, 31), Vector2(47, 60), Vector2(43, 56), Vector2(40, 64)]:
			draw_rect(Rect2(seat.position + offset, Vector2(14, 4)), Color("#384352"))


func _draw_cracks() -> void:
	for x in [-364, -283, 167, 273]:
		draw_polyline(PackedVector2Array([Vector2(x, 188), Vector2(x + 19, 159), Vector2(x + 35, 162),
			Vector2(x + 41, 128), Vector2(x + 65, 112)]), Color("#211b25"), 3)
	for p in [Vector2(-311, -119), Vector2(159, -192), Vector2(220, 156), Vector2(350, 165)]:
		draw_colored_polygon(PackedVector2Array([p, p + Vector2(30, -4), p + Vector2(12, 22)]), Color("#6b5d66"))


func _draw_print(p: Vector2, turn: float) -> void:
	draw_rect(Rect2(p, Vector2(11, 9)), Color("#9c4a57"))
	draw_rect(Rect2(p + Vector2(2.0 * turn, 1), Vector2(7, 6)), Color("#6e3041"))
	for x in [0, 3, 6, 9]:
		draw_rect(Rect2(p + Vector2(x + turn * 3.0, -5), Vector2(2, 6)), Color("#9c4a57"))


func _draw_panel() -> void:
	draw_rect(PANEL, Color("#733944"))
	draw_rect(PANEL.grow(-3), Color("#3c2936"))
	draw_rect(Rect2(PANEL.position + Vector2(10, 9), Vector2(43, 75)), Color("#1e1825") if opened else Color("#51414c"))
	var x := PANEL.position.x
	var y := PANEL.position.y
	draw_line(Vector2(x + 7, y + 8), Vector2(x + 59, y + 8), Color("#ae5e63"), 2)
	draw_rect(Rect2(x + 31, y + 82, 10, 4), Color("#8b7072"))
