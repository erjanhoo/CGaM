extends Node2D

var points := PackedVector2Array()
var waypoint := 0
var wait_seconds := 0.0
var speed := 33.0
var moving := false
var facing := Vector2.DOWN
var stride := 0.0
var coat := Color("#304052")
var skin := Color("#ab7f65")


func _ready() -> void:
	var body := AnimatableBody2D.new()
	body.sync_to_physics = false
	var hitbox := CollisionShape2D.new()
	var footprint := RectangleShape2D.new()
	footprint.size = Vector2(24, 12)
	hitbox.shape = footprint
	hitbox.position.y = 23.0
	body.add_child(hitbox)
	add_child(body)


func _physics_process(delta: float) -> void:
	if points.size() < 2:
		return
	if wait_seconds > 0.0:
		wait_seconds -= delta
		return
	var step := points[waypoint] - position
	if step.length() < 1.0:
		waypoint = (waypoint + 1) % points.size()
		wait_seconds = 0.75
		moving = false
	else:
		position = position.move_toward(points[waypoint], speed * delta)
		if absf(step.x) > absf(step.y):
			facing = Vector2(signf(step.x), 0)
		else:
			facing = Vector2(0, signf(step.y))
		moving = true
		stride += 8.8 * delta
	queue_redraw()


func _draw() -> void:
	var p := position.round() - position
	var step := roundf(sin(stride) * 5.0) if moving else 0.0
	var profile := facing.x != 0.0
	var width := 24.0 if profile else 32.0
	_box(p + Vector2(-16, 23), Vector2(32, 6), Color("#161722"))
	for leg in [-1, 1]:
		var x: float = leg * 7.0 + facing.x * leg * step
		var y: float = leg * step * (0.38 if profile else 0.8)
		_box(p + Vector2(x - 4, 6), Vector2(8, 17 + y), coat.darkened(0.30))
		_box(p + Vector2(x - 4 + facing.x * 2, 19 + y), Vector2(10, 6), Color("#191a24"))
	_box(p + Vector2(-width * 0.5 - 3, -22), Vector2(width + 6, 35), Color("#171c28"))
	_box(p + Vector2(-width * 0.5, -20), Vector2(width, 30), coat)
	_box(p + Vector2(-width * 0.5, -19), Vector2(width, 5), coat.lightened(0.14))
	_box(p + Vector2(-width * 0.5, 4), Vector2(width, 5), Color("#21212a"))
	_box(p + Vector2(-4, 5), Vector2(7, 3), Color("#79664b"))
	_box(p + Vector2(-width * 0.5 - 3, -11 + step * 0.36), Vector2(6, 21), coat.darkened(0.13))
	_box(p + Vector2(width * 0.5 - 3, -11 - step * 0.36), Vector2(6, 21), coat.darkened(0.2))
	_box(p + Vector2(-width * 0.5 - 2, 7 + step * 0.36), Vector2(5, 6), skin.darkened(0.2))
	_box(p + Vector2(width * 0.5 - 2, 7 - step * 0.36), Vector2(5, 6), skin.darkened(0.2))
	if facing != Vector2.UP:
		_box(p + Vector2(5 + facing.x * 4, -14), Vector2(5, 5), Color("#a88c56"))
		_box(p + Vector2(-8 + facing.x * 6, -31), Vector2(17, 13), skin)
		_box(p + Vector2(2 + facing.x * 7, -28), Vector2(4, 3), Color("#37303a"))
	else:
		_box(p + Vector2(-7, -26), Vector2(14, 6), Color("#675048"))
	_box(p + Vector2(-12 + facing.x * 4, -40), Vector2(24, 12), coat.lightened(0.11))
	_box(p + Vector2(-12 + facing.x * 6, -30), Vector2(25, 4), Color("#1e273a"))


func _box(origin: Vector2, size: Vector2, color: Color) -> void:
	draw_rect(Rect2(origin.snapped(Vector2.ONE), size.snapped(Vector2.ONE)), color)
