extends Node2D

# BEFORE THE END - Joshua's Room
# Code-generated pixel-style room prototype

const ROOM_W = 960
const ROOM_H = 640

const WOOD = Color("#513d32")
const WOOD_LIGHT = Color("#62493a")
const WOOD_DARK = Color("#392b27")
const WALL = Color("#252833")
const GOLD = Color("#c39a5c")

func _ready() -> void:
	z_index = -1
	create_collisions()
	queue_redraw()


func _draw() -> void:
	draw_wood_floor()
	draw_carpet()
	draw_walls()
	draw_desk()
	draw_documents()
	draw_telephone()
	draw_bookshelf()
	draw_family_picture()
	draw_lamp()
	draw_chair()


# WOODEN FLOOR
func draw_wood_floor() -> void:
	for y in range(-320, 320, 24):
		for x in range(-480, 480, 96):
			var offset = 48 if (y / 24) % 2 == 0 else 0
			var rect = Rect2(x + offset, y, 96, 24)

			var variant = abs((x * 7 + y * 13) / 24) % 4
			var color = WOOD if variant < 2 else WOOD_LIGHT

			draw_rect(rect, color)
			draw_rect(rect, WOOD_DARK, false, 1.0)

			# Wood grain
			draw_line(
				Vector2(rect.position.x + 10, y + 9),
				Vector2(rect.position.x + 75, y + 9),
				Color("#49352c"),
				1.0
			)


# OLD RED CARPET
func draw_carpet() -> void:
	var rug = Rect2(-185, -90, 370, 245)

	draw_rect(rug, Color("#542f35"))
	draw_rect(rug.grow(-10), Color("#733e44"), false, 4.0)
	draw_rect(rug.grow(-22), Color("#a07854"), false, 2.0)

	# Decorative pattern
	for x in range(-150, 160, 40):
		for y in range(-50, 125, 40):
			draw_circle(
				Vector2(x, y),
				3,
				Color("#a07854")
			)


# ROOM WALLS
func draw_walls() -> void:
	draw_rect(Rect2(-480, -320, 960, 32), WALL)
	draw_rect(Rect2(-480, 288, 960, 32), WALL)
	draw_rect(Rect2(-480, -320, 32, 640), WALL)
	draw_rect(Rect2(448, -320, 32, 640), WALL)

	# Wooden wall trim
	draw_rect(
		Rect2(-448, -288, 896, 7),
		Color("#80614a")
	)


# DETECTIVE'S DESK
func draw_desk() -> void:
	var desk = Rect2(-365, -235, 230, 105)

	draw_rect(desk, Color("#38271f"))
	draw_rect(desk.grow(-6), Color("#77533b"))
	draw_rect(desk.grow(-12), Color("#62432f"))

	# Desk drawers
	draw_rect(
		Rect2(-355, -128, 65, 15),
		Color("#493023")
	)
	draw_circle(Vector2(-323, -120), 3, GOLD)


# SCATTERED DOCUMENTS
func draw_documents() -> void:
	for i in range(7):
		var x = -343 + (i % 4) * 48
		var y = -220 + (i / 4) * 38

		draw_rect(
			Rect2(x, y, 32, 26),
			Color("#c2ae8e")
		)

		for line in range(3):
			draw_line(
				Vector2(x + 5, y + 7 + line * 5),
				Vector2(x + 25, y + 7 + line * 5),
				Color("#665a50"),
				1.0
			)


# OLD TELEPHONE
func draw_telephone() -> void:
	var p = Vector2(-165, -185)

	draw_rect(
		Rect2(p.x - 24, p.y - 12, 48, 30),
		Color("#1e2025")
	)

	draw_rect(
		Rect2(p.x - 30, p.y - 20, 60, 12),
		Color("#313339")
	)

	draw_circle(p + Vector2(0, 3), 9, GOLD)


# BOOKSHELF
func draw_bookshelf() -> void:
	var shelf = Rect2(280, -270, 120, 205)

	draw_rect(shelf, Color("#2a1b18"))
	draw_rect(shelf.grow(-7), Color("#68432e"))

	for row in range(3):
		var yy = -249 + row * 60

		draw_rect(
			Rect2(290, yy + 43, 100, 7),
			Color("#251916")
		)

		for book in range(7):
			var colors = [
				Color("#813e39"),
				Color("#354459"),
				Color("#5e6043"),
				Color("#a07b53")
			]

			draw_rect(
				Rect2(294 + book * 13, yy, 10, 39),
				colors[(book + row) % 4]
			)


# FAMILY PICTURE
func draw_family_picture() -> void:
	var frame = Rect2(40, -282, 120, 85)

	draw_rect(frame, Color("#9d7548"))
	draw_rect(frame.grow(-7), Color("#34343f"))

	# Three family silhouettes
	for i in range(3):
		var px = 73 + i * 25

		draw_circle(
			Vector2(px, -249),
			9,
			Color("#b29a8e")
		)

		draw_rect(
			Rect2(px - 10, -237, 20, 27),
			Color("#27252b")
		)


# WARM DESK LAMP
func draw_lamp() -> void:
	var p = Vector2(-340, -190)

	# Light glow
	for i in range(5, 0, -1):
		draw_circle(
			p,
			i * 21,
			Color(1.0, 0.65, 0.29, 0.018)
		)

	draw_circle(p, 12, GOLD)
	draw_circle(p, 5, Color("#ffe1a3"))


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


# PHYSICAL COLLISIONS
func create_collisions() -> void:
	add_wall_collision(Rect2(-480, -320, 960, 32))
	add_wall_collision(Rect2(-480, 288, 960, 32))
	add_wall_collision(Rect2(-480, -320, 32, 640))
	add_wall_collision(Rect2(448, -320, 32, 640))

	# Furniture
	add_wall_collision(Rect2(-365, -235, 230, 105))
	add_wall_collision(Rect2(280, -270, 120, 205))


func add_wall_collision(rect: Rect2) -> void:
	var body = StaticBody2D.new()
	add_child(body)

	var shape = CollisionShape2D.new()
	var rectangle = RectangleShape2D.new()

	rectangle.size = rect.size
	shape.shape = rectangle
	shape.position = rect.position + rect.size / 2.0

	body.add_child(shape)
