extends Node2D

const Layout := preload("res://story/forest/trail_layout.gd")
const Art := preload("res://story/forest/trail_art.gd")
const Lines := preload("res://story/forest/trail_lines.gd")
const Save := preload("res://story/checkpoint_store.gd")
const Overlay := preload("res://story/street/travel_overlay.gd")
const Meter := preload("res://story/forest/sanity_meter.gd")
const Cue := preload("res://story/interaction_cue.gd")
const Weather := preload("res://story/forest/forest_weather.gdshader")
const Distortion := preload("res://story/forest/gully_distortion.gdshader")
const Glow := preload("res://assets/lighting/lantern_light.png")
const THUD := preload("res://assets/audio/reconstruction_chime.wav")
const Perception := preload("res://story/forest/perception_audio.gd")
const RAIN_VOLUME := -28.0
const HIDE_SECONDS := 12.0
const REACH := 67.0
const INSPECTABLES := {
	&"sign": Layout.SIGN, &"log": Layout.LOG, &"stump": Layout.STUMP, &"sigil": Layout.SIGIL,
}

enum Phase { TRAIL, PATROL, HIDE }

@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var camera: Camera2D = $Joshua/Camera2D
@onready var patrol = $Patrol
@onready var dialogue = $Dialogue/DialogueUI
@onready var rain: AudioStreamPlayer = $Rain

var overlay := Overlay.new()
var meter := Meter.new()
var cue := Cue.new()
var marker := PointLight2D.new()
var glimmer := PointLight2D.new()
var pressure := ShaderMaterial.new()
var sting := AudioStreamPlayer.new()
var light_status: Label
var panel_hint: Label
var hint_timer := 0.0

var phase := Phase.TRAIL
var busy := true
var sanity := 60
var attitude := ""
var flask_drank := false
var checkpoint_sanity := 60
var checkpoint_position := Layout.ENTRY
var darkness := 0.0
var darkness_streak := 0.0
var darkness_hint_shown := false
var first_voice_done := false
var second_voice_done := false
var lantern_seen := false
var backtrack_warned := false
var inspected: Dictionary = {}
var respawn_count := 0
var hide_left := HIDE_SECONDS
var seconds_here := 0.0
var target: StringName = &""


func _ready() -> void:
	var snapshot := Save.arrival_snapshot(get_tree(), Save.TRAIL)
	sanity = snapshot.get("sanity", 60)
	attitude = snapshot.get("ernie_first_call_attitude", "")
	flask_drank = snapshot.get("flask_drank", false)
	checkpoint_sanity = sanity
	_add_background()
	_add_terrain()
	_add_weather()
	_add_ui()
	_add_lighting()
	add_child(cue)
	_place_player(checkpoint_position)
	player.set_controls_enabled(false)
	camera.zoom = Vector2(1.13, 1.13)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = Layout.SIZE.x
	camera.limit_bottom = Layout.SIZE.y
	camera.reset_smoothing()
	rain.volume_db = RAIN_VOLUME
	rain.finished.connect(rain.play)
	rain.play()
	sting.stream = THUD
	sting.bus = &"SFX"
	sting.volume_db = -9.0
	sting.pitch_scale = 0.60
	add_child(sting)
	_set_sanity(0)
	var hearing := Perception.new()
	add_child(hearing)
	hearing.attach(meter)
	_update_ui()
	await overlay.fade_to(0.0, 0.8)
	await _say(Lines.thoughts(Lines.PATH_LINES))
	_set_busy(false)


func _physics_process(delta: float) -> void:
	seconds_here += delta
	var flashlight := _flashlight_is_on()
	_update_lighting(flashlight)
	if busy:
		return

	_sync_target()
	_update_ui()
	if _update_darkness(delta, flashlight):
		return
	if _check_story():
		return

	patrol.advance(delta)
	if phase != Phase.TRAIL and patrol.observe(feet.global_position, flashlight, delta, phase == Phase.HIDE):
		_recover(false)
		return

	if phase == Phase.HIDE:
		hide_left -= delta
		if hide_left <= 0.0:
			_recover(false)


func _process(delta: float) -> void:
	hint_timer = maxf(0.0, hint_timer - delta)
	panel_hint.visible = not busy and hint_timer > 0.0


func _unhandled_input(event: InputEvent) -> void:
	if busy or event.is_echo() or not event.is_action_pressed("interact") or target == &"":
		return

	get_viewport().set_input_as_handled()
	if target == &"door":
		_enter_wreck()
	else:
		_inspect(target)


