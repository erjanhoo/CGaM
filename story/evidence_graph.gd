extends Control

signal picked(id: StringName)

const Catalog = preload("res://story/evidence_catalog.gd")
const Card = preload("res://story/evidence_card.gd")
const UI = preload("res://menu/interface_style.gd")
const CELL_HEIGHT := 110.0
const GAP := Vector2(22, 27)
const INSET := 13.0

var cards: Dictionary = {}
var links: Array[StringName] = []
var areas: Dictionary = {}
var order: Array[StringName] = Catalog.CHAPTER_ORDER
var pulse := 0.0
var flash: Tween


func _ready() -> void:
	resized.connect(_layout_cards)
	custom_minimum_size = Vector2(300, 270)


func populate(discovered: Array[StringName], edges: Array[StringName], card_order: Array[StringName]) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	cards.clear()
	order = card_order
	for id in order:
		if id in discovered:
			var card := Card.new()
			card.setup(Catalog.CARDS[id])
			card.pressed.connect(picked.emit.bind(id))
			add_child(card)
			cards[id] = card
	links = edges.duplicate()
	_layout_cards()


func show_selection(id: StringName) -> void:
	for key: StringName in cards:
		cards[key].set_pressed_no_signal(key == id)


func update_links(edges: Array[StringName]) -> void:
	links = edges.duplicate()
	if flash and flash.is_running():
		flash.kill()
	flash = create_tween()
	flash.tween_method(_set_pulse, 1.0, 0.0, 0.5)


func _set_pulse(value: float) -> void:
	pulse = value
	queue_redraw()


func _layout_cards() -> void:
	var columns := 2 if size.x < 525 else 3
	var cell_width := maxf(115.0, floorf((size.x - 2.0 * INSET - (columns - 1) * GAP.x) / columns))
	var rows := ceili(float(order.size()) / columns)
	custom_minimum_size.y = INSET * 2.0 + rows * CELL_HEIGHT + (rows - 1) * GAP.y
	areas.clear()
	for i in order.size():
		var id: StringName = order[i]
		var at := Vector2(INSET, INSET) + Vector2(i % columns, floorf(float(i) / columns)) * Vector2(cell_width + GAP.x, CELL_HEIGHT + GAP.y)
		var area := Rect2(at, Vector2(cell_width, CELL_HEIGHT))
		areas[id] = area
		if cards.has(id):
			cards[id].position = area.position
			cards[id].size = area.size
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#16181d"))
	draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color("#514437"), false)
	for y in range(8, int(size.y), 16):
		for x in range(8, int(size.x), 16):
			draw_rect(Rect2(x, y, 1, 1), Color("#333039"))
	for id: StringName in areas:
		if not cards.has(id):
			var field: Rect2 = areas[id]
			draw_rect(field, Color("#1b1d22"))
			_corners(field, Color("#504638"))
	for id: StringName in links:
		var link: Dictionary = Catalog.CONNECTIONS[id]
		var pair: Array = link.pair
		if cards.has(pair[0]) and cards.has(pair[1]):
			_draw_link(areas[pair[0]], areas[pair[1]], link.ink, link.route_offset)


func _draw_link(first: Rect2, second: Rect2, tint: Color, route_offset: float) -> void:
	var a := first.get_center()
	var b := second.get_center()
	if is_equal_approx(a.y, b.y):
		var before := a.x < b.x
		a.x = first.end.x if before else first.position.x
		b.x = second.position.x if before else second.end.x
		_wire(PackedVector2Array([a, b]), tint)
		return
	if a.y > b.y:
		_draw_link(second, first, tint, route_offset)
		return
	a.y = first.end.y
	b.y = second.position.y
	a.x += route_offset
	b.x += route_offset
	var middle := (a.y + b.y) * 0.5
	_wire(PackedVector2Array([a, Vector2(a.x, middle), Vector2(b.x, middle), b]), tint)


func _wire(points: PackedVector2Array, tint: Color) -> void:
	draw_polyline(points, Color("#1d1618"), 6.0, true)
	draw_polyline(points, tint.lerp(UI.IVORY, pulse * 0.8), 2.0 + pulse, true)
	draw_circle(points[0], 3.5, tint, true, -1, true)
	draw_circle(points[-1], 3.5, tint, true, -1, true)


func _corners(area: Rect2, tint: Color) -> void:
	for x in [area.position.x, area.end.x]:
		for y in [area.position.y, area.end.y]:
			var at := Vector2(x, y)
			draw_line(at, at + Vector2(7 if x == area.position.x else -7, 0), tint)
			draw_line(at, at + Vector2(0, 7 if y == area.position.y else -7), tint)
