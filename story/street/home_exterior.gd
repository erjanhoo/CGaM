extends Node2D

# The 1672×941 plate is framed in world units, with the origin at its centre.
const PLATE = preload("res://story/street/home_overhead.png")
const WEATHER = preload("res://story/street/street_rain.gdshader")
const RAIN = preload("res://assets/audio/apartment_rain.wav")
const Cue = preload("res://story/interaction_cue.gd")
const SIZE := Vector2(1044, 588)
const WALKABLE := Rect2(-476, -198, 983, 474)
const SPAWN := Vector2(-273, -16)
const CAR := Rect2(15, -42, 85, 218)
const DRIVER := Vector2(-11, 62)
const OBSTACLES: Array[Rect2] = [
	Rect2(-522, -294, 479, 226), # apartment, excluding steps
	CAR,
	Rect2(-393, 210, 34, 24), # lit lamppost
	Rect2(461, -116, 35, 28), # unlit lamppost
	Rect2(-522, 252, 485, 42), # fence
	Rect2(-237, 229, 150, 34), # bushes
	Rect2(-522, 193, 88, 70),
]
const RAIN_DB := -20.0
var player: CharacterBody2D
var camera: Camera2D
var weather := ShaderMaterial.new()
var sound := AudioStreamPlayer.new()
var reflection := Sprite2D.new()
var visual: AnimatedSprite2D
var elapsed := 0.0


func setup(joshua: CharacterBody2D, view: Camera2D, cue: Cue) -> void:
	player = joshua
	visual = player.get_node("Visual")
	camera = view
	player.scale = Vector2.ONE * 0.80
	player.position = SPAWN - player.get_node("CollisionShape2D").position * player.scale
	var background := Sprite2D.new()
	background.texture = PLATE
	background.scale = SIZE / PLATE.get_size()
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.z_index = -3
	add_child(background)
	var ambient := CanvasModulate.new()
	ambient.color = Color("c2d2f1")
	add_child(ambient)
	reflection.z_index = -2
	reflection.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reflection.scale = player.scale * Vector2(1, -0.23)
	reflection.modulate = Color(0.69, 0.78, 0.91, 0.15)
	add_child(reflection)
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([Vector2(-25, 47), Vector2(-13, 42),
		Vector2(16, 42), Vector2(25, 47), Vector2(13, 52), Vector2(-14, 52)])
	shadow.color = Color("070c1c99")
	shadow.show_behind_parent = true
	player.add_child(shadow)
	var rain := ColorRect.new()
	rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rain.size = SIZE
	rain.position = -SIZE / 2
	rain.z_index = 3
	weather.shader = WEATHER
	rain.material = weather
	add_child(rain)

	# Keep the cue behind Joshua when he reaches the driver's side.
	cue.z_index = -1
	cue.configure(CAR.grow(3.0), 11.0)

	camera.limit_left = -522
	camera.limit_right = 522
	camera.limit_top = -294
	camera.limit_bottom = 294
	get_viewport().size_changed.connect(_resize)
	_resize()
	sound.stream = RAIN
	sound.bus = &"World"
	sound.volume_db = -55.0
	add_child(sound)
	sound.finished.connect(sound.play)
	sound.play()
	resume_rain()


func _resize() -> void:
	var ratio := get_viewport_rect().size / SIZE
	camera.zoom = Vector2.ONE * maxf(ratio.x, ratio.y)


func check_spawn(feet: CollisionShape2D) -> void:
	# Older saves used a much larger street and could place Joshua in a wall.
	var margin := (feet.shape as RectangleShape2D).size * player.scale * 0.5
	var footprint := Rect2(feet.global_position - margin, margin * 2.0)
	if not WALKABLE.grow(0.5).encloses(footprint) or OBSTACLES.any(
			func(block: Rect2) -> bool: return block.intersects(footprint)):
		player.position += SPAWN - feet.global_position


func _process(delta: float) -> void:
	elapsed += delta
	weather.set_shader_parameter("seconds", elapsed)
	reflection.visible = player.visible
	reflection.position = player.position + Vector2(0, 48)
	reflection.texture = visual.sprite_frames.get_frame_texture(visual.animation, visual.frame)
	reflection.flip_h = visual.flip_h


func resume_rain() -> void:
	create_tween().tween_property(sound, "volume_db", RAIN_DB, 0.85)


func enter_car() -> void:
	var destination: Vector2 = DRIVER - player.get_node("CollisionShape2D").position * player.scale
	var offset: Vector2 = destination - player.position
	if offset.length() > 4.0:
		player.facing = "down" if offset.y > 0 else "up"
		if absf(offset.x) > absf(offset.y):
			player.facing = "right" if offset.x > 0 else "left"
		player.velocity = offset.normalized() * 145.0
		await create_tween().tween_property(player, "position", destination, offset.length() / 145.0).finished
	player.velocity = Vector2.ZERO
	player.facing = "right"
	create_tween().tween_property(sound, "volume_db", -54.0, 0.85)
	await get_tree().create_timer(0.16, false).timeout
