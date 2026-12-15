extends Node2D

const SAVE = preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")
const LINES = preload("res://story/forest/clearing_lines.gd")
const ART = preload("res://story/forest/gully_bank_art.gd")
const OVERLAY = preload("res://story/street/travel_overlay.gd")
const METER = preload("res://story/forest/sanity_meter.gd")
const LILY = preload("res://story/characters/lilith.tscn")
const BREAKING = preload("res://story/forest/wreck_breaking.gdshader")
const WEATHER = preload("res://story/forest/forest_weather.gdshader")
const GLOW = preload("res://assets/lighting/lantern_light.png")
const PERCEPTION = preload("res://story/forest/perception_audio.gd")
const ROUTE := [Vector2(-277, -60), Vector2(84, -60), Vector2(242, -29)]
const INTRO := [
	"Опять этот красный фонарь. Если пойду вдоль ручья, вода заглушит шаги.",
	"Надо идти на запад, до подъёма. Там поляна и машина Эрни.",
]
const GLIMPSES := [
	[["Джошуа", "Лили?.. Нет, у этой девочки красный плащ. У Лили был жёлтый.", LINES.THOUGHT],
		["Джошуа", "Она идёт к подъёму.", LINES.THOUGHT]],
	[["Джошуа", "Вон она, за камнями. Будто ждёт меня.", LINES.THOUGHT]],
	[["???", "Я здесь, папа."], ["Джошуа", "Иду, жучок."]],
]

@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var camera: Camera2D = $Joshua/Camera2D
@onready var dialogue = $Dialogue/DialogueUI
@onready var stream: AudioStreamPlayer = $Stream
@onready var figure = $Figure
var overlay := OVERLAY.new()
var stones := preload("res://story/forest/stone_lure.gd").new()
var meter := METER.new()
var spirit: CharacterBody2D
var spirit_animation: Tween
var sanctuary := PointLight2D.new()
var art := ART.new()
var weather := ShaderMaterial.new()
var morning := 0.0
var visions := preload("res://story/forest/forest_visions.gd").new()
var pressure := ShaderMaterial.new()
var busy := true
var done := false
var sanity := 25
var attitude := ""
var flask_drank := false
var visited: Dictionary = {}
var spoken: Dictionary = {}
var dark_timer := 0.0
var lamp_timer := 3.5
var lamp_flicker := 0.0


func _ready() -> void:
	var snapshot := SAVE.arrival_snapshot(get_tree(), SAVE.BANK)
	sanity = clampi(int(snapshot.get("sanity", 25)), 1, 25)
	attitude = snapshot.get("ernie_first_call_attitude", "")
	flask_drank = snapshot.get("flask_drank", false)
	_build_art()
	add_child(preload("res://story/forest/forest_weather.gd").new())
	add_child(visions)
	visions.attach(art, figure)
	_add_collision()
	_add_filters()
	_add_lights()
	_resize()
	get_viewport().size_changed.connect(_resize)
	camera.limit_left = -1192
	camera.limit_right = 1192
	camera.limit_top = -350
	camera.limit_bottom = 350
	add_child(overlay)
	add_child(stones)
	stones.setup(player, figure, overlay)
	overlay.hint.text = "Вернитесь на поляну"
	overlay.hint.hide()
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
	meter.display_sanity(sanity)
	var hearing := PERCEPTION.new()
	add_child(hearing)
	hearing.attach(meter)
	_reset_entities()
	var manual := Manual.take(self, SAVE.BANK)
	if not manual.is_empty():
		Manual.place(player, manual)
		figure.restore_patrol(manual.get("progress", {}).get("patrol", {}))
		stones.restore(manual.get("progress", {}).get("stones", {}))
	figure.hide()
	_set_busy(true)
	stream.finished.connect(stream.play)
	stream.play()
	await overlay.fade_to(0.0, 0.95)
	if manual.is_empty():
		await _say(LINES.thoughts(INTRO))
	figure.show()
	overlay.hint.show()
	_set_busy(false)


