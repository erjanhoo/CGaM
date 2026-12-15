extends Node2D

# World-space prints measured from the feet, independent of animation speed.
const WOOD = preload("res://assets/audio/boot_wood.wav")
const METAL = preload("res://assets/audio/boot_metal.wav")
const ROAD = preload("res://assets/audio/boot_gravel.wav")
const MUD = preload("res://assets/audio/gully_mud_step.wav")
const SURFACES := {
	"res://world.tscn": WOOD, "res://story/police_station.tscn": WOOD,
	"res://story/street/apartment_street.tscn": ROAD, "res://story/street/station_street.tscn": ROAD,
	"res://story/forest/wreck.tscn": METAL, "res://story/forest/gully_bank.tscn": MUD,
	"res://story/forest/gully_trail.tscn": MUD, "res://story/forest/hollow_oak.tscn": MUD,
	"res://story/forest/dawn.tscn": MUD,
}
const LIFETIME := 4.0
@onready var player = get_parent()
@onready var feet: CollisionShape2D = $"../CollisionShape2D"
var boot := AudioStreamPlayer.new()
var last := Vector2.ZERO
var travelled := 0.0
var side := 1
var steps: Array[Vector4] = []


func _ready() -> void:
	top_level = true
	global_transform = Transform2D.IDENTITY
	z_index = -1
	var scene: Node = player.get_parent()
	while scene and not SURFACES.has(scene.scene_file_path):
		scene = scene.get_parent()
	if not scene:
		set_physics_process(false)
		boot.free()
		return
	boot.stream = SURFACES[scene.scene_file_path]
	boot.bus = &"SFX"
	boot.max_polyphony = 2
	add_child(boot)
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
	if not player.controls_enabled or offset.length() > 25:
		travelled = 0
		return
	if offset.is_zero_approx():
		return
	travelled += offset.length()
	var stride := 44.0 if player.sprinting else 36.0
	if travelled < stride:
		return
	travelled -= stride
	side *= -1
	boot.volume_db = -17 if player.sprinting else -21
	boot.pitch_scale = randf_range(0.92, 1.08)
	boot.play()
	if boot.stream in [MUD, ROAD]:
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
