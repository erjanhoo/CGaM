extends Node2D

const Steps = preload("res://story/step_sounds.gd")
const LIFETIME := 4.0
@onready var player = get_parent()
@onready var feet: CollisionShape2D = $"../CollisionShape2D"
@onready var sprite: AnimatedSprite2D = $"../Visual"
@onready var scene := get_parent().get_parent()
var sounds := Steps.new()
var boots: Array[AudioStreamPlayer] = []
var last := Vector2.ZERO
var travelled := 0.0
var elapsed := 1.0
var previous_frame := -1
var steps: Array[Vector4] = []


func _ready() -> void:
	top_level = true
	global_transform = Transform2D.IDENTITY
	z_index = -1
	# Keep the previous sole's short decay intact when the next one lands.
	for i in 2:
		var boot := AudioStreamPlayer.new()
		boot.bus = &"SFX"
		add_child(boot)
		boots.append(boot)
	last = feet.global_position


func _physics_process(delta: float) -> void:
	if not steps.is_empty():
		for i in steps.size():
			steps[i].w -= delta
		while not steps.is_empty() and steps.front().w <= 0:
			steps.pop_front()
		queue_redraw()
	var pos := feet.global_position
	var offset := pos - last
	last = pos
	elapsed += delta
	if not player.controls_enabled or not player.is_visible_in_tree() or offset.length() > 25:
		travelled = 0
		previous_frame = -1
		return
	if offset.is_zero_approx():
		travelled = 0
		previous_frame = sprite.frame
		return
	travelled += offset.length()
	# Both eight-frame gaits land twice. Check real displacement too, so pushing
	# against a wall or switching direction cannot produce a flurry of hits.
	var clip := String(sprite.animation)
	var gait := clip.begins_with("walk_") or clip.begins_with("run_")
	# Cue the scuff one frame before the heel plants on frames 2 and 6.
	var landed := gait and sprite.frame != previous_frame and sprite.frame in [1, 5]
	previous_frame = sprite.frame
	var running: bool = player.sprinting
	var cadence: float = player.RUN_STEPS_PER_SECOND if running else player.WALK_STEPS_PER_SECOND
	var stride: float = (player.run_speed if running else player.walk_speed) / cadence
	if elapsed < .75 / cadence or travelled < 7:
		return
	# Raising or lowering the lantern temporarily replaces the gait animation.
	if not landed and travelled < stride * (1.35 if gait else 1.0):
		return
	travelled = 0
	elapsed = 0
	var surface := Steps.surface(scene, pos)
	if surface == &"":
		return
	var sample := sounds.next_clip(surface)
	var boot := boots[0 if sounds.left else 1]
	boot.stream = sample
	var indoor := surface in [&"wood", &"tile", &"metal"]
	boot.volume_db = (-31.0 if indoor else -30.0) + (1.0 if running else 0.0)
	boot.pitch_scale = sounds.rng.randf_range(.96, 1.015) + (.025 if running else 0.0)
	boot.play()
	if surface in [&"earth", &"sand", &"gravel"] or scene.scene_file_path.begins_with("res://story/street/"):
		var side := 1 if sounds.left else -1
		var stamp := pos + offset.normalized().orthogonal() * side * 6.0
		steps.append(Vector4(stamp.x, stamp.y, offset.angle(), LIFETIME))
		queue_redraw()


func _draw() -> void:
	for step in steps:
		draw_set_transform(Vector2(step.x, step.y).round(), step.z)
		var fade := smoothstep(0, LIFETIME, step.w)
		var ink := Color(0.035, 0.035, 0.065, .83 * fade)
		draw_rect(Rect2(0, 3, 6, 2), Color(.5, .54, .63, .37 * fade))
		draw_rect(Rect2(-6, -3, 4, 6), ink)
		draw_rect(Rect2(0, -3, 7, 6), ink)
	draw_set_transform(Vector2.ZERO)
