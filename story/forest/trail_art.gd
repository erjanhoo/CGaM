extends Node2D

const Layout := preload("res://story/forest/trail_layout.gd")
const FONT := preload("res://assets/fonts/LanaPixel.ttf")
const FOREST_PALETTE := [
	Color("#19262c"), Color("#213039"), Color("#26353a"), Color("#223330"), Color("#2b393a"),
]
const EARTH_PALETTE := [
	Color("#303836"), Color("#3e413a"), Color("#333d3d"), Color("#49504a"), Color("#282f33"),
]


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17291
	draw_rect(Rect2(Vector2.ZERO, Vector2(Layout.SIZE)), Color("#1b282e"))
	var trail := PackedVector2Array(Layout.PATH)
	draw_polyline(trail, Color("#263436"), 180.0)
	draw_polyline(trail, Color("#2c3737"), 143.0)
	draw_polyline(trail, Color("#323c39"), 98.0)

	for index in range(5300):
		var p := Vector2(rng.randi_range(4, 2296), rng.randi_range(16, 741)).snapped(Vector2(2, 2))
		var palette := EARTH_PALETTE if _distance_to_path(p) < 76.0 else FOREST_PALETTE
		var width := float(rng.randi_range(2, 12) * 2)
		var height := float(rng.randi_range(1, 4) * 2)
		draw_rect(Rect2(p, Vector2(width, height)), palette[index % palette.size()])

	for index in range(Layout.PATH.size() - 1):
		var start: Vector2 = Layout.PATH[index]
		var end: Vector2 = Layout.PATH[index + 1]
		var angle := start.angle_to_point(end)
		for distance in range(5, int(start.distance_to(end)), 21):
			var p := start.move_toward(end, distance)
			_draw_drag_marks(p, angle, rng)
		_puddle(start.lerp(end, 0.4) + Vector2(-8, 43.0 - (index % 4) * 23), 18 + index % 5 * 6)

	_draw_slope()
	_draw_boundary_trees(rng)
	for index in range(Layout.TREE_BLOCKS.size()):
		var block: Rect2 = Layout.TREE_BLOCKS[index]
		var position_at := Vector2(block.get_center().x, block.end.y)
		_tree(position_at, block.size.x * 0.86, 123 + index % 4 * 18, rng)
		if index == 4:
			_sigil(position_at + Vector2(0, -59))
	_draw_sign()
	_draw_log()
	_draw_stump()
	_draw_wreck()


func _distance_to_path(point: Vector2) -> float:
	var closest := INF
	for index in range(Layout.PATH.size() - 1):
		var foot := Geometry2D.get_closest_point_to_segment(point, Layout.PATH[index], Layout.PATH[index + 1])
		closest = minf(closest, point.distance_squared_to(foot))
	return sqrt(closest)


func _draw_drag_marks(at: Vector2, angle: float, rng: RandomNumberGenerator) -> void:
	draw_set_transform(at, angle)
	var offset := float(rng.randi_range(-3, 3) * 2)
	draw_line(Vector2(-8, -9 + offset), Vector2(12, -9 + offset), Color("#202a2b"), 4)
	draw_line(Vector2(-10, 13 + offset), Vector2(11, 13 + offset), Color("#232c2c"), 4)
	draw_line(Vector2(-2, 15 + offset), Vector2(7, 15 + offset), Color("#4c5349"), 2)
	draw_set_transform(Vector2.ZERO)


func _puddle(at: Vector2, width: float) -> void:
	draw_rect(Rect2(at - Vector2(width, 5), Vector2(width * 2.0, 10)), Color("#18262b"))
	draw_rect(Rect2(at - Vector2(width - 8, 8), Vector2(width * 2.0 - 16, 16)), Color("#223038"))
	draw_line(at + Vector2(-width + 5, -3), at + Vector2(width * 0.72, -3), Color("#566763"), 2)
	draw_line(at + Vector2(-width * 0.5, 3), at + Vector2(width * 0.4, 3), Color("#354752"), 2)


