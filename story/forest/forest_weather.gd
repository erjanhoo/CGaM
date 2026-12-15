extends Node2D

const Ground = preload("res://story/forest/forest_floor.gd")
const MIST = preload("res://story/forest/low_mist.gdshader")
var mist := ShaderMaterial.new()
var pools: Array
var ripples: Array[Vector3] = []
var time := 0.0
var stride := 0.0
var bank: bool
var rng := RandomNumberGenerator.new()
var next_drop := 0.0
var last_step := Vector2.ZERO
@onready var scene = get_parent()


func _ready() -> void:
	bank = scene.name == &"GullyBank"
	pools = Ground.BANK_POOLS if bank else Ground.TRAIL_POOLS
	z_index = -2
	mist.shader = MIST
	var veil := ColorRect.new()
	veil.size = Vector2(2384,700) if bank else Vector2(2304,768)
	if bank:
		veil.position = -veil.size * .5
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.material = mist
	mist.set_shader_parameter(&"extent", veil.size)
	add_child(veil)


func _process(delta: float) -> void:
	var motion: float = Presentation.motion
	if motion <= 0:
		if not ripples.is_empty():
			ripples.clear()
			queue_redraw()
		return
	time += delta * motion
	mist.set_shader_parameter(&"seconds", time)
	var rain: float = (1.0 - scene.morning) if bank else 1.0
	mist.set_shader_parameter(&"density", .52 + rain * .55)
	if time >= next_drop and rain > .08:
		next_drop = time + rng.randf_range(.055, .13) / rain
		var water: Vector3 = pools[rng.randi_range(0,pools.size()-1)]
		ripples.append(Vector3(water.x + rng.randf_range(-.51,.51)*water.z, water.y + rng.randf_range(-6,6), time))
	var foot: Vector2 = scene.feet.global_position
	var moved := foot.distance_to(last_step)
	last_step = foot
	if not scene.busy and moved < 32.0:
		stride += moved
		if stride >= 21.0:
			stride = 0
			for water: Vector3 in pools:
				var uv := (foot - Vector2(water.x,water.y)) / Vector2(water.z * .85, 15)
				if uv.length_squared() < 1:
					ripples.append(Vector3(foot.x,foot.y,-time))
					break
	while not ripples.is_empty() and time - absf(ripples[0].z) > .72:
		ripples.pop_front()
	queue_redraw()


func _draw() -> void:
	for wave in ripples:
		var t := (time - absf(wave.z)) / .72
		var step := wave.z < 0
		var radius := 2 + roundf((24 if step else 11) * t)
		var center := Vector2(wave.x,wave.y).round()
		var tint := Color("#c6efff", (1.0-t) * (.85 if step else .52))
		for side: float in [-1.0,1.0]:
			draw_rect(Rect2(center + Vector2(-radius*.46, side*roundf(radius*.35)), Vector2(radius*.92,2)),tint)
			draw_rect(Rect2(center + Vector2(side*radius-1,-1),Vector2(3,3)),tint)
			if step and t < .38:
				draw_rect(Rect2(center + Vector2(side*radius, -sin(8*t)*9),Vector2(3,3)),tint)
