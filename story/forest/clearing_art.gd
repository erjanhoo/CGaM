extends Node2D

const Layout = preload("res://story/forest/clearing_layout.gd")
const INK := Color("#121b24")
const MUD := Color("#3a3a34")
const DIRT_PALETTE := [Color("#45433a"), Color("#403f37"), Color("#4b493f"), Color("#34362f")]
const WOODS_PALETTE := [Color("#253733"), Color("#2d3c35"), Color("#354239"), Color("#26322f")]
const SOFT_EARTH := [
	Vector2(-390, 54), Vector2(-96, 28), Vector2(87, 129), Vector2(260, 2), Vector2(483, 29),
]
var _clearing_polygon := PackedVector2Array([
	Vector2(-549, 277), Vector2(-551, 156), Vector2(-474, 86), Vector2(-444, -91),
	Vector2(-384, -151), Vector2(-276, -183), Vector2(-141, -133), Vector2(-32, -139),
	Vector2(37, -183), Vector2(105, -210), Vector2(240, -188), Vector2(359, -141),
	Vector2(429, -89), Vector2(523, -44), Vector2(620, 0), Vector2(624, 64),
	Vector2(564, 64), Vector2(499, 83), Vector2(422, 99), Vector2(347, 122),
	Vector2(244, 168), Vector2(55, 202), Vector2(-124, 173), Vector2(-246, 150),
	Vector2(-333, 216), Vector2(-395, 312), Vector2(-480, 320),
])

var gate_open := false:
	set(value):
		gate_open = value
		queue_redraw()
var foreground_only := false


func bake_on(parent: Node2D) -> SubViewport:
	var canvas := SubViewport.new()
	canvas.size = Layout.SIZE / 2
	canvas.disable_3d = true
	canvas.transparent_bg = foreground_only
	canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	parent.add_child(canvas)
	position = Vector2(canvas.size) * 0.5
	scale = Vector2(0.5, 0.5)
	canvas.add_child(self)
	var layer := Sprite2D.new()
	layer.texture = canvas.get_texture()
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.scale = Vector2(2, 2)
	layer.z_index = 4 if foreground_only else -3
	parent.add_child(layer)
	return canvas


func _draw() -> void:
	if foreground_only:
		_forest_edge()
		_oak_crown()
		return
	_ground()
	_forest_edge()
	_draw_puddles()
	_car(Layout.SEDAN, false)
	_car(Layout.CRUISER, true)
	_crime_scene()


func _ground() -> void:
	draw_rect(Rect2(Vector2(-624, -360), Vector2(Layout.SIZE)), Color("#22312e"))
	draw_colored_polygon(_clearing_polygon, MUD)
	for at: Vector2 in SOFT_EARTH:
		draw_colored_polygon(PackedVector2Array([
			at - Vector2(88, 11), at - Vector2(39, 29), at + Vector2(36, -26),
			at + Vector2(97, -5), at + Vector2(52, 17), at + Vector2(-8, 27),
		]), Color("#333832"))
	for index in _clearing_polygon.size():
		var a := _clearing_polygon[index]
		var b := _clearing_polygon[(index + 1) % _clearing_polygon.size()]
		draw_line(a, b, Color("#2d3831"), 4)
		var count := floori(a.distance_to(b) / 12.0)
		for mark in count:
			var at := a.lerp(b, float(mark) / count).snapped(Vector2(2, 2))
			_grass(at, Color("#46503c") if mark % 3 == 0 else Color("#303d31"))

	var rng := RandomNumberGenerator.new()
	rng.seed = 1913
	for i in 3500:
		var at := Vector2(rng.randi_range(-310, 310), rng.randi_range(-179, 179)) * 2.0
		var inside := Geometry2D.is_point_in_polygon(at, _clearing_polygon)
		var palette: Array = DIRT_PALETTE if inside else WOODS_PALETTE
		var tint: Color = palette[rng.randi_range(0, palette.size() - 1)]
		var width := rng.randi_range(1, 8) * 2.0
		draw_rect(Rect2(at, Vector2(width, 2 + 2 * (i % 2))), tint)
		if not inside and i % 13 == 0:
			_grass(at, Color("#4a5745"))


