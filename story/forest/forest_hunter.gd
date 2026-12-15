extends "res://story/forest/shrouded_patrol.gd"

# Chapter I only. The ship patrol keeps its original behaviour.
enum State { PATROL, SUSPICIOUS, SEARCH, CHASE, RETURN }

const Paths = preload("res://story/forest/patrol_paths.gd")
const CHASE_SPEED := 186.0
const LISTEN_RANGE := 198.0
const IMPACT_RANGE := 335.0
const GRAB_RANGE := 32.0
const CONFIRM_TIME := 0.58
const LOST_TIME := 0.78
const SEARCH_TIME := 2.6

var state := State.PATROL
var paths := Paths.new()
var memory := Vector2.ZERO
var timer := 0.0
var contact := 0.0
var listen_delay := 0.0
var distraction := 0.0
var waypoints := PackedVector2Array()
var goal := Vector2.INF
var stride := false
var pause_length := LOOK_SECONDS


func configure(blocks: Array) -> void:
	paths.build(blocks)


func ground() -> Vector2:
	return global_position + Vector2(0, 30 * scale.y)


func _place(at: Vector2) -> void:
	global_position = at - Vector2(0, 30 * scale.y)


func begin_patrol(points: PackedVector2Array, start_index := 0, initial_direction := Vector2.RIGHT,
		loop_route := true) -> void:
	super.begin_patrol(points, start_index, initial_direction, loop_route)
	_place(paths.nearest_free(ground()))
	contact = 0
	listen_delay = 0
	distraction = 0
	_change(State.PATROL)


func _change(next: State) -> void:
	state = next
	look_time = 0
	timer = 0
	goal = Vector2.INF
	waypoints.clear()
	match state:
		State.SUSPICIOUS:
			timer = 0.52
		State.CHASE:
			distraction = 0
			timer = LOST_TIME
			alert.play()
		State.SEARCH:
			timer = SEARCH_TIME
		State.RETURN, State.PATROL:
			exposure = 0
	_update_signal()


func _turn(direction: Vector2) -> void:
	if not direction.is_zero_approx():
		facing = direction.normalized()
		look_direction = facing


func _walk_to(at: Vector2, speed: float, delta: float) -> bool:
	# Reuse the chosen detour until the destination has actually moved.
	if not goal.is_finite() or goal.distance_squared_to(at) > 36.0:
		goal = at
		waypoints = paths.path_to(ground(), goal)
	if waypoints.is_empty():
		return true
	var point := waypoints[0]
	_turn(point - ground())
	_place(ground().move_toward(point, speed * delta))
	stride = true
	if ground().distance_squared_to(point) < 0.01:
		waypoints.remove_at(0)
	return waypoints.is_empty()


func _follow_route(delta: float) -> void:
	if look_time > 0:
		look_time = maxf(0, look_time - delta)
		look_direction = facing.rotated(sin(TAU * look_time / pause_length) * 0.84)
		return
	var at := route[next_waypoint] + Vector2(0, 30 * scale.y)
	if not _walk_to(at, patrol_speed, delta):
		return
	if not looping and next_waypoint == route.size() - 1:
		stop_patrol()
		return
	next_waypoint = (next_waypoint + 1) % route.size()
	if state == State.RETURN:
		_change(State.PATROL)
	pause_length = randf_range(1.05, 2.35)
	look_time = pause_length


func _notice(at: Vector2) -> void:
	memory = at
	if state in [State.PATROL, State.RETURN]:
		_change(State.SUSPICIOUS)
	elif state == State.SEARCH:
		timer = SEARCH_TIME


func hear_impact(at: Vector2) -> void:
	if not active or state == State.CHASE or ground().distance_to(at) > IMPACT_RANGE:
		return
	distraction = 1.7
	_notice(at)
	_turn(at - ground())


func _sees(offset: Vector2, lit: bool, speed: float) -> bool:
	var reach := 240.0 if lit else (146.0 if speed > 160 else (107.0 if speed > 25 else 77.0))
	if state == State.CHASE:
		reach += 66.0
	if offset.length_squared() > reach * reach:
		return false
	var cone := HALF_CONE_DOT if state == State.PATROL else 0.61
	return offset.normalized().dot(look_direction) >= cone and _has_clear_path(ground(), ground() + offset)