func capture_manual_progress() -> Dictionary:
	return {"patrol": figure.capture_patrol(), "stones": stones.snapshot()}


func _physics_process(delta: float) -> void:
	if busy or done:
		return
	var has_light: bool = player.lantern_light.enabled
	var near_water := feet.global_position.y >= 118.0
	if figure.tick(feet.global_position, has_light, player.get_real_velocity(), delta, near_water):
		_reset_bank("Он догнал меня. Надо было уйти к воде.")
		return
	_tick_sanity(delta, has_light)
	if sanity <= 0:
		_reset_bank("Опять очнулся у обломков. Надо держаться ближе к свету.")
		return
	for i in ART.THRESHOLDS.size():
		if not visited.has(i) and feet.global_position.x < ART.THRESHOLDS[i]:
			_glimpse(i)
			return
	if feet.global_position.x < ART.END:
		_finish_bank()


func _resize() -> void:
	var size := get_viewport_rect().size
	camera.zoom = Vector2.ONE * maxf(size.x / 1080.0, size.y / 700.0)


func _process(delta: float) -> void:
	var progress := inverse_lerp(ART.SPAWN.x, ART.END, feet.global_position.x)
	morning = move_toward(morning, smoothstep(.08, .97, progress), delta * .42)
	art.surface.set_shader_parameter("advance", morning)
	weather.set_shader_parameter("rainfall", 1.0 - morning)
	pressure.set_shader_parameter("intensity", .64 if sanity <= 14 else .32)
	$Ambient.color = Color("#a0abc4").lerp(Color("#ccd7ee"), morning)
	if not done:
		stream.volume_db = -17 - morning * 14


func _tick_sanity(delta: float, light_on: bool) -> void:
	lamp_timer -= delta
	if lamp_timer <= 0.0:
		lamp_timer = randf_range(6.0, 10.0)
		lamp_flicker = 0.32
	lamp_flicker = maxf(0.0, lamp_flicker - delta)
	player.lantern_light.visible = lamp_flicker == 0.0
	var protected := light_on or feet.global_position.distance_to(sanctuary.position) < 150.0
	meter.show_darkness_risk(not protected)
	if protected:
		dark_timer = 0.0
		return
	dark_timer += delta
	if dark_timer >= 1.5:
		dark_timer -= 1.5
		sanity -= 1
		meter.display_sanity(sanity)


func _glimpse(i: int) -> void:
	visited[i] = true
	_clear_spirit()
	spirit = LILY.instantiate()
	spirit.position = Vector2(ART.THRESHOLDS[i] - 159.0, -95.0)
	spirit.modulate = Color("#f59e9b")
	spirit.collision_layer = 0
	spirit.collision_mask = 0
	spirit.set("hide_at_route_end", false)
	add_child(spirit)
	spirit.z_index = 3
	spirit.call("face_toward", spirit.position + Vector2.LEFT)
	if not spoken.has(i):
		spoken[i] = true
		_set_busy(true)
		var pan := create_tween().set_trans(Tween.TRANS_SINE)
		pan.tween_property(camera, "position", Vector2(-87, -36) * Presentation.motion, 0.67)
		await pan.finished
		await _say(GLIMPSES[i])
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(camera, "position", Vector2.ZERO, 0.82)
		_set_busy(false)
	spirit.call("follow_route", PackedVector2Array([spirit.position - Vector2(128, 0)]))
	spirit_animation = create_tween()
	spirit_animation.tween_interval(1.55)
	spirit_animation.tween_property(spirit, "modulate:a", 0.0, 0.50)
	spirit_animation.tween_callback(_clear_spirit)


func _reset_bank(thought: String) -> void:
	_set_busy(true)
	overlay.hint.hide()
	await overlay.fade_to(1.0, 0.48)
	_reset_entities()
	sanity = 25
	meter.display_sanity(sanity)
	await overlay.fade_to(0.0, 0.60)
	await _say(LINES.thoughts([thought]))
	overlay.hint.show()
	_set_busy(false)