func _grass(at: Vector2, tint: Color) -> void:
	draw_rect(Rect2(at + Vector2(-5, 0), Vector2(14, 3)), Color("#22312e"))
	draw_polyline(PackedVector2Array([at + Vector2(-5, -2), at, at + Vector2(0, -7)]), tint, 2)
	draw_line(at + Vector2(4, 0), at + Vector2(9, -5), tint, 2)


func _draw_puddles() -> void:
	_puddle(Vector2(-427, 46), 87, -0.21)
	_puddle(Vector2(-284, 108), 70, -0.07)
	_puddle(Vector2(-144, -39), 97, 0.19)
	_puddle(Vector2(-23, 94), 70, 0.09)
	_puddle(Vector2(112, 71), 91, -0.16)
	_puddle(Vector2(291, 47), 64, 0.15)
	_puddle(Vector2(398, -37), 76, 0.26)
	_puddle(Vector2(466, 57), 42, -0.06)
	_puddle(Vector2(-481, 238), 63, -0.11)
	for at: Vector2 in [Layout.SEDAN, Layout.CRUISER]:
		for offset: float in [-20.0, 22.0]:
			var from := at + Vector2(-60, offset)
			draw_polyline(PackedVector2Array([
				from, from + Vector2(-25, 9), from + Vector2(-53, 32), from + Vector2(-86, 57),
			]), Color("#252d2e"), 4)


func _puddle(at: Vector2, width: float, slant: float) -> void:
	draw_set_transform(at, slant)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 12), Vector2(width * 0.12, 5), Vector2(width * 0.31, 3), Vector2(width * 0.58, -2),
		Vector2(width * 0.77, 4), Vector2(width * 0.94, 11), Vector2(width, 22),
		Vector2(width * 0.84, 27), Vector2(width * 0.58, 28), Vector2(width * 0.24, 22), Vector2(width * 0.08, 23),
	]), Color("#263237"))
	draw_line(Vector2(13, 8), Vector2(width - 20, 7), Color("#465458"), 2)
	draw_line(Vector2(7, 15), Vector2(width * 0.56, 13), Color("#4c5d64"), 2)
	draw_line(Vector2(width * 0.42, 24), Vector2(width - 15, 22), Color("#3c5054"), 2)
	for i in 3:
		var x := 13.0 + width * (0.17 + i * 0.18)
		draw_line(Vector2(x, 18 - i * 3), Vector2(x + 12, 18 - i * 3), Color("#617078"), 2)
	draw_set_transform(Vector2.ZERO)


func _forest_edge() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1949
	for i in 20:
		var x := -607.0 + i * 64.0
		_tree(Vector2(x, -303 + rng.randi_range(-20, 19)), rng.randf_range(0.67, 1.37))
	for i in 15:
		var x := -602.0 + i * 86.0
		_tree(Vector2(x, 359 + rng.randi_range(-24, 25)), rng.randf_range(0.86, 1.43), true)
	for at: Vector2 in [Vector2(-581, -231), Vector2(-574, -123), Vector2(-605, -28),
		Vector2(-577, 65), Vector2(-596, 181), Vector2(-570, 312), Vector2(565, -210),
		Vector2(591, -105), Vector2(570, 199), Vector2(591, 259)]:
		_tree(at, rng.randf_range(0.76, 1.35))
	if foreground_only:
		return
	for at: Vector2 in [Vector2(-504, -111), Vector2(-324, -202), Vector2(-89, -193),
		Vector2(213, -215), Vector2(345, -162), Vector2(-336, 250), Vector2(-176, 226),
		Vector2(29, 259), Vector2(214, 249), Vector2(402, 157), Vector2(471, -96)]:
		_ferns(at, rng.randf_range(0.75, 1.1))
	for at: Vector2 in [Vector2(-519, -25), Vector2(-308, 129), Vector2(-112, 211),
		Vector2(144, 174), Vector2(331, -106), Vector2(439, 95), Vector2(549, 101)]:
		_stone(at, rng.randf_range(0.55, 0.91))


