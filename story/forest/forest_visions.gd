extends Node2D

# These are render-only apparitions. They have no bodies, clues or AI signals.
enum Event { NONE, RUSTLE, WATCHER, FOOTPRINTS, MARINA, LANTERN }
const SHAPE = preload("res://assets/characters/shrouded_figure_frames.tres")
const WIFE = preload("res://characters/marina/frames.tres")
const CALL = preload("res://assets/audio/woods_call.wav")
const AIR = preload("res://assets/audio/woods_air.wav")
const GLOW = preload("res://assets/lighting/lantern_light.png")
const HOLD := [0., 1.6, 3.4, 4.6, 2.85, 3.2]
const TRAIL := [Vector2(388,310), Vector2(662,295), Vector2(847,238), Vector2(888,517),
	Vector2(1100,261), Vector2(1136,528), Vector2(1279,334), Vector2(1450,290),
	Vector2(1580,464), Vector2(1700,346), Vector2(1872,395), Vector2(2116,389)]
const BANK := [Vector2(803,18), Vector2(663,-57), Vector2(483,42), Vector2(318,-65),
	Vector2(68,-62), Vector2(-182,-66), Vector2(-396,40), Vector2(-690,-63), Vector2(-853,-53)]

var event := Event.NONE
var tier := 0
var cooldown := 5.5
var age := 0.0
var sequence := 0
var bank: bool
var hunter
var wind: ShaderMaterial
var anchor := Vector2.ZERO
var ghost := AnimatedSprite2D.new()
var halo := Sprite2D.new()
var voice := AudioStreamPlayer2D.new()
var rng := RandomNumberGenerator.new()
@onready var scene = get_parent()


func attach(art: Node2D, guard) -> void:
	bank = scene.name == &"GullyBank"
	hunter = guard
	wind = art.material
	z_index = -1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(ghost)
	ghost.hide()
	halo.texture = GLOW
	halo.scale = Vector2.ONE * .53
	halo.hide()
	add_child(halo)
	voice.bus = &"World"
	voice.max_distance = 780
	voice.volume_db = -13
	add_child(voice)


func _lit(at: Vector2) -> bool:
	var beam: PointLight2D = scene.player.lantern_light
	if not beam.enabled or not beam.visible:
		return false
	var to_spirit := at - Vector2(0, 34) - beam.global_position
	if to_spirit.length() > 254 or to_spirit.normalized().dot(beam.global_transform.x.normalized()) < .86:
		return false
	var query := PhysicsRayQueryParameters2D.create(scene.feet.global_position, at, 2)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _spot() -> Vector2:
	var best := Vector2.INF
	var score := INF
	var view: Vector2 = get_viewport_rect().size / scene.camera.zoom * .5
	var center: Vector2 = scene.camera.get_screen_center_position()
	var foot: Vector2 = scene.feet.global_position
	for at: Vector2 in (BANK if bank else TRAIL):
		var offset := (at - center).abs()
		var distance := at.distance_to(foot)
		if offset.x > view.x - 54 or offset.y > view.y - 100 or distance < 135 or distance > 375:
			continue
		if (hunter.active and at.distance_to(hunter.ground()) < 150) or at.distance_to(anchor) < 72:
			continue
		if _lit(at):
			continue
		var weight := absf(distance - 232) + rng.randf_range(0, 115)
		if weight < score:
			best = at
			score = weight
	return best


func _clear() -> void:
	event = Event.NONE
	ghost.stop()
	ghost.hide()
	halo.hide()
	voice.stop()
	wind.set_shader_parameter(&"shiver", 0.)
	queue_redraw()