func _flashlight_is_on() -> bool:
	return player.lantern_state == player.LanternState.RAISED or player.lantern_state == player.LanternState.RAISING


func _update_darkness(delta: float, flashlight: bool) -> bool:
	meter.show_darkness_risk(not flashlight, true, flashlight)
	if flashlight:
		darkness = 0.0
		darkness_streak = 0.0
		return false

	darkness += delta
	darkness_streak += delta
	if not darkness_hint_shown and darkness_streak >= 2.0:
		darkness_hint_shown = true
		_teach_darkness()
		return true

	if darkness >= 1.5:
		darkness -= 1.5
		_set_sanity(-1)
		if sanity <= 0:
			_recover(true)
			return true

	return false


func _check_story() -> bool:
	var x := feet.global_position.x
	if not first_voice_done and x >= Layout.FIRST_VOICE:
		first_voice_done = true
		_hear_voice(Lines.VOICE_ONE)
		return true
	if not lantern_seen and x >= Layout.PATROL_START:
		lantern_seen = true
		_show_lantern()
		return true
	if not second_voice_done and x >= Layout.SECOND_VOICE:
		second_voice_done = true
		_hear_voice(Lines.VOICE_TWO)
		return true
	if phase != Phase.HIDE and x >= Layout.EDGE_START:
		_start_edge()
		return true
	if phase == Phase.HIDE and x < Layout.EDGE_BARRIER:
		_place_player(Vector2(Layout.EDGE_BARRIER + 8, feet.global_position.y))
		player.velocity = Vector2.ZERO
		if not backtrack_warned:
			backtrack_warned = true
			_warn_backtrack()
			return true
	return false


func _teach_darkness() -> void:
	_set_busy(true)
	await _say(Lines.thoughts(Lines.DARKNESS))
	_show_hint("Нажмите F, чтобы остановить потерю рассудка. При срыве Джошуа потеряет сознание.", 6.0)
	_set_busy(false)


func _hear_voice(lines: Array) -> void:
	_set_busy(true)
	rain.volume_db = -80.0
	await get_tree().create_timer(0.85, false).timeout
	await _say(lines)
	create_tween().tween_property(rain, "volume_db", RAIN_VOLUME, 0.55)
	_set_sanity(-5)
	if sanity <= 0:
		_recover(true)
		return
	_set_busy(false)


func _show_lantern() -> void:
	_set_busy(true)
	phase = Phase.PATROL
	patrol.begin_patrol(PackedVector2Array(Layout.PATROL))
	await _say(Lines.thoughts(Lines.LANTERN))
	CaseJournal.record(&"figure")
	_show_hint("Фонарь выдаёт вас издалека. Вблизи он схватит вас даже в темноте.", 6.0)
	_set_sanity(-10)
	if sanity <= 0:
		_recover(true)
		return
	_set_busy(false)


func _start_edge() -> void:
	_set_busy(true)
	phase = Phase.HIDE
	checkpoint_position = Layout.EDGE_CHECKPOINT
	checkpoint_sanity = sanity
	backtrack_warned = false
	hide_left = HIDE_SECONDS
	patrol.stop_patrol()
	patrol.hide()
	_update_ui()
	var pan := create_tween().set_trans(Tween.TRANS_SINE)
	pan.tween_property(camera, "offset", Vector2(119, 111), 1.15)
	pan.tween_interval(0.28)
	pan.tween_property(camera, "offset", Vector2.ZERO, 0.7)
	await pan.finished
	await _say(Lines.thoughts(Lines.EDGE))
	_begin_hide()


func _begin_hide() -> void:
	hide_left = HIDE_SECONDS
	patrol.begin_patrol(PackedVector2Array(Layout.APPROACH), 0, Vector2.DOWN, false)
	_show_hint("Спуститесь к фюзеляжу и нажмите E у открытой двери.", 4.5)
	_set_busy(false)


func _warn_backtrack() -> void:
	_set_busy(true)
	await _say(Lines.thoughts(["Назад нельзя. Не сейчас."]))
	_set_busy(false)


func _enter_wreck() -> void:
	_set_busy(true)
	await overlay.fade_to(1.0, 0.45)
	var error := Save.enter_checkpoint(get_tree(), Save.WRECK, attitude, sanity, flask_drank)
	if error != OK:
		push_warning("Wreck scene could not load: " + error_string(error))
		await overlay.fade_to(0.0, 0.35)
		_set_busy(false)