func _tree(at: Vector2, scale: float, canopy_in_front := false) -> void:
	if foreground_only:
		if canopy_in_front:
			draw_set_transform(at, 0.0, Vector2.ONE * scale)
			_tree_crown()
			draw_set_transform(Vector2.ZERO)
		return
	draw_set_transform(at, 0.0, Vector2.ONE * scale)
	draw_colored_polygon(PackedVector2Array([Vector2(-38, 14), Vector2(-19, -3), Vector2(-11, -95),
		Vector2(16, -102), Vector2(19, -1), Vector2(44, 10), Vector2(5, 22)]), Color("#222729"))
	draw_polyline(PackedVector2Array([Vector2(-28, 9), Vector2(-13, -5), Vector2(-7, -47),
		Vector2(-1, -91)]), Color("#42433a"), 5)
	draw_polyline(PackedVector2Array([Vector2(4, 13), Vector2(8, -17), Vector2(9, -51),
		Vector2(5, -94)]), Color("#323633"), 5)
	draw_line(Vector2(-6, -68), Vector2(-35, -88), Color("#313732"), 8)
	draw_line(Vector2(10, -82), Vector2(37, -100), Color("#313732"), 9)
	if not canopy_in_front:
		_tree_crown()
	draw_set_transform(Vector2.ZERO)


func _tree_crown() -> void:
	_foliage(Vector2(-23, -105), 0.87)
	_foliage(Vector2(20, -116), 1.13)
	_foliage(Vector2(-8, -126), 0.84)


func _foliage(at: Vector2, multiplier: float) -> void:
	var offsets := [Vector2(-24, 0), Vector2(-14, -10), Vector2(1, -13), Vector2(19, -7), Vector2(27, 2),
		Vector2(8, 9), Vector2(-16, 11)]
	for i in offsets.size():
		var p: Vector2 = at + offsets[i] * multiplier
		var tile := Vector2(23 + i % 3 * 6, 13 + i % 3 * 4) * multiplier
		draw_rect(Rect2(p, tile), Color("#172422"))
		draw_rect(Rect2(p + Vector2(3, 2), tile - Vector2(6, 5)), Color("#293932"))
		draw_rect(Rect2(p + Vector2(7, 4), tile * Vector2(0.49, 0.22)), Color("#33443a"))


func _ferns(at: Vector2, scale: float) -> void:
	draw_set_transform(at, 0.0, Vector2.ONE * scale)
	draw_rect(Rect2(-22, 3, 44, 7), Color("#20302c"))
	for i in range(-2, 3):
		var end := Vector2(i * 14, -18 + absf(i) * 4)
		draw_line(Vector2.ZERO, end, Color("#43523f"), 3)
		for fraction in [0.46, 0.64, 0.83]:
			var p := end * float(fraction)
			draw_rect(Rect2(p - Vector2(4, 0), Vector2(8, 2)), Color("#536149"))
	draw_set_transform(Vector2.ZERO)


func _stone(at: Vector2, scale: float) -> void:
	draw_set_transform(at, 0.0, Vector2.ONE * scale)
	draw_colored_polygon(PackedVector2Array([Vector2(-18, 4), Vector2(-13, -3), Vector2(6, -7),
		Vector2(16, -2), Vector2(24, 7), Vector2(12, 14), Vector2(-14, 12)]), Color("#273135"))
	draw_colored_polygon(PackedVector2Array([Vector2(-15, 4), Vector2(-11, 0), Vector2(4, -5),
		Vector2(12, -1), Vector2(7, 7), Vector2(-10, 9)]), Color("#495654"))
	draw_line(Vector2(-6, 1), Vector2(8, -2), Color("#66716a"), 2)
	draw_set_transform(Vector2.ZERO)


func _crime_scene() -> void:
	_tarp(Vector2(12, -14), 77, Color("#7a7770"))
	_tarp(Vector2(207, -59), 72, Color("#65716a"))
	_oak(Layout.OAK)
	_pack(Vector2(254, 100))
	_tracks()
	_gate(Layout.GATE)
	_tape(Vector2(-75, -93), Vector2(-44, -186))
	_marker(Vector2(2, 25), 1)
	_marker(Vector2(202, -21), 2)
	_marker(Vector2(160, -129), 3)
	_marker(Vector2(287, 118), 4)
	_marker(Vector2(300, 31), 5)


