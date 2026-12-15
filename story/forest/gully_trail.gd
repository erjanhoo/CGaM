extends Node2D

const Layout := preload("res://story/forest/trail_layout.gd")
const Art := preload("res://story/forest/trail_art.gd")
const Lines := preload("res://story/forest/trail_lines.gd")
const Save := preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")
const Overlay := preload("res://story/street/travel_overlay.gd")
const Meter := preload("res://story/forest/sanity_meter.gd")
const Cue := preload("res://story/interaction_cue.gd")
const Weather := preload("res://story/street/street_rain.gdshader")
const Distortion := preload("res://story/forest/gully_distortion.gdshader")
const Glow := preload("res://assets/lighting/lantern_light.png")
const THUD := preload("res://assets/audio/reconstruction_chime.wav")
const Perception := preload("res://story/forest/perception_audio.gd")
const RAIN_VOLUME := -28.0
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
var stones := preload("res://story/forest/stone_lure.gd").new()
var meter := Meter.new()
var cue := Cue.new()
var marker := PointLight2D.new()
var glimmer := PointLight2D.new()
var weather := ShaderMaterial.new()
var pressure := ShaderMaterial.new()
var sting := AudioStreamPlayer.new()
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
var seconds_here := 0.0
var clues := preload("res://story/forest/trail_clues.gd").new()
var visions := preload("res://story/forest/forest_visions.gd").new()
var target: StringName = &""


func _ready() -> void:
	var snapshot := Save.arrival_snapshot(get_tree(), Save.TRAIL)
	sanity = snapshot.get("sanity", 60)
	attitude = snapshot.get("ernie_first_call_attitude", "")
	flask_drank = snapshot.get("flask_drank", false)
	checkpoint_sanity = sanity
	var manual := Manual.take(self, Save.TRAIL)
	_add_background()
	add_child(preload("res://story/forest/forest_weather.gd").new())
	add_child(clues)
	dialogue.line_started.connect(clues.on_line)
	_add_terrain()
	_add_weather()
	_add_ui()
	add_child(stones)
	stones.setup(player, patrol, overlay)
	_add_lighting()
	add_child(cue)
	cue.z_index = -1
	_place_player(checkpoint_position)
	player.set_controls_enabled(false)
	_fit_camera()
	get_viewport().size_changed.connect(_fit_camera)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = Layout.SIZE.x
	camera.limit_bottom = Layout.SIZE.y
	camera.reset_smoothing()
	if not manual.is_empty():
		Manual.place(player, manual)
		_restore_trail(manual.get("progress", {}).get("patrol", {}))
		stones.restore(manual.get("progress", {}).get("stones", {}))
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
	if manual.is_empty():
		await _say(Lines.thoughts(Lines.PATH_LINES))
	_set_busy(false)


func _fit_camera() -> void:
	var size := get_viewport_rect().size
	camera.zoom = Vector2.ONE * maxf(size.x / 1080.0, size.y / float(Layout.SIZE.y))


func _restore_trail(saved_patrol: Dictionary) -> void:
	# Older saves allowed walking over the hull and the base of the sign.
	var half_size: Vector2 = (feet.shape as RectangleShape2D).size * player.scale * 0.5
	var footprint := Rect2(feet.global_position - half_size, half_size * 2.0)
	for block: Rect2 in Layout.WRECK_FOOTPRINTS + Layout.PROPS:
		if footprint.intersects(block):
			_place_player(checkpoint_position)
			camera.reset_smoothing()
			break
	if phase == Phase.HIDE:
		var route := PackedVector2Array(Layout.WRECK_SEARCH if saved_patrol.get("looping", false) else Layout.APPROACH)
		if saved_patrol.get("route", PackedVector2Array()) != route:
			patrol.begin_patrol(PackedVector2Array(Layout.APPROACH), 0, Vector2.DOWN, false)
			return
	patrol.restore_patrol(saved_patrol)


func capture_manual_progress() -> Dictionary:
	return {"patrol": patrol.capture_patrol(), "stones": stones.snapshot()}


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

	if phase == Phase.HIDE and not patrol.active:
		patrol.begin_patrol(PackedVector2Array(Layout.WRECK_SEARCH), 0, Vector2.LEFT)
	if phase != Phase.TRAIL and patrol.tick(feet.global_position, flashlight, player.get_real_velocity(), delta):
		_recover(false)