func _recover(collapsed: bool) -> void:
	_set_busy(true)
	sting.pitch_scale = 0.54 if collapsed else 0.71
	sting.play()
	await overlay.fade_to(1.0, 0.24 if collapsed else 0.17)
	await get_tree().create_timer(0.47, false).timeout
	_place_player(checkpoint_position)
	camera.reset_smoothing()
	sanity = maxi(checkpoint_sanity - 10, 35)
	_set_sanity(0)
	darkness = 0.0
	darkness_streak = 0.0
	patrol.reset_detection()
	patrol.stop_patrol()
	patrol.hide()
	if phase == Phase.PATROL:
		patrol.begin_patrol(PackedVector2Array(Layout.PATROL), 2, Vector2.LEFT)
	await overlay.fade_to(0.0, 0.60)
	if collapsed:
		await _say(Lines.thoughts(["Я потерял сознание. Теперь я снова там, откуда пришёл."]))
	if phase == Phase.HIDE:
		if not collapsed:
			await _say(Lines.thoughts(["Он идёт. Скорее внутрь."]))
		_begin_hide()
		return

	if not collapsed:
		var thought: String = Lines.CAUGHT[respawn_count % Lines.CAUGHT.size()]
		respawn_count += 1
		await _say(Lines.thoughts([thought]))
	_set_busy(false)


func _inspect(id: StringName) -> void:
	var seen := inspected.has(id)
	var items: Array
	match id:
		&"sign":
			items = ["Закрыто. Конечно."] if seen else ["ТРОПА К ОВРАГУ — ЗАКРЫТО. Кто-то соскрёб половину последнего слова."]
		&"log":
			items = ["Морские ракушки. Посреди леса."] if seen else ["Поваленный дуб. На нижней стороне — ракушки. До моря две мили."]
			if meter.level < 3 and not seen:
				items.append("Они открываются и закрываются. Нет. Показалось.")
		&"stump":
			items = ["Кости указывают на восток."] if seen else ["На пне огарки свечей и рыбьи кости. Все хребты направлены на восток. К морю."]
			if meter.level < 3 and not seen:
				items.append("Они ещё мокрые. Будто их только вынули из воды.")
		&"sigil":
			items = ["Старше крушения?"] if seen else ["Та же спираль. Кора уже затянула края. Они приходят сюда много лет."]
			if meter.level < 3 and not seen:
				items.append("Спираль крутится. Не смотри.")
	if not _flashlight_is_on() and not _close_enough(INSPECTABLES[id], 30.0):
		items = ["Отсюда не разглядеть. Надо подойти или включить фонарь."]
		seen = true

	_set_busy(true)
	await _say(Lines.thoughts(items))
	if not seen:
		inspected[id] = true
		if id in [&"stump", &"sigil"]:
			_set_sanity(-5)
			if sanity <= 0:
				_recover(true)
				return
	_set_busy(false)


func _set_busy(value: bool) -> void:
	busy = value
	player.set_controls_enabled(not value)
	if value:
		cue.hide()
		panel_hint.hide()
		target = &""
		if patrol.is_visible_in_tree():
			patrol.pause()


func _say(lines: Array) -> void:
	dialogue.begin(lines, true, true)
	await dialogue.finished


func _set_sanity(change: int) -> void:
	sanity = clampi(sanity + change, 0, 100)
	meter.display_sanity(sanity)
	var amount: float = [1.0, 1.0, 0.34, 0.0][meter.level]
	pressure.set_shader_parameter("strain", amount)


func _show_hint(message: String, duration: float = 4.5) -> void:
	panel_hint.text = message
	hint_timer = duration


func _sync_target() -> void:
	var next: StringName = &""
	var best := REACH
	if phase == Phase.HIDE:
		if _close_enough(Layout.DOOR_RECT, 69.0):
			next = &"door"
	else:
		for id: StringName in INSPECTABLES:
			var distance := _distance_to(INSPECTABLES[id])
			if distance < best:
				next = id
				best = distance
	if next == target:
		return

	target = next
	cue.visible = target != &""
	if cue.visible:
		var bounds: Rect2 = Layout.DOOR_RECT if target == &"door" else INSPECTABLES[target]
		cue.configure(bounds, 4.0)


func _distance_to(bounds: Rect2) -> float:
	var closest := feet.global_position.clamp(bounds.position, bounds.end)
	return feet.global_position.distance_to(closest)