func _marker(at: Vector2, number: int) -> void:
	draw_rect(Rect2(at + Vector2(-2, 10), Vector2(17, 3)), Color("#303533"))
	draw_colored_polygon(PackedVector2Array([
		at, at + Vector2(11, 0), at + Vector2(15, 12), at + Vector2(-3, 12),
	]), Color("#c7ad6f"))
	draw_line(at + Vector2(-2, 11), at + Vector2(14, 11), Color("#7e6d49"), 2)
	var numbers := [[2, 2, 2], [6, 3, 6], [6, 2, 6], [5, 7, 1], [6, 6, 3]]
	for y in 3:
		for x in 3:
			if numbers[number - 1][y] & (1 << (2 - x)):
				draw_rect(Rect2(at + Vector2(2 + x * 2, 3 + y * 2), Vector2(2, 2)), Color("#282d2e"))


func _oak(at: Vector2) -> void:
	draw_set_transform(at)
	var silhouette := PackedVector2Array([
		Vector2(-88, 10), Vector2(-53, 0), Vector2(-36, -17), Vector2(-28, -54),
		Vector2(-41, -80), Vector2(-73, -103), Vector2(-61, -109), Vector2(-39, -97),
		Vector2(-48, -123), Vector2(-36, -128), Vector2(-19, -95), Vector2(-6, -154),
		Vector2(39, -159), Vector2(26, -113), Vector2(34, -96), Vector2(65, -124),
		Vector2(78, -121), Vector2(77, -108), Vector2(48, -82), Vector2(36, -55),
		Vector2(37, -1), Vector2(75, 15), Vector2(59, 20), Vector2(31, 15),
		Vector2(27, 24), Vector2(5, 28), Vector2(-10, 16), Vector2(-34, 20), Vector2(-49, 17),
	])
	draw_colored_polygon(silhouette, Color("#35362f"))
	draw_polyline(PackedVector2Array([Vector2(-64, 9), Vector2(-22, -19), Vector2(-15, -60),
		Vector2(-18, -72), Vector2(9, -128), Vector2(17, -153)]), Color("#675744"), 9)
	draw_polyline(PackedVector2Array([Vector2(-38, 13), Vector2(-7, -13), Vector2(-1, -61),
		Vector2(10, -86), Vector2(17, -120)]), Color("#45433a"), 4)
	draw_polyline(PackedVector2Array([Vector2(52, 12), Vector2(19, -8), Vector2(26, -64),
		Vector2(19, -106), Vector2(42, -140)]), Color("#24282b"), 9)
	draw_polyline(PackedVector2Array([Vector2(30, -58), Vector2(40, -82),
		Vector2(63, -98), Vector2(73, -118)]), Color("#555143"), 5)
	for i in 16:
		var y := -106 + i * 7
		var x := -14 + i % 5 * 6
		draw_line(Vector2(x, y), Vector2(x - 2, y + 7), Color("#584c3d"), 2)
	for i in 12:
		var x := -60 + i * 9
		var y := 16 - posmod(i * 11, 8)
		draw_rect(Rect2(x, y, 8, 3), Color("#46513a"))
	var sigil := PackedVector2Array([
		Vector2(0, -20), Vector2(1, -24), Vector2(7, -25), Vector2(10, -20), Vector2(8, -14),
		Vector2(2, -11), Vector2(-7, -15), Vector2(-9, -23), Vector2(-1, -29), Vector2(8, -30),
		Vector2(14, -17), Vector2(-13, -21), Vector2(9, -9), Vector2(3, -32), Vector2(-9, -11),
	])
	draw_polyline(sigil, Color("#242126"), 5)
	draw_polyline(sigil, Color("#b95a4c"), 2)
	draw_set_transform(Vector2.ZERO)