func _reset_entities() -> void:
	stones.reset()
	_clear_spirit()
	visited.clear()
	dark_timer = 0.0
	lamp_flicker = 0.0
	player.position = ART.SPAWN - feet.position * player.scale
	player.facing = "left"
	camera.reset_smoothing()
	camera.position = Vector2.ZERO
	figure.position = ROUTE[0]
	var patrol_points := PackedVector2Array(ROUTE)
	patrol_points.append(ROUTE[1])
	figure.begin_patrol(patrol_points, 0, Vector2.RIGHT)


func _clear_spirit() -> void:
	if spirit_animation != null and spirit_animation.is_running():
		spirit_animation.kill()
	if is_instance_valid(spirit):
		spirit.queue_free()
	spirit = null


func _finish_bank() -> void:
	done = true
	_set_busy(true)
	overlay.hint.hide()
	var retreat := create_tween()
	retreat.tween_property(stream, "volume_db", -48.0, 1.5)
	await overlay.fade_to(1.0, 1.5)
	var error := SAVE.enter_checkpoint(get_tree(), SAVE.DAWN, attitude, sanity, flask_drank)
	if error != OK:
		push_error("Returning to Hollow Oak failed: " + error_string(error))
		player.position.x += 75.0
		stream.volume_db = -21.0
		await overlay.fade_to(0.0, 0.45)
		overlay.hint.show()
		done = false
		_set_busy(false)


func _set_busy(value: bool) -> void:
	busy = value
	player.set_controls_enabled(not value)
	if value:
		figure.pause()
		player.lantern_light.show()


func _say(lines: Array) -> void:
	dialogue.begin(lines, true, true)
	await dialogue.finished


func _build_art() -> void:
	art.z_index = -3
	add_child(art)
	for actor in [player, figure]:
		var shade := Polygon2D.new()
		shade.polygon = PackedVector2Array([Vector2(-24, 0), Vector2(-15, -6),
			Vector2(15, -6), Vector2(24, 0), Vector2(15, 6), Vector2(-15, 6)])
		shade.color = Color("#07091399")
		shade.position.y = 47 if actor == player else 30
		shade.show_behind_parent = true
		actor.add_child(shade)


func _add_collision() -> void:
	var solid := StaticBody2D.new()
	solid.collision_layer = 3
	add_child(solid)
	var bounds := [Rect2(-1220, -227, 2440, 106), Rect2(-1220, 195, 2440, 123),
		Rect2(1035, -120, 166, 320), Rect2(-1240, -120, 155, 320)]
	for rect: Rect2 in ART.STONES:
		bounds.append(rect)
	figure.configure(bounds)
	for rect: Rect2 in bounds:
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		var collision := CollisionShape2D.new()
		collision.shape = shape
		collision.position = rect.get_center()
		solid.add_child(collision)


func _add_filters() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	for shader: Shader in [BREAKING, WEATHER]:
		var rect := ColorRect.new()
		var appearance := weather if shader == WEATHER else pressure
		appearance.shader = shader
		if shader == BREAKING:
			appearance.set_shader_parameter("intensity", .32)
			var update_motion := func(): appearance.set_shader_parameter("motion_scale", Presentation.motion)
			Presentation.updated.connect(update_motion)
			update_motion.call()
		rect.material = appearance
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(rect)
		rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _add_lights() -> void:
	sanctuary.texture = GLOW
	sanctuary.texture_scale = 2.1
	sanctuary.position = ART.SPAWN
	sanctuary.color = Color("#9391af")
	sanctuary.energy = 0.48
	add_child(sanctuary)
	for at in [Vector2(-1031, 57), Vector2(-589, 51), Vector2(557, 92)]:
		var light := PointLight2D.new()
		light.position = at
		light.texture = GLOW
		light.color = Color("#667c94")
		light.texture_scale = 1.9
		light.energy = 0.40
		add_child(light)
