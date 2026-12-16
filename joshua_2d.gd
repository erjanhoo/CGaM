extends CharacterBody2D

enum LanternState { LOWERED, RAISING, RAISED, LOWERING }

# Two contacts per gait cycle. Keep the visible stride and the sounds together.
const WALK_STEPS_PER_SECOND := 2.4
const RUN_STEPS_PER_SECOND := 3.4

@export var walk_speed: float = 145.0
@export var run_speed: float = 235.0
@export var acceleration: float = 950.0
@export var friction: float = 1200.0

@export_group("Lantern")
@export_range(0.0, 0.2, 0.005) var flicker_strength: float = 0.035
@export_range(0.05, 1.0, 0.01) var transition_seconds: float = 0.32

@onready var sprite: AnimatedSprite2D = $Visual
@onready var lantern_light: PointLight2D = $LanternLight
@onready var lantern_glass: Sprite2D = $LanternLight/LanternGlass
@onready var lantern_base_energy: float = lantern_light.energy

const BEAM_ROTATION := {"right": 0.0, "down": PI * 0.5, "left": PI, "up": -PI * 0.5}

var controls_enabled: bool = true
var facing: String = "down"
var transition_facing: String = "down"
var sprinting: bool = false
var lantern_offsets: Dictionary
var lantern_state := LanternState.LOWERED
var lantern_fade: float = 0.0
var flicker_phase: float = 0.0


func _ready() -> void:
	add_to_group("player_joshua")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	lantern_offsets = sprite.sprite_frames.get_meta("lantern_flames", {})
	sprite.frame_changed.connect(_place_lantern)
	sprite.animation_changed.connect(_place_lantern)
	sprite.play("idle_down")


func set_controls_enabled(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		velocity = Vector2.ZERO
		_update_animation()


func restore_lantern(raised: bool) -> void:
	lantern_state = LanternState.RAISED if raised else LanternState.LOWERED
	lantern_fade = 1.0 if raised else 0.0
	_update_animation()
	_update_lantern(0.0)


func _physics_process(delta: float) -> void:
	if not controls_enabled:
		_update_lantern(delta)
		_update_animation()
		return

	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	sprinting = Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint")
	var target_speed := run_speed if sprinting else walk_speed

	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(
			direction * target_speed,
			acceleration * delta
		)
	else:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			friction * delta
		)

	move_and_slide()

	# Update facing direction
	if direction != Vector2.ZERO:
		if abs(direction.x) > abs(direction.y):
			facing = "right" if direction.x > 0 else "left"
		else:
			facing = "down" if direction.y > 0 else "up"

	_update_lantern(delta)
	_update_animation()


func _update_animation() -> void:
	var moving := velocity.length_squared() > 25.0
	var animation: StringName
	if lantern_state == LanternState.RAISING or lantern_state == LanternState.LOWERING:
		var transition := "raise" if lantern_state == LanternState.RAISING else "lower"
		animation = StringName(transition + "_lantern_" + transition_facing)
	else:
		var motion := "idle"
		if moving:
			motion = "run" if sprinting else "walk"
		var mode := "_lantern" if lantern_state == LanternState.RAISED else ""
		animation = StringName(motion + mode + "_" + facing)

	if sprite.animation != animation:
		_play_animation(animation)
	if lantern_state == LanternState.RAISING or lantern_state == LanternState.LOWERING:
		sprite.speed_scale = 0.40 / transition_seconds
	elif moving:
		var target_speed := run_speed if sprinting else walk_speed
		var cadence := RUN_STEPS_PER_SECOND if sprinting else WALK_STEPS_PER_SECOND
		var frames := sprite.sprite_frames
		var cycle_time := frames.get_frame_count(animation) / frames.get_animation_speed(animation)
		sprite.speed_scale = cycle_time * cadence * 0.5 * clampf(velocity.length() / target_speed, 0.65, 1.25)
	else:
		sprite.speed_scale = 1.0


func _play_animation(animation: StringName) -> void:
	var previous := String(sprite.animation)
	var next := String(animation)
	var previous_is_gait := previous.begins_with("walk_") or previous.begins_with("run_")
	var next_is_gait := next.begins_with("walk_") or next.begins_with("run_")
	if not previous_is_gait or not next_is_gait:
		sprite.play(animation)
		return

	# Stay on the same step when changing facing or switching between walk and run.
	var frames := sprite.sprite_frames
	var phase := (sprite.frame + sprite.frame_progress) / frames.get_frame_count(sprite.animation)
	var next_frame := phase * frames.get_frame_count(animation)
	sprite.play(animation)
	sprite.set_frame_and_progress(floori(next_frame), fposmod(next_frame, 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled or not event.is_action_pressed("toggle_lantern"):
		return
	if lantern_state == LanternState.LOWERED:
		transition_facing = facing
		lantern_state = LanternState.RAISING
	elif lantern_state == LanternState.RAISED:
		transition_facing = facing
		lantern_state = LanternState.LOWERING


func _update_lantern(delta: float) -> void:
	var fade_step := delta / transition_seconds
	match lantern_state:
		LanternState.RAISING:
			lantern_fade = move_toward(lantern_fade, 1.0, fade_step)
			if lantern_fade == 1.0:
				lantern_state = LanternState.RAISED
		LanternState.LOWERING:
			lantern_fade = move_toward(lantern_fade, 0.0, fade_step)
			if lantern_fade == 0.0:
				lantern_state = LanternState.LOWERED

	lantern_light.enabled = lantern_fade > 0.0
	lantern_glass.visible = lantern_light.enabled
	if lantern_light.enabled:
		flicker_phase = fposmod(flicker_phase + delta, TAU * 2.0)
		var flicker := 0.65 * sin(flicker_phase * 5.0) + 0.35 * sin(flicker_phase * 8.5)
		lantern_light.energy = lantern_base_energy * lantern_fade * (1.0 + flicker_strength * flicker)
		lantern_glass.modulate.a = 0.82 * lantern_fade * (1.0 + flicker_strength * flicker)
		_place_lantern()


func _place_lantern() -> void:
	if not lantern_light.enabled:
		return
	var beam_facing := transition_facing if lantern_state in [LanternState.RAISING, LanternState.LOWERING] else facing
	lantern_light.rotation = BEAM_ROTATION[beam_facing]
	var positions: PackedVector2Array = lantern_offsets.get(sprite.animation, PackedVector2Array())
	if sprite.frame < positions.size():
		lantern_light.position = positions[sprite.frame]