func _oak_crown() -> void:
	draw_set_transform(Layout.OAK)
	_foliage(Vector2(-76, -121), 1.25)
	_foliage(Vector2(-26, -146), 1.55)
	_foliage(Vector2(38, -147), 1.45)
	_foliage(Vector2(73, -122), 1.24)
	draw_set_transform(Vector2.ZERO)

func _car(at: Vector2, police: bool) -> void:
	draw_set_transform(at)
	var coat := Color("#8b9291") if police else Color("#58636b")
	draw_rect(Rect2(-72, -27, 149, 59), INK)
	for x in [-46, 33]:
		draw_rect(Rect2(x, -35, 15, 69), INK)
	draw_rect(Rect2(-70, -23, 140, 47), coat)
	draw_rect(Rect2(-59, -28, 120, 57), coat)
	draw_rect(Rect2(-60, -26, 111, 4), coat.lightened(0.22))
	draw_rect(Rect2(-58, 20, 117, 6), coat.darkened(0.27))
	draw_rect(Rect2(-39, -19, 77, 37), Color("#24323e"))
	draw_line(Vector2(-70, -20), Vector2(-54, -20), coat.lightened(0.17), 2)
	draw_line(Vector2(47, 18), Vector2(62, 18), coat.darkened(0.19), 2)
	draw_rect(Rect2(41, -17, 2, 36), coat.darkened(0.1))
	draw_line(Vector2(-45, 23), Vector2(-12, 24), coat.darkened(0.42), 2)
	draw_line(Vector2(8, 24), Vector2(47, 23), coat.darkened(0.42), 2)
	draw_rect(Rect2(-25, -21, 44, 42), coat.darkened(0.05))
	draw_rect(Rect2(-36, -16, 9, 31), Color("#4b5d66"))
	draw_rect(Rect2(22, -15, 13, 30), Color("#536872"))
	draw_line(Vector2(24, -12), Vector2(29, 12), Color("#667783"), 2)
	draw_line(Vector2(-35, -10), Vector2(-31, 10), Color("#62747b"), 2)
	draw_rect(Rect2(-21, -17, 35, 3), coat.lightened(0.22))
	draw_rect(Rect2(64, -20, 7, 11), Color("#faf0bd"))
	draw_rect(Rect2(64, 10, 7, 10), Color("#faf0bd"))
	draw_rect(Rect2(-71, -15, 6, 8), Color("#80434c"))
	draw_rect(Rect2(-71, 7, 6, 8), Color("#80434c"))
	if police:
		draw_rect(Rect2(-59, 19, 110, 5), Color("#3e5376"))
		draw_rect(Rect2(-11, -16, 15, 34), INK)
		draw_rect(Rect2(-8, -13, 9, 12), Color("#b55663"))
		draw_rect(Rect2(-8, 4, 9, 11), Color("#546eb1"))
	draw_set_transform(Vector2.ZERO)


func _tarp(at: Vector2, width: float, cloth: Color) -> void:
	draw_set_transform(at)
	draw_colored_polygon(PackedVector2Array([Vector2(-5, 24), Vector2(2, 6), Vector2(20, 1),
		Vector2(width - 10, 6), Vector2(width + 8, 19), Vector2(width + 2, 34),
		Vector2(width * 0.47, 36), Vector2(3, 33)]), Color("#2c3233"))
	var outline := PackedVector2Array([Vector2(1, 9), Vector2(12, 4), Vector2(25, 1),
		Vector2(40, 4), Vector2(width - 8, 5), Vector2(width, 9),
		Vector2(width - 4, 29), Vector2(width - 9, 32), Vector2(16, 28), Vector2(0, 24)])
	draw_colored_polygon(outline, cloth.darkened(0.32))
	draw_colored_polygon(PackedVector2Array([Vector2(4, 10), Vector2(12, 6), Vector2(25, 4),
		Vector2(37, 7), Vector2(width - 6, 8), Vector2(width - 8, 24),
		Vector2(width * 0.52, 23), Vector2(21, 19), Vector2(2, 23)]), cloth)
	draw_polyline(PackedVector2Array([Vector2(2, 13), Vector2(16, 8), Vector2(27, 8), Vector2(41, 13),
		Vector2(width - 8, 11)]), cloth.lightened(0.16), 3)
	draw_line(Vector2(20, 21), Vector2(26, 12), cloth.darkened(0.14), 3)
	draw_line(Vector2(45, 24), Vector2(51, 15), cloth.darkened(0.18), 3)
	draw_polyline(PackedVector2Array([Vector2(2, 24), Vector2(18, 26),
		Vector2(width - 9, 30)]), cloth.lightened(0.05), 2)
	for offset: float in [4.0, width - 11.0]:
		draw_rect(Rect2(offset, 24, 4, 3), Color("#aaa28b"))
	draw_set_transform(Vector2.ZERO)