func _close_enough(bounds: Rect2, radius: float) -> bool:
	return _distance_to(bounds) <= radius


func _place_player(ground_position: Vector2) -> void:
	player.global_position = ground_position - feet.position * player.scale
	player.velocity = Vector2.ZERO
	player.facing = "right"


func _update_ui() -> void:
	var objective := "Идите по следам на восток"
	if phase == Phase.HIDE:
		objective = "СПРЯЧЬТЕСЬ • %02d" % ceili(maxf(0.0, hide_left))
		if target == &"door":
			objective = "E — спрятаться • %02d" % ceili(maxf(0.0, hide_left))
	if overlay.hint.text != objective:
		overlay.hint.text = objective

	var light_text := "F • Фонарь: вкл." if _flashlight_is_on() else "F • Фонарь: выкл."
	if light_status.text != light_text:
		light_status.text = light_text


func _update_lighting(flashlight: bool) -> void:
	glimmer.visible = not flashlight
	player.lantern_light.visible = meter.level != 1 or fmod(seconds_here, 8.7) < 8.39
	marker.visible = phase == Phase.HIDE
	marker.energy = 0.6 + (sin(seconds_here * 5.6) + 1.0) * 0.28


func _add_ui() -> void:
	add_child(overlay)
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
	light_status = _label(Vector2(20, 141), Vector2(168, 26), 16)
	panel_hint = _label(Vector2.ZERO, Vector2(610, 56), 19)
	panel_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel_hint.offset_left = -305
	panel_hint.offset_right = 305
	panel_hint.offset_top = -115
	panel_hint.offset_bottom = -59
	panel_hint.hide()


func _label(position_at: Vector2, size_at: Vector2, font_size: int) -> Label:
	var label := Label.new()
	overlay.add_child(label)
	overlay.move_child(label, overlay.black.get_index())
	label.position = position_at
	label.size = size_at
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", Overlay.SCENE_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#181c23ee")
	style.border_color = Color("#946f42")
	style.set_border_width_all(1)
	style.content_margin_left = 8
	style.content_margin_right = 8
	label.add_theme_stylebox_override("normal", style)
	return label


func _add_background() -> void:
	var canvas := SubViewport.new()
	canvas.size = Layout.SIZE / 2
	canvas.disable_3d = true
	canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(canvas)
	var art := Art.new()
	art.scale = Vector2(0.5, 0.5)
	canvas.add_child(art)
	var background := Sprite2D.new()
	background.texture = canvas.get_texture()
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.centered = false
	background.scale = Vector2(2, 2)
	background.z_index = -3
	add_child(background)


func _add_terrain() -> void:
	var terrain := StaticBody2D.new()
	terrain.collision_layer = 3
	add_child(terrain)
	var blocks: Array = Layout.BOUNDARIES + Layout.TREE_BLOCKS
	blocks.append(Layout.WRECK_BODY)
	blocks.append(Layout.LOG.grow(-3))
	for bounds: Rect2 in blocks:
		var shape := RectangleShape2D.new()
		shape.size = bounds.size
		var solid := CollisionShape2D.new()
		solid.position = bounds.get_center()
		solid.shape = shape
		terrain.add_child(solid)
		var shade := LightOccluder2D.new()
		var polygon := OccluderPolygon2D.new()
		polygon.polygon = PackedVector2Array([
			bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end,
			Vector2(bounds.position.x, bounds.end.y),
		])
		shade.occluder = polygon
		add_child(shade)


func _add_weather() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var mat := ShaderMaterial.new()
	mat.shader = Weather
	_full_rect(layer, mat)
	pressure.shader = Distortion
	var update_motion := func(): pressure.set_shader_parameter("motion_scale", Presentation.motion)
	Presentation.updated.connect(update_motion)
	update_motion.call()
	_full_rect(layer, pressure)


func _full_rect(layer: CanvasLayer, material_at: ShaderMaterial) -> void:
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = material_at
	layer.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _add_lighting() -> void:
	glimmer.texture = Glow
	glimmer.position = Vector2(0, 33)
	glimmer.color = Color("#c3d5d8")
	glimmer.energy = 0.56
	glimmer.texture_scale = 0.65
	player.add_child(glimmer)

	marker.texture = Glow
	marker.position = Layout.DOOR_RECT.position + Vector2(22, -8)
	marker.color = Color("#eab780")
	marker.texture_scale = 0.86
	marker.visible = false
	add_child(marker)