func _process(delta: float) -> void:
	weather.set_shader_parameter("seconds", seconds_here)
	hint_timer = maxf(0.0, hint_timer - delta)
	panel_hint.visible = not busy and hint_timer > 0.0 and target != &"door"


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
	if phase != Phase.HIDE and not darkness_hint_shown and darkness_streak >= 2.0:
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
	_show_hint("Он видит свет и слышит бег. Скройтесь за деревом или отвлеките его камнем.", 7.0)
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
	stones.reset()
	patrol.stop_patrol()
	patrol.hide()
	_update_ui()
	var pan := create_tween().set_trans(Tween.TRANS_SINE)
	# Pan the camera node so its limits still apply at the bottom of the ravine.
	var origin := camera.position
	pan.tween_property(camera, "position", origin + Vector2(119, 111) / player.scale, 1.15)
	pan.tween_interval(0.28)
	pan.tween_property(camera, "position", origin, 0.7)
	await pan.finished
	await _say(Lines.thoughts(Lines.EDGE))
	_begin_hide()


func _begin_hide() -> void:
	patrol.begin_patrol(PackedVector2Array(Layout.APPROACH), 0, Vector2.DOWN, false)
	_show_hint("С погашенным фонарём спуститесь к двери самолёта.", 6.0)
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
	stones.reset()
	patrol.reset_detection()
	patrol.stop_patrol()
	patrol.hide()
	if phase == Phase.PATROL:
		patrol.begin_patrol(PackedVector2Array(Layout.PATROL), 2, Vector2.LEFT)
	await overlay.fade_to(0.0, 0.60)
	if collapsed:
		await _say(Lines.thoughts(["Сколько я тут пролежал?.. Надо включить фонарь."]))
	if phase == Phase.HIDE:
		if not collapsed:
			await _say(Lines.thoughts(["В следующий раз погашу фонарь и обойду его подальше."]))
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
			items = ["Закрыто. Конечно."] if seen else ["«Тропа к оврагу закрыта». Последнее слово кто-то пытался соскоблить."]
		&"log":
			items = ["Морские ракушки. Посреди леса."] if seen else ["На стволе морские ракушки. А до моря две мили."]
			if sanity < 70 and not seen:
				items.append("Одна только что открылась… Или показалось?")
		&"stump":
			items = ["Кости указывают на восток."] if seen else ["Огарки свечей и рыбьи кости. Все хребты выложены в ряд, хвостами к морю."]
			if sanity < 70 and not seen:
				items.append("Клянусь, один из хвостов дёрнулся.")
		&"sigil":
			items = ["Старше крушения?"] if seen else ["Спираль как на дубе. Только здесь края давно заросли корой."]
			if sanity < 70 and not seen:
				items.append("Кажется, она вращается…")
	if not _flashlight_is_on() and not _close_enough(INSPECTABLES[id], 30.0):
		items = ["Отсюда не разглядеть. Надо подойти или включить фонарь."]
		seen = true

	_set_busy(true)
	clues.inspecting = id
	await _say(Lines.thoughts(items))
	clues.clear_inspection()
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
	var amount := 0.0 if sanity >= 70 else (.28 if sanity > 33 else (.61 if sanity > 14 else .98))
	pressure.set_shader_parameter("strain", amount)


func _show_hint(message: String, duration: float = 4.5) -> void:
	if phase == Phase.HIDE:
		# Leave the hatch at the lower right visible throughout the reveal.
		panel_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		panel_hint.offset_left = 20
		panel_hint.offset_right = 435
		panel_hint.offset_top = -115
		panel_hint.offset_bottom = -59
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
	if next != target:
		target = next
		cue.visible = target != &""
		if cue.visible:
			cue.configure(Layout.DOOR_RECT if target == &"door" else INSPECTABLES[target], 4.0)
			if target == &"stump":
				cue.border = Transform2D(0, Layout.STUMP_ORIGIN) * PackedVector2Array(Layout.STUMP_OUTLINE)
	cue.clear_player(feet.global_position)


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
		objective = "Укройтесь в обломках самолёта"
		if target == &"door":
			objective = "E — укрыться в фюзеляже"
	if overlay.hint.text != objective:
		overlay.hint.text = objective


func _update_lighting(flashlight: bool) -> void:
	glimmer.visible = not flashlight
	player.lantern_light.visible = meter.level != 1 or fmod(seconds_here, 8.7) < 8.39
	marker.visible = phase == Phase.HIDE
	marker.energy = 0.6 + (sin(seconds_here * 5.6) + 1.0) * 0.28


func _add_ui() -> void:
	add_child(overlay)
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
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
	var art := Art.new()
	art.z_index = -3
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(art)
	add_child(visions)
	visions.attach(art, patrol)


func _add_terrain() -> void:
	var terrain := StaticBody2D.new()
	terrain.collision_layer = 3
	add_child(terrain)
	var blocks: Array = Layout.BOUNDARIES + Layout.TREE_BLOCKS
	blocks.append_array(Layout.WRECK_FOOTPRINTS)
	blocks.append_array(Layout.PROPS)
	patrol.configure(blocks)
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
	weather.shader = Weather
	weather.set_shader_parameter("gully", true)
	var drops := ColorRect.new()
	drops.material = weather
	drops.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drops.size = Vector2(Layout.SIZE)
	drops.z_index = 3
	add_child(drops)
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