# Only direct sight refreshes the chase. Behind cover the target is the last
# confirmed position, or a discrete sound, never the player's hidden location.
func tick(target: Vector2, lit: bool, velocity: Vector2, delta: float, near_water := false) -> bool:
	if not active or not is_visible_in_tree():
		return false
	var offset := target - ground()
	var speed := velocity.length()
	var close := offset.length() < GRAB_RANGE and _has_clear_path(ground(), target)
	var seen := close or _sees(offset, lit, speed)
	contact = contact + delta if close else 0.0
	if contact >= CONTACT_SECONDS:
		return true
	stride = false
	listen_delay = maxf(0.0, listen_delay - delta)
	distraction = maxf(0.0, distraction - delta)
	if seen:
		memory = target
		distraction = 0
		if state != State.CHASE:
			_notice(target)
			exposure += delta * (1.45 if lit else 1.0)
			if exposure >= CONFIRM_TIME or close:
				_change(State.CHASE)
		if state == State.CHASE:
			timer = LOST_TIME
	else:
		exposure = maxf(0, exposure - delta * 1.5)
		if state == State.CHASE:
			timer -= delta
			if timer <= 0:
				_change(State.SEARCH)
		var hearing := LISTEN_RANGE * (0.5 if near_water else 1.0)
		if state != State.CHASE and speed > 165 and offset.length() < hearing and listen_delay <= 0 and distraction <= 0:
			listen_delay = 0.72
			_notice(target)

	match state:
		State.PATROL, State.RETURN:
			_follow_route(delta)
		State.SUSPICIOUS:
			_turn(memory - ground())
			timer -= delta
			if timer <= 0:
				_change(State.SEARCH)
		State.CHASE:
			_walk_to(memory, CHASE_SPEED, delta)
		State.SEARCH:
			if _walk_to(memory, 112.0, delta):
				timer -= delta
				look_direction = facing.rotated(sin(TAU * timer / SEARCH_TIME) * 1.55)
				if timer <= 0:
					_change(State.RETURN)
	speed_scale = 1.62 if state == State.CHASE and stride else 1.0
	_play_pose(stride)
	_update_signal()
	return false


func _update_signal() -> void:
	lantern.energy = BASE_ENERGY
	if state == State.CHASE:
		lantern.energy = 2.15
	elif state in [State.SUSPICIOUS, State.SEARCH]:
		lantern.energy += .32 + .65 * clampf(exposure / CONFIRM_TIME, 0, 1)
	queue_redraw()


func _draw() -> void:
	if state in [State.PATROL, State.RETURN]:
		return
	var at := Vector2(0, -61)
	var danger := state == State.CHASE
	var tint := Color("#ff6952") if danger else Color("#ffcc74")
	draw_circle(at, 13, Color("#13101cef"))
	var fraction := 1.0 if danger else clampf(exposure / CONFIRM_TIME, .07, 1.0)
	draw_arc(at, 12, -PI/2, TAU - PI/2, 24, Color("#6a5142"), 1.5)
	draw_arc(at, 12, -PI/2, -PI/2 + TAU * fraction, 24, tint, 2.0)
	draw_rect(Rect2(at + Vector2(-1.5, 4), Vector2(3, 3)), tint)
	if danger:
		draw_rect(Rect2(at + Vector2(-1.5, -7), Vector2(3, 9)), tint)
	else:
		draw_polyline(PackedVector2Array([at + Vector2(-4,-3), at + Vector2(-4,-6),
			at + Vector2(4,-6), at + Vector2(4,-1), at, at + Vector2(0,2)]), tint, 2.6)


func capture_patrol() -> Dictionary:
	var data := super.capture_patrol()
	data.merge({"state": state, "memory": memory, "timer": timer, "look": look_direction,
		"listen": listen_delay, "distraction": distraction, "exposure": exposure, "pause": pause_length})
	return data


func restore_patrol(data: Dictionary) -> void:
	super.restore_patrol(data)
	if not active or not data.get("active", false):
		return
	_place(paths.nearest_free(ground()))
	state = clampi(data.get("state", State.PATROL), State.PATROL, State.RETURN) as State
	memory = data.get("memory", ground())
	timer = data.get("timer", 0.0)
	look_direction = data.get("look", facing)
	distraction = data.get("distraction", 0.0)
	listen_delay = data.get("listen", 0.0)
	exposure = data.get("exposure", 0.0)
	pause_length = maxf(0.1, data.get("pause", LOOK_SECONDS))
	_update_signal()
