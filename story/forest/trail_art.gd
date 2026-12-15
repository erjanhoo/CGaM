extends Node2D

const Layout := preload("res://story/forest/trail_layout.gd")
const FLOOR := preload("res://story/forest/trail_floor.png")
const Ground := preload("res://story/forest/forest_floor.gd")
const WRECK := preload("res://story/forest/trail_tail.png")
const REGISTRATION := preload("res://assets/replacements/wreck/wreck_registration.png")
const FONT := preload("res://assets/fonts/LanaPixel.ttf")
const SHADOW := Color("#080d19a1")
const INK := Color("#13141f")


func _ready() -> void:
	preload("res://story/forest/woodland_motion.gd").apply_wind(self, Ground.TREES[0], true)
	for actor_name in ["Joshua", "Patrol"]:
		var actor := get_parent().get_node(actor_name)
		var shadow := Polygon2D.new()
		shadow.polygon = PackedVector2Array([Vector2(-26, 0), Vector2(-16, -6),
			Vector2(16, -6), Vector2(26, 0), Vector2(16, 6), Vector2(-16, 6)])
		shadow.position.y = 47 if actor_name == "Joshua" else 30
		shadow.color = SHADOW
		shadow.show_behind_parent = true
		actor.add_child(shadow)


func _draw() -> void:
	draw_texture_rect(FLOOR, Rect2(Vector2.ZERO, Vector2(Layout.SIZE)), false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17291
	Ground.scatter(self, rng, Rect2(38, 186, 1882, 384))
	_tracks(rng)
	_thickets(rng)
	_ravine()
	for index in Layout.TREE_BLOCKS.size():
		var block: Rect2 = Layout.TREE_BLOCKS[index]
		var base := Vector2(block.get_center().x, block.end.y)
		var kind: int = [0, 2, 1, 4, 3, 1, 0, 3][index]
		_tree(base, 70.0 + block.size.x * 1.23, index % 3 == 0, kind)
		Ground.tuft(self, base + Vector2(-block.size.x*.54, 1), 2 if index%3==1 else 1, 1.3, true)
		Ground.tuft(self, base + Vector2(block.size.x*.51, -6), 4, 1.2, false)
	_draw_sign()
	_shadow(Layout.LOG.get_center() + Vector2(0, 11), 115, 19)
	_shadow(Layout.STUMP.get_center() + Vector2(0, 12), 66, 14)
	_shadow(Vector2(2090, 582), 304, 31)
	draw_texture_rect(WRECK, Layout.WRECK, false)
	draw_texture_rect(REGISTRATION, Rect2(2107, 519, 71, 19), false)
	# The shells mentioned in Joshua's recognition of N417AR.
	for shell in [Vector2(1959, 565), Vector2(1967, 572), Vector2(2028, 580),
			Vector2(2036, 576), Vector2(2045, 580), Vector2(2124, 579), Vector2(2132, 574)]:
		draw_rect(Rect2(shell, Vector2(8, 6)), Color("#9e8e80"))
		draw_rect(Rect2(shell + Vector2(1, -2), Vector2(5, 4)), Color("#e5d8bc"))


func _shadow(at: Vector2, width: float, depth: float) -> void:
	for row in range(-3, 4):
		var span := roundf(width * (1.0 - 0.06 * row * row) / 4.0) * 4.0
		var step_h := ceilf(depth / 6.0)
		draw_rect(Rect2(at.x - span / 2, at.y + row * step_h, span, step_h), SHADOW)


func _tracks(rng: RandomNumberGenerator) -> void:
	# Intermittent drag lines follow the bends in the earth, even through the wet patches.
	for index in range(Layout.PATH.size() - 1):
		var start: Vector2 = Layout.PATH[index]
		var end: Vector2 = Layout.PATH[index + 1]
		var side := start.direction_to(end).orthogonal()
		var tangent := start.direction_to(end)
		for distance in range(0, int(start.distance_to(end)), 5):
			var point := start.move_toward(end, distance)
			for side_sign: int in [-1, 1]:
				if rng.randf() < .12:
					continue
				var groove := side_sign * (8 + sin(point.x * .048) * 3) + rng.randf_range(-2, 2)
				var pos := (point + side * groove).snapped(Vector2(2, 2))
				draw_rect(Rect2(pos, Vector2(rng.randi_range(5,10), 4)), Color("#201929ab"))
				if rng.randf() < .47:
					draw_rect(Rect2(pos + Vector2(1, 4), Vector2(6, 2)), Color("#a1836c90"))
			if distance % 35 == 10:
				var heel := point + side * rng.randf_range(16, 22) * (-1 if distance % 70 == 10 else 1)
				draw_set_transform(heel.round(), tangent.angle())
				draw_rect(Rect2(0, 0, 6, 7), Color("#211928b2"))
				draw_rect(Rect2(9, -1, 7, 9), Color("#211928b2"))
				draw_rect(Rect2(16, 1, 3, 5), Color("#211928b2"))
				draw_set_transform(Vector2.ZERO)


func _thickets(rng: RandomNumberGenerator) -> void:
	for region: Rect2 in Layout.BOUNDARIES.slice(4):
		var north := region.position.y == 0
		var x := region.position.x + 24.0
		while x < region.end.x:
			var width := float(rng.randi_range(114, 190))
			var y := region.end.y - rng.randi_range(0, 24) if north else region.position.y + width * 0.88 + rng.randi_range(-13, 18)
			var tint := Color("#839191") if north else Color("#687580")
			tint = tint.lerp(Color("#455566"), rng.randf_range(0.0, 0.46))
			_tree(Vector2(x, y), width, rng.randf() > 0.5, rng.randi_range(0, 2), tint)
			if rng.randf() < 0.7:
				var size := rng.randf_range(64, 120)
				var base_y := y + 4.0 if north else region.position.y + size
				_tree(Vector2(x + size * .6, base_y), size, rng.randf() > .5, rng.randi_range(0, 3), tint.darkened(.13))
			x += width * rng.randf_range(0.40, 0.68)
		if not north:
			continue # Foreground canopies hide the plants at their roots.
		x = region.position.x
		while x < region.end.x:
			var foot := Vector2(x, region.end.y + rng.randi_range(-15, 19))
			var variety := rng.randf()
			var kind := 2 if variety < .085 else (1 if variety < .43 else 0)
			Ground.tuft(self, foot, kind, rng.randf_range(1.1,1.78), rng.randf() < .5)
			x += rng.randf_range(24, 92)


func _tree(foot: Vector2, width: float, flip: bool, kind: int, tint := Color.WHITE) -> void:
	_shadow(foot - Vector2(0, width * .06), width * .68, width * .15)
	Ground.tree(self, foot, width, kind, flip, tint)


func _draw_sign() -> void:
	var p := Layout.SIGN.position
	_shadow(p + Vector2(34, 44), 54, 8)
	draw_set_transform(p)
	draw_rect(Rect2(28, 11, 13, 34), INK)
	draw_rect(Rect2(31, 17, 7, 25), Color("#856451"))
	draw_rect(Rect2(-3, -3, 74, 30), INK)
	draw_rect(Rect2(0, 0, 68, 23), Color("#795444"))
	draw_rect(Rect2(0, 0, 68, 4), Color("#b99068"))
	draw_string(FONT, Vector2(1, 18), "ЗАКРЫТО", HORIZONTAL_ALIGNMENT_CENTER, 66, 15, Color("#ffecbc"))
	draw_rect(Rect2(46, 12, 18, 3), Color("#916e59"))
	draw_set_transform(Vector2.ZERO)


func _ravine() -> void:
	# Broken edges of slate frame the descent. Keep the middle free for movement.
	for lip in [
		[Vector2(1666, 516), Vector2(1710, 523), Vector2(1752, 564), Vector2(1786, 568),
			Vector2(1806, 598), Vector2(1853, 617), Vector2(1883, 617), Vector2(1910, 654)],
		[Vector2(1834, 320), Vector2(1886, 335), Vector2(1908, 354),
			Vector2(1960, 356), Vector2(1981, 382), Vector2(2011, 384)],
	]:
		for i in range(lip.size() - 1):
			var a: Vector2 = lip[i]
			var b: Vector2 = lip[i + 1]
			for x in range(int(a.x), int(b.x), 6):
				var t := (x - a.x) / (b.x - a.x)
				var y := snappedf(lerpf(a.y, b.y, t), 4.0)
				var depth := 24 + 4 * (i % 3)
				draw_rect(Rect2(x, y, 7, depth + 4), Color("#141826a1"))
				draw_rect(Rect2(x, y, 7, depth), Color("#2b3040") if x % 29 > 7 else Color("#212432"))
				draw_rect(Rect2(x, y - 8, 7, 14), Color("#45475a") if i % 2 else Color("#3e4556"))
				if t < 0.6:
					draw_rect(Rect2(x, y + 3, 7, 3), Color("#687184"))
