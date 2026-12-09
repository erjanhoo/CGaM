extends CharacterBody2D

signal route_finished
signal conversation_requested(npc: CharacterBody2D)

enum Facing { DOWN, LEFT, RIGHT, UP }

const DIRECTIONS := ["down", "left", "right", "up"]
const WAYPOINT_EPSILON := 2.0

@export var starting_facing := Facing.DOWN
@export var initial_pose: StringName
@export_range(1.0, 160.0, 1.0) var move_speed := 45.0
@export_enum("walk", "float") var movement_animation := "walk"
@export var hide_at_route_end := false
@export var can_talk := false
@export var speaker_name := ""
@export var portrait: Texture2D
@export_range(1.0, 128.0, 1.0) var talk_distance := 70.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var footprint: CollisionShape2D = $CollisionShape2D

var route := PackedVector2Array()
var waypoint := 0
var repeat_route := false
var in_conversation := false
var facing := Facing.DOWN
var solid := true
var story_pose: StringName


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	facing = starting_facing
	solid = not footprint.disabled
	visibility_changed.connect(_sync_visibility)
	_sync_visibility()
	_animate(false)
	if initial_pose != &"":
		play_story_pose(initial_pose)


func follow_route(world_points: PackedVector2Array, loop := false) -> void:
	if world_points.is_empty():
		stop_route()
		return
	route = world_points.duplicate()
	waypoint = 0
	repeat_route = loop and route.size() > 1
	show()
	_refresh_movement()


func stop_route() -> void:
	route.clear()
	velocity = Vector2.ZERO
	set_physics_process(false)
	_animate(false)


func face_toward(world_point: Vector2) -> void:
	var direction := world_point - global_position
	if direction.length_squared() >= 1.0:
		facing = _direction_for(direction)
		_animate(false)


func set_conversation_active(active: bool) -> void:
	in_conversation = active
	velocity = Vector2.ZERO
	_refresh_movement()
	if active:
		_animate(false)


func play_story_pose(clip: StringName) -> bool:
	if not sprite.sprite_frames.has_animation(clip):
		return false
	story_pose = clip
	velocity = Vector2.ZERO
	_refresh_movement()
	_animate(false)
	return true


func clear_story_pose() -> void:
	story_pose = &""
	_refresh_movement()
	_animate(false)


func can_interact_at(listener: Vector2) -> bool:
	return can_talk and is_visible_in_tree() and not in_conversation \
		and global_position.distance_squared_to(listener) <= talk_distance * talk_distance


func try_talk(listener: Vector2) -> bool:
	if not can_interact_at(listener) or not conversation_requested.has_connections():
		return false
	face_toward(listener)
	conversation_requested.emit(self)
	return true


func _physics_process(delta: float) -> void:
	if global_position.distance_squared_to(route[waypoint]) <= WAYPOINT_EPSILON * WAYPOINT_EPSILON:
		waypoint += 1
		if waypoint == route.size():
			if not repeat_route:
				stop_route()
				if hide_at_route_end:
					hide()
				route_finished.emit()
				return
			waypoint = 0

	var direction := route[waypoint] - global_position
	if direction.length_squared() <= WAYPOINT_EPSILON * WAYPOINT_EPSILON:
		_animate(false)
		return
	facing = _direction_for(direction)
	velocity = direction.limit_length(move_speed * delta) / delta
	move_and_slide()
	_animate(get_real_velocity().length_squared() > 1.0)


func _sync_visibility() -> void:
	var active := is_visible_in_tree()
	footprint.set_deferred("disabled", not active or not solid)
	_refresh_movement()


func _refresh_movement() -> void:
	set_physics_process(is_visible_in_tree() and not in_conversation
		and story_pose == &"" and not route.is_empty())


func _direction_for(direction: Vector2) -> Facing:
	if absf(direction.x) > absf(direction.y):
		return Facing.LEFT if direction.x < 0.0 else Facing.RIGHT
	return Facing.UP if direction.y < 0.0 else Facing.DOWN


func _animate(moving: bool) -> void:
	var prefix := movement_animation if moving else "idle"
	var clip := story_pose if story_pose != &"" else StringName("%s_%s" % [prefix, DIRECTIONS[facing]])
	if sprite.animation != clip or not sprite.is_playing():
		sprite.play(clip)
