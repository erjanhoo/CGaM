extends Node2D

const CABIN = preload("res://story/forest/cabin_floor.png")
const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const WINDOW = preload("res://assets/replacements/wreck/wreck_window_cracked.png")
const PRINTS = preload("res://assets/replacements/wreck/wreck_prints.png")
const CLOSED_PANEL = preload("res://assets/replacements/wreck/wreck_panel_closed.png")
const OPEN_PANEL = preload("res://assets/replacements/wreck/wreck_panel_open.png")
const SPIRAL = preload("res://assets/replacements/wreck/wreck_spiral.png")
const CAN_TAB = preload("res://assets/replacements/wreck/wreck_can_tab.png")
const ORIGIN := Vector2(-512, -288)
const SEAT_COLUMNS := [156, 322, 488, 654]
const SEAT_ROWS := [102, 170, 342, 410]
const WET_POSITION := Vector2(488, 102)
const WINDOW_POSITION := Vector2(488, 43)
const PRINTS_POSITION := Vector2(422, 192)
const PANEL_POSITION := Vector2(848, 382)
const SPIRAL_POSITION := Vector2(823, 403)
const CAN_TAB_POSITION := Vector2(692, 318)
const CASES := [Vector2(292, 380), Vector2(803, 124)]
const TARGETS := {
	&"door": Rect2(ORIGIN + Vector2(9, 232), Vector2(70, 112)),
	&"hatch": Rect2(ORIGIN + Vector2(944, 232), Vector2(70, 112)),
	&"seat": Rect2(ORIGIN + WET_POSITION + Vector2(19, 1), Vector2(82, 61)),
	&"window": Rect2(ORIGIN + WINDOW_POSITION, Vector2(52, 30)),
	&"prints": Rect2(ORIGIN + PRINTS_POSITION + Vector2(26, 5), Vector2(82, 99)),
	&"panel": Rect2(ORIGIN + PANEL_POSITION + Vector2(4, 2), Vector2(82, 69)),
	&"sigil": Rect2(ORIGIN + SPIRAL_POSITION + Vector2(5, 4), Vector2(35, 34)),
	&"ring": Rect2(ORIGIN + CAN_TAB_POSITION, Vector2(20, 20)),
}

var revealed := false
var opened := false
var ring_known := false
var spiral_known := false


static func seat_positions() -> Array[Vector2]:
	var positions: Array[Vector2] = []
	for x: int in SEAT_COLUMNS:
		for y: int in SEAT_ROWS:
			positions.append(Vector2(x, y))
	return positions


func _draw() -> void:
	draw_rect(Rect2(-2400, -1800, 4800, 3600), Color.BLACK)
	draw_texture_rect(CABIN, Rect2(ORIGIN, -ORIGIN * 2), false, Color("#bac6cf"))
	_luggage()
	for point in seat_positions():
		_seat(point)
	draw_set_transform(Vector2.ZERO)
	draw_texture(WINDOW, ORIGIN + WINDOW_POSITION)
	if revealed:
		draw_texture(PRINTS, ORIGIN + PRINTS_POSITION)
	draw_texture(OPEN_PANEL if opened else CLOSED_PANEL, ORIGIN + PANEL_POSITION)
	draw_texture(SPIRAL, ORIGIN + SPIRAL_POSITION, Color.WHITE if spiral_known else Color(1, 1, 1, 0.47))
	if revealed:
		var tone := Color("#89746e") if ring_known else Color("#ffebb0")
		draw_texture(CAN_TAB, ORIGIN + CAN_TAB_POSITION, tone)


static func seat_base(point: Vector2) -> Rect2:
	return Rect2(ORIGIN + point + Vector2(20, 8), Vector2(80, 49))


func _seat(point: Vector2) -> void:
	var damaged := point in [Vector2(156, 410), Vector2(322, 102), Vector2(654, 170)]
	var wet := point == WET_POSITION
	draw_set_transform(ORIGIN + point + Vector2(60, 32), -0.15 if damaged else 0.0)
	var edge := Color("#101421")
	var leather := Color("#407682") if wet else Color("#46546b")
	draw_rect(Rect2(-37, -20, 83, 56), Color("#090c17a0"))
	draw_rect(Rect2(-40, -30, 78, 61), edge)
	draw_rect(Rect2(-33, -23, 66, 46), Color("#253149"))
	draw_rect(Rect2(-28, -20, 44, 39), leather)
	draw_rect(Rect2(-28, -18, 5, 34), Color("#6a7b8e"))
	draw_rect(Rect2(-20, -17, 3, 32), Color("#2e4057"))
	for y in [-28, 20]:
		draw_rect(Rect2(-40, y, 63, 8), Color("#2d3548"))
		draw_rect(Rect2(-36, y, 51, 4), Color("#8591a1"))
	draw_rect(Rect2(11, -30, 28, 59), edge)
	draw_rect(Rect2(15, -27, 20, 50), leather)
	draw_rect(Rect2(16, -20, 15, 40), Color("#516783"))
	draw_rect(Rect2(18, -15, 14, 29), Color("#b1aea0") if not damaged else Color("#75685c"))
	if damaged:
		for i in 4:
			draw_rect(Rect2(-14 + i * 6, -13 + i * 6, 10, 6), Color("#302432"))
			draw_rect(Rect2(-9 + i * 6, -11 + i * 6, 6, 5), Color("#b59265"))
	elif wet:
		draw_rect(Rect2(-24, -9, 29, 13), Color("#234458"))
		draw_rect(Rect2(-14, 1, 19, 8), Color("#24495b"))
		draw_rect(Rect2(-22, -7, 11, 3), Color("#a4dcde"))
		draw_string(FONT, Vector2(10, -66), "3A", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffdf9c"))
	else:
		draw_rect(Rect2(-7, -20, 6, 18), edge)
		draw_rect(Rect2(-9, -7, 10, 6), Color("#979697"))


func _luggage() -> void:
	for p in CASES:
		draw_set_transform(ORIGIN + p, 0.26 if p.y > 200 else -0.35)
		draw_rect(Rect2(-9, -21, 18, 10), Color("#191921"), false, 4)
		draw_rect(Rect2(-25, -15, 50, 36), Color("#0e1120"))
		draw_rect(Rect2(-22, -12, 44, 27), Color("#975b3e"))
		draw_rect(Rect2(-20, -11, 40, 4), Color("#d7935c"))
		for x in [-13, 10]:
			draw_rect(Rect2(x, -12, 5, 29), Color("#49343a"))
			draw_rect(Rect2(x, 3, 5, 5), Color("#d5b773"))
	for p in [Vector2(271, 425), Vector2(320, 403), Vector2(815, 160),
			Vector2(850, 183), Vector2(624, 232), Vector2(362, 315)]:
		draw_set_transform(ORIGIN + p, sin(p.x) * 0.7)
		draw_rect(Rect2(-10, -7, 21, 14), Color("#c4b8a7"))
		draw_rect(Rect2(-8, -4, 12, 2), Color("#7c7272"))
		draw_rect(Rect2(-8, 0, 8, 2), Color("#7c7272"))
	draw_set_transform(Vector2.ZERO)