func _draw_boundary_trees(rng: RandomNumberGenerator) -> void:
	for region: Rect2 in Layout.BOUNDARIES.slice(4):
		for x in range(int(region.position.x + 18), int(region.end.x), 49):
			var depth := float(rng.randi_range(5, 32))
			var y := region.end.y - depth if region.position.y < 300.0 else region.position.y + depth + 80.0
			_tree(Vector2(x + rng.randi_range(-12, 12), y), rng.randf_range(28.0, 54.0), rng.randf_range(91.0, 185.0), rng)
			for branch in range(4):
				var point := Vector2(x + rng.randi_range(-21, 21), y + rng.randi_range(16, 42))
				draw_line(point, point + Vector2(branch - 8, -14 - branch * 2), Color("#294039"), 2)


func _tree(at: Vector2, width: float, height: float, rng: RandomNumberGenerator) -> void:
	draw_set_transform(at, rng.randf_range(-0.08, 0.08))
	var half_width := width * 0.5
	var top := -height
	draw_polygon(PackedVector2Array([
		Vector2(-width * 0.8, 8), Vector2(-half_width, -6), Vector2(-width * 0.26, -32),
		Vector2(-width * 0.19, top * 0.63), Vector2(-width * 0.45, top * 0.81),
		Vector2(-width * 0.52, top), Vector2(-width * 0.35, top),
		Vector2(-width * 0.08, top * 0.76), Vector2(width * 0.16, top * 0.91),
		Vector2(width * 0.48, top), Vector2(width * 0.60, top * 0.95),
		Vector2(width * 0.25, top * 0.69), Vector2(width * 0.21, -38),
		Vector2(half_width, -18), Vector2(width * 0.8, -7), Vector2(width * 0.43, 6),
		Vector2(width * 0.11, -1), Vector2(-width * 0.14, 8),
	]), PackedColorArray([Color("#20272d")]))
	draw_polyline(PackedVector2Array([Vector2(-half_width, 2), Vector2(-width * 0.18, -20),
		Vector2(-width * 0.12, -68), Vector2(-width * 0.05, top * 0.66),
		Vector2(-width * 0.37, top * 0.93)]), Color("#3b4140"), 4.0)
	draw_polyline(PackedVector2Array([Vector2(width * 0.45, -2), Vector2(width * 0.13, -25),
		Vector2(width * 0.01, -44), Vector2(width * 0.11, top * 0.66)]), Color("#151e27"), 4.0)
	for row in range(27, int(height * 0.72), 9):
		var x := float(rng.randi_range(-8, 7))
		draw_line(Vector2(x, -row), Vector2(x - 2, -row - 8), Color("#464b45"), 2)
	for leaf in range(8):
		var p := Vector2(rng.randf_range(-width * 1.1, width * 0.7), top + rng.randf_range(-14.0, 14.0))
		draw_rect(Rect2(p, Vector2(width * rng.randf_range(0.4, 0.77), 15 + leaf % 5 * 2)), FOREST_PALETTE[leaf % 3])
	draw_set_transform(Vector2.ZERO)


func _draw_sign() -> void:
	var p := Layout.SIGN.position
	draw_rect(Rect2(p + Vector2(29, 10), Vector2(8, 52)), Color("#342c28"))
	draw_rect(Rect2(p - Vector2(3, 2), Vector2(74, 26)), Color("#24282a"))
	draw_rect(Rect2(p, Vector2(67, 18)), Color("#6b624d"))
	draw_line(p + Vector2(1, 1), p + Vector2(64, 1), Color("#99917b"), 2)
	draw_string(FONT, p + Vector2(6, 13), "ЗАКРЫТО", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, Color("#ddd6ab"))
	draw_line(p + Vector2(32, 8), p + Vector2(58, 13), Color("#776d57"), 4)


func _draw_log() -> void:
	var p := Layout.LOG.position + Vector2(7, 11)
	draw_set_transform(p, -0.14)
	draw_rect(Rect2(-3, -2, 105, 27), Color("#20262b"))
	draw_rect(Rect2(1, 1, 92, 18), Color("#4a423b"))
	draw_rect(Rect2(94, 0, 10, 22), Color("#846f55"))
	draw_rect(Rect2(96, 5, 7, 10), Color("#57493b"))
	for x in range(4, 88, 14):
		draw_line(Vector2(x, x % 5 + 3), Vector2(x + 13, x % 5 + 5), Color("#65594b"), 2)
		draw_rect(Rect2(x + 3, 14, 4, 5), Color("#9a9c7e"))
		draw_rect(Rect2(x + 6, 17, 5, 5), Color("#747a71"))
	draw_set_transform(Vector2.ZERO)