func _begin(kind: Event, at: Vector2) -> void:
	event = kind
	anchor = at
	age = 0
	if kind in [Event.WATCHER, Event.MARINA]:
		ghost.sprite_frames = WIFE if kind == Event.MARINA else SHAPE
		ghost.play(&"idle_down")
		ghost.position = anchor - Vector2(0, 41 if kind == Event.MARINA else 30)
		ghost.scale = Vector2.ONE * (.78 if kind == Event.MARINA else .98)
		ghost.modulate = Color("#c9f3f300") if kind == Event.MARINA else Color("#070b1400")
		ghost.show()
	if kind == Event.LANTERN:
		halo.position = anchor - Vector2(0,32)
		halo.modulate = Color("#ff342000")
		halo.show()
	if kind in [Event.RUSTLE, Event.WATCHER, Event.MARINA]:
		voice.position = anchor
		voice.stream = AIR if kind == Event.RUSTLE else CALL
		voice.pitch_scale = rng.randf_range(.95,1.04)
		voice.play()


func _physics_process(delta: float) -> void:
	var sanity: int = scene.sanity
	var next := 0 if sanity >= 70 else (1 if sanity > 33 else (2 if sanity > 14 else 3))
	if tier != next:
		tier = next
		sequence = 0
		cooldown = 5.5 if tier == 1 else 2.25
		_clear()
	var blocked: bool = scene.busy or sanity <= 0 or Presentation.motion <= 0 or tier == 0
	if bank:
		blocked = blocked or is_instance_valid(scene.spirit) or scene.done
	if hunter.active and hunter.state == hunter.State.CHASE:
		blocked = true
	if blocked:
		if event != Event.NONE:
			_clear()
		cooldown = maxf(cooldown, 1.8)
		return
	if event == Event.NONE:
		cooldown -= delta
		if cooldown > 0:
			return
		var at := _spot()
		if not at.is_finite():
			anchor = Vector2.INF # Allow the same spot if the camera leaves no other choice.
			cooldown = .45
			return
		var kind := Event.RUSTLE
		if tier == 2:
			kind = Event.WATCHER if sequence % 2 == 0 else Event.FOOTPRINTS
		elif tier == 3:
			kind = [Event.MARINA, Event.LANTERN, Event.FOOTPRINTS, Event.WATCHER][sequence % 4]
		_begin(kind, at)
		sequence += 1
		cooldown = rng.randf_range(13, 21) if tier == 1 else rng.randf_range(5, 9)
	age += delta
	var duration: float = HOLD[event]
	if age >= duration or (event != Event.RUSTLE and (_lit(anchor) or anchor.distance_to(scene.feet.global_position) < 87)):
		_clear()
		return
	var fade := smoothstep(0, .55, age) * smoothstep(0, .72, duration - age)
	if event == Event.RUSTLE:
		wind.set_shader_parameter(&"shiver", sin(13*age)*fade)
		wind.set_shader_parameter(&"source", anchor.x)
	elif event == Event.LANTERN:
		halo.modulate.a = .72 * fade
		halo.position.y = anchor.y - 32 + roundf(sin(age * 4) * 3 * Presentation.motion)
	elif ghost.visible:
		ghost.modulate.a = fade * (.72 if event == Event.MARINA else .91)
		if event == Event.MARINA:
			ghost.position.y = anchor.y - 41 - roundf(sin(age * 1.8) * 5 * Presentation.motion)
	queue_redraw()


func _draw() -> void:
	if event == Event.LANTERN:
		var p := halo.position
		var alpha := smoothstep(0,.52,age) * smoothstep(0,.52,HOLD[event]-age)
		draw_rect(Rect2(p - Vector2(7,9),Vector2(14,18)), Color("#160917",alpha))
		draw_rect(Rect2(p - Vector2(5,6),Vector2(10,12)), Color("#cf3127",alpha))
		draw_rect(Rect2(p - Vector2(2,3),Vector2(4,6)), Color("#ffad79",alpha))
	elif event == Event.FOOTPRINTS:
		for i in 7:
			var t := age - i * .3
			var opacity := smoothstep(0,.18,t) * smoothstep(0,1.4,2.8-t)
			var point := anchor + Vector2((i-3)*13, i*8 + (i%2)*9)
			draw_set_transform(point, .55)
			draw_rect(Rect2(-4,-3,5,6), Color("#0a111e",opacity))
			draw_rect(Rect2(3,-4,6,7), Color("#111828",opacity))
			draw_rect(Rect2(5,3,4,2), Color("#8ba8b1",opacity*.7))
		draw_set_transform(Vector2.ZERO)
