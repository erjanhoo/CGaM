extends AnimatedSprite2D

const Layout = preload("res://story/forest/clearing_layout.gd")
const PATROL := [
	Vector2(-248, -114), Vector2(-250, -49), Vector2(-152, -79), Vector2(-159, -142),
]
const WAIT_AT_STOP := [1.05, 1.4, 1.9, 1.2]
const STOP_FACING := ["down", "down", "right", "up"]
const PACE := 41.0
const EMBER_POSITIONS := {"down": Vector2(7, -12), "left": Vector2(-20, -15), "right": Vector2(20, -15)}

@onready var ember: PointLight2D = $Ember

var _body := AnimatableBody2D.new()
var _waypoint := 1
var _wait := 1.5
var _paused := true
var _facing := "down"


func _ready() -> void:
	_body.sync_to_physics = false
	_body.position = Vector2(0, 42)
	var footprint := RectangleShape2D.new()
	footprint.size = Vector2(35, 18)
	var hitbox := CollisionShape2D.new()
	hitbox.shape = footprint
	_body.add_child(hitbox)
	add_child(_body)
	_set_animation(false)


func set_patrol_paused(paused: bool) -> void:
	_paused = paused
	if paused:
		_set_animation(false)


func face_toward(world_point: Vector2) -> void:
	var toward := world_point - global_position
	if toward.length_squared() > 1.0:
		_facing = _direction_for(toward)
	_set_animation(false)


func get_interaction_rect() -> Rect2:
	var at_spawn: Rect2 = Layout.TARGETS[&"ernie"]
	return Rect2(at_spawn.position - Layout.ERNIE + global_position, at_spawn.size)


func _physics_process(delta: float) -> void:
	if _paused:
		return
	if _wait > 0.0:
		_wait -= delta
		return

	var step: Vector2 = PATROL[_waypoint] - position
	if step.length_squared() <= 4.0:
		_facing = STOP_FACING[_waypoint]
		_wait = WAIT_AT_STOP[_waypoint]
		_waypoint = (_waypoint + 1) % PATROL.size()
		_set_animation(false)
		return
	_facing = _direction_for(step)
	var motion := step.limit_length(PACE * delta)
	# Stop politely at the player instead of pushing through them when they step into the route.
	if _body.test_move(_body.global_transform, motion):
		_set_animation(false)
		return
	position += motion
	_set_animation(true)


func _direction_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "left" if direction.x < 0.0 else "right"
	return "up" if direction.y < 0.0 else "down"


func _set_animation(moving: bool) -> void:
	var clip := StringName(("walk_" if moving else "idle_") + _facing)
	if animation != clip or not is_playing():
		play(clip)
	ember.visible = EMBER_POSITIONS.has(_facing)
	if ember.visible:
		ember.position = EMBER_POSITIONS[_facing]
