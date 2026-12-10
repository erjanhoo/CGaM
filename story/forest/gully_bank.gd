extends Node2D

const SAVE = preload("res://story/checkpoint_store.gd")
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
	"Выбрался. Грязь по локоть. За шумом ручья моих шагов не слышно.",
	"Фонарь опять движется. Он ищет меня.",
	"Поляна на западе, за подъёмом. Там машина Эрни.",
]
const GLIMPSES := [
	[["Джошуа", "Девочка. В красном плаще. Между деревьями.", LINES.THOUGHT],
		["Джошуа", "У Лили плащ жёлтый. Жёлтый.", LINES.THOUGHT],
		["Джошуа", "Она уходит. В ту сторону.", LINES.THOUGHT]],
	[["Джошуа", "Опять она. За камнями.", LINES.THOUGHT]],
	[["???", "Я здесь, папа."], ["Джошуа", "Иду, жучок.", LINES.THOUGHT]],
]

@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var camera: Camera2D = $Joshua/Camera2D
@onready var dialogue = $Dialogue/DialogueUI
@onready var stream: AudioStreamPlayer = $Stream
@onready var figure = $Figure
var overlay := OVERLAY.new()
var meter := METER.new()
var spirit: CharacterBody2D
var spirit_animation: Tween
var sanctuary := PointLight2D.new()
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
	_add_collision()
	_add_filters()
	_add_lights()
	camera.zoom = Vector2(1.11, 1.11)
	camera.limit_left = -1192
	camera.limit_right = 1192
	camera.limit_top = -350
	camera.limit_bottom = 350
	add_child(overlay)
	overlay.hint.text = "Вернитесь на поляну"
	overlay.hint.hide()
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
	meter.display_sanity(sanity)
	var hearing := PERCEPTION.new()
	add_child(hearing)
	hearing.attach(meter)
	_reset_entities()
	figure.hide()
	_set_busy(true)
	stream.finished.connect(stream.play)
	stream.play()
	await overlay.fade_to(0.0, 0.95)
	await _say(LINES.thoughts(INTRO))
	figure.show()
	overlay.hint.show()
	_set_busy(false)


func _physics_process(delta: float) -> void:
	if busy or done:
		return
	queue_redraw()
	figure.advance(delta)
	var has_light: bool = player.lantern_light.enabled
	if figure.observe(feet.global_position, has_light, delta):
		_reset_bank("Он увидел меня.")
		return
	_tick_sanity(delta, has_light)
	if sanity <= 0:
		_reset_bank("Я потерял сознание. Снова у начала тропы.")
		return
	for i in ART.THRESHOLDS.size():
		if not visited.has(i) and feet.global_position.x < ART.THRESHOLDS[i]:
			_glimpse(i)
			return
	if feet.global_position.x < ART.END:
		_finish_bank()


func _draw() -> void:
	var ticks := Time.get_ticks_msec() * 0.001
	for i in range(47):
		var x := fposmod(float(i * 139) - ticks * float(26 + i % 13), 2350.0) - 1175.0
		var y := 225.0 + float(posmod(i * 41, 103))
		draw_rect(Rect2(Vector2(x, y).snapped(Vector2(2, 2)), Vector2(15 + i % 9, 2)), Color(0.40, 0.53, 0.64, 0.32))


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
		await _say(GLIMPSES[i])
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
	_clear_spirit()
	visited.clear()
	dark_timer = 0.0
	lamp_flicker = 0.0
	player.position = ART.SPAWN - feet.position * player.scale
	player.facing = "left"
	camera.reset_smoothing()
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
	figure.reset_detection()
	if value:
		player.lantern_light.show()


func _say(lines: Array) -> void:
	dialogue.begin(lines, true, true)
	await dialogue.finished


func _build_art() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1192, 350)
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var art := ART.new()
	art.position = Vector2(view.size) / 2.0
	art.scale = Vector2(0.5, 0.5)
	view.add_child(art)
	var background := Sprite2D.new()
	background.texture = view.get_texture()
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.scale = Vector2(2, 2)
	background.z_index = -3
	add_child(background)


func _add_collision() -> void:
	var solid := StaticBody2D.new()
	solid.collision_layer = 3
	add_child(solid)
	var bounds := [Rect2(-1220, -227, 2440, 106), Rect2(-1220, 195, 2440, 123),
		Rect2(1035, -120, 166, 320), Rect2(-1240, -120, 155, 320)]
	for rect: Rect2 in ART.STONES:
		bounds.append(rect)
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
		var appearance := ShaderMaterial.new()
		appearance.shader = shader
		if shader == BREAKING:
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
