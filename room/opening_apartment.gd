extends "res://joshua_room.gd"

# The opening has its own furniture layout. Later visits use the original room.
const PLATE = preload("res://room/apartment_compact.png")
const RAIN = preload("res://room/apartment_night.gdshader")
const FLOOR := Rect2(-448, -130, 916, 420)
const OBSTACLES: Array[Rect2] = [
	Rect2(-292, -142, 94, 34), # writing desk
	Rect2(-267, -108, 40, 28), # chair
	Rect2(-227, -108, 29, 46), # keep Joshua's head below the phone
	Rect2(342, -143, 82, 39), # bookcase
	Rect2(266, 39, 122, 66), # sofa
	Rect2(291, 119, 74, 40), # coffee table
	Rect2(-438, 171, 48, 55), # boxes
	Rect2(-390, 199, 32, 29), # newspapers
]
@onready var player: CharacterBody2D = $"../joshua2D"
@onready var camera: Camera2D = $"../joshua2D/Camera2D"
var shader := ShaderMaterial.new()
var elapsed := 0.0
var half_view := Vector2.ZERO

func create_collisions() -> void:
	add_room_wall(Rect2(-500, FLOOR.position.y - 32, 1000, 32))
	add_room_wall(Rect2(-500, FLOOR.end.y, 1000, 32))
	add_room_wall(Rect2(FLOOR.position.x - 32, -160, 32, 480))
	add_room_wall(Rect2(FLOOR.end.x, -160, 32, 480))
	for bounds in OBSTACLES:
		add_wall_collision(bounds)


func _add_pixel_art() -> void:
	var room := Sprite2D.new()
	room.texture = PLATE
	room.scale = Vector2(960, 640) / PLATE.get_size()
	room.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shader.shader = RAIN
	room.material = shader
	add_child(room)
	var shadow := Polygon2D.new()
	shadow.color = Color("09081489")
	shadow.polygon = PackedVector2Array([Vector2(-26, 45), Vector2(-14, 40),
		Vector2(15, 40), Vector2(27, 45), Vector2(20, 53), Vector2(-18, 53)])
	shadow.show_behind_parent = true
	player.add_child(shadow)
	camera.top_level = true
	camera.position_smoothing_enabled = false
	get_viewport().size_changed.connect(_resize)
	_resize()


func _resize() -> void:
	var size := get_viewport_rect().size
	if size.x <= 0 or size.y <= 0:
		return
	var zoom := maxf(size.y / 640.0, minf(size.x / 960.0, size.y / 480.0))
	camera.zoom = Vector2.ONE * zoom
	half_view = size / (2.0 * zoom)
	camera.position = _framing()


func _framing() -> Vector2:
	var reach := (Vector2(480, 320) - half_view).max(Vector2.ZERO)
	var y := lerpf(-reach.y, reach.y, smoothstep(-40.0, 200.0, player.position.y))
	return Vector2(clampf(player.position.x, -reach.x, reach.x), y).round()


func _process(delta: float) -> void:
	elapsed += delta
	shader.set_shader_parameter("seconds", elapsed)
	camera.position = camera.position.lerp(_framing(), 1.0 - exp(-10.0 * delta))


# Manual saves made with the old floor plan can land inside the desk or sofa.
func restore_walkable_position() -> void:
	var feet: CollisionShape2D = player.get_node("CollisionShape2D")
	var extents := (feet.shape as RectangleShape2D).size * 0.5 + Vector2.ONE
	var safe := FLOOR.grow_individual(-extents.x, -extents.y, -extents.x, -extents.y)
	var point := feet.global_position.clamp(safe.position, safe.end)
	for bounds in OBSTACLES:
		if bounds.grow_individual(extents.x, extents.y, extents.x, extents.y).has_point(point):
			point = Vector2(0, 47)
			break
	player.position += point - feet.global_position
	camera.position = _framing()
