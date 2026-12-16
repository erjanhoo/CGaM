extends AnimatedSprite2D

const GLOW := preload("res://assets/lighting/lantern_light.png")
const Steps = preload("res://story/step_sounds.gd")
const DETECTION := preload("res://assets/audio/gully_detection.wav")
const HALF_CONE_DOT := 0.819152
const SIGHT_DISTANCE := 216.0
const DARK_SIGHT_DISTANCE := 72.0
const EXPOSURE_SECONDS := 0.5
const CONTACT_DISTANCE := 44.0
const CONTACT_SECONDS := 0.24
const LOOK_SECONDS := 2.0
const BASE_ENERGY := 1.02

@export_flags_2d_physics var obstacle_mask := 2
@export var patrol_speed := 87.0

var facing := Vector2.RIGHT
var look_direction := Vector2.RIGHT
var exposure := 0.0
var lantern: PointLight2D
var route := PackedVector2Array()
var next_waypoint := 0
var looping := true
var active := false
var look_time := 0.0
var footsteps := AudioStreamPlayer2D.new()
var gait := Steps.new()
var alert := AudioStreamPlayer.new()


func _ready() -> void:
	lantern = PointLight2D.new()
	lantern.texture = GLOW
	lantern.color = Color("#f24845")
	lantern.texture_scale = 1.88
	lantern.energy = BASE_ENERGY
	add_child(lantern)
	footsteps.bus = &"World"
	footsteps.max_distance = 380.0
	footsteps.attenuation = 1.35
	footsteps.volume_db = -26.0
	add_child(footsteps)
	alert.stream = DETECTION
	alert.bus = &"SFX"
	alert.volume_db = -18.0
	add_child(alert)
	frame_changed.connect(_step_on_frame)
	_play_pose(false)


func begin_patrol(points: PackedVector2Array, start_index := 0, initial_direction := Vector2.RIGHT,
		loop_route := true) -> void:
	if points.size() < 2:
		stop_patrol()
		return

	route = points
	looping = loop_route
	var index := clampi(start_index, 0, route.size() - 1)
	global_position = route[index]
	next_waypoint = (index + 1) % route.size()
	facing = initial_direction.normalized()
	look_direction = facing
	look_time = 0.0
	active = true
	reset_detection()
	show()
	_play_pose(false)


func stop_patrol() -> void:
	active = false
	reset_detection()
	_play_pose(false)


func capture_patrol() -> Dictionary:
	return {"active": active, "route": route, "next": next_waypoint, "position": position,
		"facing": facing, "looping": looping, "look_time": look_time}


func restore_patrol(data: Dictionary) -> void:
	if data.is_empty() or data.get("active") != true:
		return
	if not data.get("route") is PackedVector2Array or data.route.size() < 2:
		return
	var direction: Vector2 = data.get("facing", Vector2.RIGHT)
	begin_patrol(data.route, 0, direction, data.get("looping") == true)
	position = data.get("position", position)
	next_waypoint = clampi(int(data.get("next", 0)), 0, route.size() - 1)
	look_time = float(data.get("look_time", 0.0))


func advance(delta: float) -> void:
	if not active:
		return

	if look_time > 0.0:
		look_time = maxf(0.0, look_time - delta)
		var arc := sin((LOOK_SECONDS - look_time) / LOOK_SECONDS * TAU)
		look_direction = facing.rotated(arc * PI * 0.25)
		_play_pose(false)
		return

	var destination := route[next_waypoint]
	var offset := destination - global_position
	if not offset.is_zero_approx():
		facing = offset.normalized()
		look_direction = facing
	global_position = global_position.move_toward(destination, patrol_speed * delta)
	if global_position.distance_squared_to(destination) < 1.0:
		if not looping and next_waypoint == route.size() - 1:
			stop_patrol()
			return
		next_waypoint = (next_waypoint + 1) % route.size()
		look_time = LOOK_SECONDS
	_play_pose(look_time == 0.0)


func observe(target_position: Vector2, flashlight_on: bool, delta: float, close_only := false) -> bool:
	if not is_visible_in_tree() or not active:
		reset_detection()
		return false

	# The sprite is centered on its torso. Check range and cover from its feet.
	var from := global_position + Vector2(0, 30.0 * global_transform.get_scale().y)
	var difference := target_position - from
	var contact := difference.length_squared() <= CONTACT_DISTANCE * CONTACT_DISTANCE
	var reach := SIGHT_DISTANCE if flashlight_on else DARK_SIGHT_DISTANCE
	var visible_at_range := (not close_only and difference.length_squared() <= reach * reach
		and difference.normalized().dot(look_direction) >= HALF_CONE_DOT)
	if not (contact or visible_at_range) or not _has_clear_path(from, target_position):
		reset_detection()
		return false
	if exposure == 0.0:
		alert.play()
	var speed := EXPOSURE_SECONDS / CONTACT_SECONDS if contact else 1.0
	exposure = minf(EXPOSURE_SECONDS, exposure + delta * speed)
	lantern.energy = BASE_ENERGY + 1.65 * (exposure / EXPOSURE_SECONDS)
	queue_redraw()
	return exposure >= EXPOSURE_SECONDS


func reset_detection() -> void:
	if exposure > 0.0:
		queue_redraw()
	exposure = 0.0
	if alert.playing:
		alert.stop()
	if is_instance_valid(lantern):
		lantern.energy = BASE_ENERGY


func _has_clear_path(from: Vector2, target_position: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters2D.create(from, target_position, obstacle_mask)
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _draw() -> void:
	if exposure <= 0.0:
		return
	var center := Vector2(0, -48)
	var tint := Color("#d4775c")
	draw_circle(center, 10.0, Color("#191018"))
	draw_arc(center, 8.0, -PI / 2.0, -PI / 2.0 + TAU * exposure / EXPOSURE_SECONDS, 20, tint, 2.0, true)
	draw_line(center - Vector2(0, 4), center + Vector2(0, 1), tint, 2.0)
	draw_circle(center + Vector2(0, 4), 1.0, tint)


func _play_pose(moving: bool) -> void:
	var direction := facing if moving else look_direction
	var side: String
	if absf(direction.x) > absf(direction.y):
		side = "right" if direction.x > 0.0 else "left"
	else:
		side = "down" if direction.y > 0.0 else "up"
	var clip := StringName(("walk_" if moving else "idle_") + side)
	if animation != clip or not is_playing():
		play(clip)
	if is_instance_valid(lantern):
		lantern.position = Vector2(-22.0 if side == "left" else 22.0, 17.0)


func _step_on_frame() -> void:
	if is_visible_in_tree() and String(animation).begins_with("walk_") and frame in [1, 3]:
		var surface := Steps.surface(get_parent(), global_position + Vector2(0, 30 * scale.y))
		if surface == &"":
			return
		footsteps.stream = gait.next_clip(surface)
		footsteps.pitch_scale = gait.rng.randf_range(.86, .93)
		footsteps.play()
