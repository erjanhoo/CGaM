extends CharacterBody2D

const IDLE := preload("res://assets/cast_c/tainted/idle.png")
const WALK := preload("res://assets/cast_c/tainted/walk.png")
const WINDUP := preload("res://assets/cast_c/tainted/windup.png")
const STRIKE := preload("res://assets/cast_c/tainted/strike.png")
const STRIKE_FRAME := 1.0 / 12.0
const STAGGER := preload("res://assets/cast_c/tainted/stagger.png")
const PLEA := preload("res://assets/cast_c/tainted/plea.png")
const SINK := preload("res://assets/cast_c/tainted/sink.png")
const FALL := preload("res://assets/cast_c/tainted/fall.png")
const SIZE := 0.76
var sprite := Sprite2D.new()
var last_position := Vector2.ZERO
var last_step := 0.0
var clock := 0.0
var stagger_left := 0.0
var pleading := false
var plea_time := 0.0
var walking := false
var row := 0
var wind_duration := 0.0
var recovery := 0.0
var attack_column := -1
var striking := false
var frozen := false
var awake := false
var rise := 0.0
var dazzled := 0.0
var step := 0.0
var facing := Vector2.DOWN


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 2
	var outline := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 12.0
	outline.shape = shape
	add_child(outline)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	sprite.offset = Vector2(-64, -112)
	sprite.vframes = 4
	add_child(sprite)
	last_position = position
	_update_sprite(0.0)


func advance(delta: float, target: Vector2, lit: bool, player_at: Vector2) -> bool:
	if not awake:
		return false
	var changed := frozen != lit
	frozen = lit
	if frozen:
		dazzled = 0.42
		if changed:
			queue_redraw()
		return false
	if dazzled > 0.0:
		dazzled = maxf(0.0, dazzled - delta)
		if changed or dazzled == 0.0:
			queue_redraw()
		return false
	if rise > 0.0:
		rise = maxf(0.0, rise - delta)
		queue_redraw()
		return false
	var offset := target - global_position
	if offset.length_squared() > 335.0 * 335.0:
		return false
	if offset.length_squared() < 5.0 * 5.0:
		return false
	facing = offset.normalized()
	velocity = facing * 79.0
	move_and_slide()
	step += delta * 10.0
	queue_redraw()
	return global_position.distance_squared_to(player_at) < 25.0 * 25.0


# The encounter releases the actor immediately. Only the visual remains.
func play_exit(submerge: bool) -> void:
	set_physics_process(false)
	collision_mask = 0
	velocity = Vector2.ZERO
	modulate = Color.WHITE
	sprite.self_modulate = Color.WHITE
	sprite.scale = Vector2.ONE * SIZE
	sprite.offset.y = -112
	sprite.texture = SINK if submerge else FALL
	sprite.hframes = 5
	sprite.frame_coords = Vector2i(0, row)
	queue_redraw()
	var fps := 8.0 if submerge else 10.0
	var sequence := create_tween()
	for column in range(1, sprite.hframes):
		sequence.tween_interval(1.0 / fps)
		sequence.tween_callback(sprite.set_frame_coords.bind(Vector2i(column, row)))
	if submerge:
		sequence.tween_interval(1.0 / fps)
		sequence.tween_callback(queue_free)


# Both chapters advance step on pursuit. Ignore knockback and blocked movement.
func _physics_process(delta: float) -> void:
	_update_sprite(delta)


# Chapter III drives the pose with combat time, including slow motion.
func sync_attack(remaining: float, delta: float) -> void:
	if recovery > 0.0:
		recovery = maxf(0.0, recovery - delta)
		if recovery > 0.0:
			attack_column = 1 if recovery > STRIKE_FRAME else 2
			return
	if remaining <= 0.0:
		attack_column = -1
		wind_duration = 0.0
		striking = false
		return
	wind_duration = maxf(wind_duration, remaining)
	striking = remaining <= STRIKE_FRAME
	# Stretch anticipation to the warning window. Strike frame 1 lands at impact.
	var progress := (wind_duration - remaining) / maxf(wind_duration - STRIKE_FRAME, 0.001)
	attack_column = 0 if striking else clampi(int(progress * 4), 0, 3)


func show_impact() -> void:
	wind_duration = 0.0
	striking = true
	attack_column = 1
	recovery = STRIKE_FRAME * 2.0


func recoil() -> void:
	if not pleading:
		stagger_left = 0.3


func begin_plea(target: Vector2) -> void:
	pleading = true
	plea_time = 0.0
	facing = position.direction_to(target)
	stagger_left = 0.0
	recovery = 0.0
	sync_attack(0.0, 0.0)


func _update_sprite(delta: float) -> void:
	var lit := frozen or dazzled > 0.0
	var moving := not lit and rise <= 0 and step != last_step and not position.is_equal_approx(last_position)
	last_step = step
	last_position = position
	var sheet := WALK if moving else IDLE
	var column := attack_column
	if pleading:
		sheet = PLEA
		column = mini(3, int(plea_time * 6.0))
	elif attack_column >= 0:
		sheet = STRIKE if striking else WINDUP
	elif stagger_left > 0.0:
		sheet = STAGGER
		column = clampi(int((0.3 - stagger_left) * 10.0), 0, 2)
	if sprite.texture != sheet:
		walking = sheet == WALK
		clock = 0.0
		# Batch 03 soles end at 110 rather than 112 in the 128 px cell.
		sprite.offset.y = -110 if sheet == STAGGER or sheet == PLEA else -112
		sprite.texture = sheet
		sprite.hframes = sheet.get_width() / 128
	if recovery <= 0.0 and not facing.is_zero_approx():
		if absf(facing.x) > absf(facing.y):
			row = 1 if facing.x < 0 else 2
		else:
			row = 3 if facing.y < 0 else 0
	if not lit:
		clock += delta * (8.0 if walking else 4.0)
	if column < 0:
		column = int(clock) % sprite.hframes
	sprite.frame_coords = Vector2i(column, row)
	sprite.self_modulate = Color(1.28, 1.4, 1.46) if lit and recovery <= 0.0 and not pleading else Color.WHITE
	sprite.scale = Vector2(SIZE, SIZE * lerpf(1.0, 0.25, clampf(rise / 1.45, 0.0, 1.0)))


func _draw() -> void:
	if sprite.texture == SINK:
		return
	if sprite.texture == FALL:
		draw_rect(Rect2(-21, -5, 42, 6), Color("#111c2369"))
		return
	draw_rect(Rect2(-18, -5, 36, 9), Color("#111c2369"))