func _draw_stump() -> void:
	var p := Layout.STUMP.position
	draw_rect(Rect2(p, Vector2(30, 30)), Color("#2a2b28"))
	draw_rect(Rect2(p + Vector2(2, 4), Vector2(26, 21)), Color("#575141"))
	draw_rect(Rect2(p + Vector2(6, 6), Vector2(18, 14)), Color("#27272c"))
	for offset in [Vector2(6, 11), Vector2(16, 17), Vector2(23, 10)]:
		draw_rect(Rect2(p + offset - Vector2(0, 8), Vector2(4, 10)), Color("#ac9f80"))
		draw_line(p + offset + Vector2(2, -7), p + offset + Vector2(2, -9), Color("#c07c51"), 2)
	draw_polyline(PackedVector2Array([p + Vector2(8, 14), p + Vector2(22, 14), p + Vector2(27, 17)]),
		Color("#9ea48f"), 2)


func _sigil(at: Vector2) -> void:
	var spiral := PackedVector2Array()
	for step in range(25):
		var fraction := step / 24.0
		spiral.append(at + Vector2.from_angle(fraction * TAU * 2.2) * fraction * Vector2(12, 18))
	draw_polyline(spiral, Color("#786353"), 2.0)


func _draw_slope() -> void:
	var y := 460.0
	for index in range(8):
		var x := 1706.0 + index * 24.0
		y += 15.0
		var edge := PackedVector2Array([Vector2(x - 9, y - 26), Vector2(x + 12, y - 8),
			Vector2(x + 9, y + 7), Vector2(x + 37, y + 25)])
		draw_polyline(edge, Color("#222c30"), 8.0)
		draw_polyline(edge, Color("#494c45"), 3.0)


func _draw_wreck() -> void:
	var p := Layout.WRECK_BODY.position
	draw_set_transform(p)
	draw_colored_polygon(PackedVector2Array([Vector2(-16, 8), Vector2(18, -7),
		Vector2(161, 2), Vector2(225, 37), Vector2(271, 57), Vector2(260, 104),
		Vector2(204, 124), Vector2(20, 122), Vector2(-11, 102)]), Color("#172127"))
	draw_colored_polygon(PackedVector2Array([Vector2(-4, 18), Vector2(21, 0), Vector2(156, 9),
		Vector2(247, 44), Vector2(255, 70), Vector2(231, 91), Vector2(179, 100), Vector2(18, 96)]),
		Color("#697679"))
	draw_colored_polygon(PackedVector2Array([Vector2(91, 12), Vector2(106, 7), Vector2(121, -51),
		Vector2(149, -85), Vector2(164, -87), Vector2(187, 9), Vector2(207, 31), Vector2(155, 42)]),
		Color("#536469"))
	draw_colored_polygon(PackedVector2Array([Vector2(103, 10), Vector2(125, -53), Vector2(150, -82),
		Vector2(159, -82), Vector2(148, -46), Vector2(151, 22)]), Color("#8d958e"))
	draw_polyline(PackedVector2Array([Vector2(7, 26), Vector2(39, 16), Vector2(104, 25),
		Vector2(160, 27), Vector2(231, 50)]), Color("#b5b8ab"), 4.0)
	draw_polyline(PackedVector2Array([Vector2(12, 73), Vector2(130, 76),
		Vector2(198, 74), Vector2(241, 65)]), Color("#354749"), 10.0)
	draw_string(FONT, Vector2(107, 56), "N417AR", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 22, Color("#222e35"))
	for x in range(26, 253, 11):
		var y := float((x * 13) % 23) + 51.0
		draw_rect(Rect2(x, y, 4, 5), Color("#a5aa91"))
		draw_rect(Rect2(x + 2, y + 3, 5, 4), Color("#626b5f"))
	var door := Rect2(Layout.DOOR_RECT.position - p, Layout.DOOR_RECT.size)
	draw_rect(door, Color("#333d42"))
	draw_rect(door.grow(-4), Color("#0e181e"))
	draw_rect(Rect2(door.position + Vector2(5, 4), Vector2(5, door.size.y - 8)), Color("#a5aca0"))
	draw_rect(Rect2(door.position + Vector2(12, door.size.y - 7), Vector2(35, 3)), Color("#87978a"))
	draw_set_transform(Vector2.ZERO)
