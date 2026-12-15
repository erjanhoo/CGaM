extends Node2D

const RoomArt = preload("res://room/apartment_art.gd")
const ART_RESOLUTION := Vector2i(480, 320)


func _ready() -> void:
	z_index = -1
	create_collisions()
	_add_pixel_art()


func _add_pixel_art() -> void:
	var canvas := SubViewport.new()
	canvas.size = ART_RESOLUTION
	canvas.disable_3d = true
	canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(canvas)

	var artwork := RoomArt.new()
	artwork.scale = Vector2(0.5, 0.5)
	artwork.position = Vector2(ART_RESOLUTION) * 0.5
	canvas.add_child(artwork)

	var room_sprite := Sprite2D.new()
	room_sprite.texture = canvas.get_texture()
	room_sprite.scale = Vector2(2.0, 2.0)
	room_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(room_sprite)


func create_collisions() -> void:
	add_room_wall(Rect2(-480, -320, 960, 32))
	add_room_wall(Rect2(-480, 288, 960, 32))
	add_room_wall(Rect2(-480, -320, 32, 640))
	add_room_wall(Rect2(448, -320, 32, 640))

	# Furniture
	add_wall_collision(Rect2(-365, -235, 230, 105))
	add_wall_collision(Rect2(-355, -130, 65, 17))
	add_wall_collision(Rect2(-280, -95, 70, 50))
	add_wall_collision(RoomArt.BOOKSHELF)
	add_wall_collision(RoomArt.CASE_BOARD.grow_individual(0.0, 18.0, 0.0, 5.0))
	for furniture: Rect2 in [RoomArt.SOFA, RoomArt.LOW_TABLE, RoomArt.FILE_BOXES]:
		add_wall_collision(furniture)


func add_room_wall(rect: Rect2) -> void:
	add_wall_collision(rect)

	var shadow_shape := OccluderPolygon2D.new()
	shadow_shape.polygon = PackedVector2Array([
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y),
	])
	var occluder := LightOccluder2D.new()
	occluder.occluder = shadow_shape
	add_child(occluder)


func add_wall_collision(rect: Rect2) -> void:
	var body = StaticBody2D.new()
	add_child(body)

	var shape = CollisionShape2D.new()
	var rectangle = RectangleShape2D.new()

	rectangle.size = rect.size
	shape.shape = rectangle
	shape.position = rect.position + rect.size / 2.0

	body.add_child(shape)