func _pack(at: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-4, 8), at + Vector2(0, -1), at + Vector2(22, -3),
		at + Vector2(30, 2), at + Vector2(33, 18), at + Vector2(27, 26),
		at + Vector2(2, 25),
	]), INK)
	draw_rect(Rect2(at + Vector2(3, 0), Vector2(22, 20)), Color("#5d6757"))
	draw_rect(Rect2(at + Vector2(4, 3), Vector2(18, 3)), Color("#878e6c"))
	draw_rect(Rect2(at + Vector2(7, 18), Vector2(13, 4)), Color("#38483e"))
	draw_polyline(PackedVector2Array([at + Vector2(-2, 5), at + Vector2(2, 1),
		at + Vector2(5, 5), at + Vector2(2, 17)]), Color("#766a50"), 2)
	draw_rect(Rect2(at + Vector2(13, 9), Vector2(15, 11)), Color("#b7aa83"))
	draw_line(at + Vector2(15, 17), at + Vector2(25, 12), Color("#824742"), 2)
	draw_line(at + Vector2(15, 11), at + Vector2(25, 11), Color("#ccc098"), 1)

func _tracks() -> void:
	for i in 15:
		var at := Vector2(294 + i * 15, 1 + int(sin(i * 0.53) * 10))
		draw_rect(Rect2(at, Vector2(13, 5)), Color("#1f2325"))
		draw_rect(Rect2(at + Vector2(3, 21), Vector2(13, 5)), Color("#232729"))
		draw_rect(Rect2(at + Vector2(6, 26), Vector2(9, 2)), Color("#545047"))


func _gate(at: Vector2) -> void:
	draw_set_transform(at)
	# Posts frame the opening. The loose branch remains visible along the bank once moved.
	for offset: float in [-150.0, 51.0]:
		draw_rect(Rect2(-10, offset, 9, 92), Color("#32342c"))
		draw_rect(Rect2(-8, offset, 4, 89), Color("#4c4b3b"))
	for y: int in [-46, 39]:
		draw_rect(Rect2(-17, y, 15, 25), Color("#55503e"))
		draw_rect(Rect2(-15, y + 1, 11, 4), Color("#77705b"))
		draw_rect(Rect2(-14, y + 9, 3, 14), Color("#625b43"))
	if gate_open:
		draw_polyline(PackedVector2Array([Vector2(-57, 68), Vector2(-39, 66), Vector2(-24, 70),
			Vector2(4, 62), Vector2(14, 63)]), Color("#34372d"), 10)
		_tape(Vector2(-18, -33), Vector2(-49, -59))
		_tape(Vector2(-9, 41), Vector2(-41, 64))
	else:
		draw_polyline(PackedVector2Array([Vector2(-12, -34), Vector2(-2, -18), Vector2(-5, 10),
			Vector2(9, 39)]), Color("#35372e"), 13)
		draw_line(Vector2(-8, -31), Vector2(5, 36), Color("#575449"), 2)
		_tape(Vector2(-15, -31), Vector2(7, 42))
	draw_set_transform(Vector2.ZERO)

func _tape(a: Vector2, b: Vector2) -> void:
	draw_line(a, b, Color("#bd9f60"), 4)
	for i in 8:
		draw_line(a.lerp(b, i / 8.0), a.lerp(b, (i + 0.3) / 8.0), Color("#524739"), 4)
