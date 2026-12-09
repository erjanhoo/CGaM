extends Node2D

const Layout = preload("res://story/forest/clearing_layout.gd")
const Art = preload("res://story/forest/clearing_art.gd")
const Lines = preload("res://story/forest/clearing_lines.gd")
const Weather = preload("res://story/forest/forest_weather.gdshader")
const Save = preload("res://story/checkpoint_store.gd")
const Cue = preload("res://story/interaction_cue.gd")
const Overlay = preload("res://story/street/travel_overlay.gd")
const Meter = preload("res://story/forest/sanity_meter.gd")
const Glow = preload("res://assets/lighting/lantern_light.png")
const Cone = preload("res://assets/lighting/flashlight_cone.png")
const Outline = preload("res://story/interaction_outline.gdshader")
const BranchSnap = preload("res://assets/audio/gully_gate_snap.wav")
const Chime = preload("res://assets/audio/reconstruction_chime.wav")
const Perception = preload("res://story/forest/perception_audio.gd")
const RAIN_VOLUME := -23.0
const REACH := 57.0
const GATE_APPROACH := Rect2(423, -31, 122, 120)

@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var ernie = $Ernie
@onready var dialogue = $Dialogue/DialogueUI
@onready var rain: AudioStreamPlayer = $Rain

var overlay := Overlay.new()
var meter := Meter.new()
var cue := Cue.new()
var mist := ColorRect.new()
var ernie_outline := ShaderMaterial.new()
var red_beacon: PointLight2D
var blue_beacon: PointLight2D
var personal: PointLight2D
var inspected: Dictionary = {}
var briefing_done := false
var flask_done := false
var flask_drank := false
var scene_reconstructed := false
var busy := true
var sanity := 70
var attitude := ""
var gate_open := false
var gate_blocker: CollisionShape2D
var background_canvas: SubViewport
var clearing_art: Art
var target: StringName = &""
var beacon_phase := 0.0
var chime := AudioStreamPlayer.new()


func _ready() -> void:
	var root := get_tree().root
	var previous := Save.latest_snapshot()
	ernie.set_patrol_paused(true)
	attitude = root.get_meta(Save.CALL_ATTITUDE_META, previous.get("ernie_first_call_attitude", ""))
	if root.has_meta(Save.CALL_ATTITUDE_META):
		root.remove_meta(Save.CALL_ATTITUDE_META)
	if previous.stage != Save.CLEARING or attitude != previous.get("ernie_first_call_attitude", ""):
		var error := Save.save_checkpoint(Save.CLEARING, attitude)
		if error != OK:
			push_warning("Could not save Hollow Oak checkpoint: " + error_string(error))
	_add_background()
	_add_lighting()
	_add_boundaries()
	_add_weather()
	add_child(overlay)
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
	meter.display_sanity(sanity)
	var hearing := Perception.new()
	add_child(hearing)
	hearing.attach(meter)
	ernie_outline.shader = Outline
	add_child(cue)

	player.position = Layout.SPAWN - feet.position * player.scale
	player.facing = "up"
	player.set_controls_enabled(false)
	var camera: Camera2D = $Joshua/Camera2D
	camera.zoom = Vector2(1.12, 1.12)
	camera.limit_left = -624
	camera.limit_top = -360
	camera.limit_right = 624
	camera.limit_bottom = 360
	camera.reset_smoothing()
	chime.stream = Chime
	chime.bus = &"SFX"
	chime.volume_db = -20.0
	add_child(chime)
	rain.volume_db = RAIN_VOLUME
	rain.finished.connect(rain.play)
	rain.play()
	_sync_objective()
	await overlay.fade_to(0.0, 0.9)
	await dialogue_line(Lines.ARRIVAL)
	_set_busy(false)


func _process(delta: float) -> void:
	beacon_phase = fposmod(beacon_phase + delta, 1.2)
	var pulse := cos(beacon_phase / 1.2 * TAU)
	red_beacon.energy = 0.12 + 0.78 * pow(maxf(pulse, 0.0), 2.0)
	blue_beacon.energy = 0.12 + 0.72 * pow(maxf(-pulse, 0.0), 2.0)
	personal.visible = not player.lantern_light.enabled
	if not busy and scene_reconstructed:
		if not gate_open and GATE_APPROACH.has_point(feet.global_position):
			_gate_conversation()
			return
		if gate_open and Layout.GATE_EXIT.has_point(feet.global_position):
			_leave_clearing()
			return
	var next: StringName = &"" if busy else _nearest()
	if next != target:
		target = next
		cue.visible = target != &""
		ernie.material = ernie_outline if target == &"ernie" else null
		if cue.visible:
			cue.show_border = target != &"ernie"
			cue.configure(_target_rect(target), 6.0)
	elif target == &"ernie":
		cue.configure(_target_rect(target), 6.0)


func _nearest() -> StringName:
	var nearest: StringName = &""
	var best := REACH * REACH
	for id: StringName in Layout.TARGETS:
		if id == &"gate" and gate_open:
			continue
		var rect := _target_rect(id)
		var offset := rect.get_center() - feet.global_position
		var point := feet.global_position.clamp(rect.position, rect.end)
		var distance := feet.global_position.distance_squared_to(point)
		if distance < best and (offset.length_squared() < 100.0 or offset.normalized().dot(_facing_vector()) > 0.12):
			nearest = id
			best = distance
	return nearest


func _target_rect(id: StringName) -> Rect2:
	return ernie.get_interaction_rect() if id == &"ernie" else Layout.TARGETS[id]


func _facing_vector() -> Vector2:
	match player.facing:
		"up": return Vector2.UP
		"left": return Vector2.LEFT
		"right": return Vector2.RIGHT
		_: return Vector2.DOWN


func _unhandled_input(event: InputEvent) -> void:
	if busy or event.is_echo() or not event.is_action_pressed("interact"):
		return
	var active := _nearest()
	if active == &"":
		return
	get_viewport().set_input_as_handled()
	_interact(active)


func _interact(id: StringName) -> void:
	if id == &"gate" and scene_reconstructed:
		await _gate_conversation()
		return
	_set_busy(true)
	match id:
		&"ernie":
			await _talk_to_ernie()
		&"gate":
			await dialogue_line(Lines.thoughts(["Рано. Я ещё не закончил здесь."]))
		&"sedan":
			await dialogue_line(Lines.thoughts(["Бутылка под сиденьем. Подождёт."]))
		&"cruiser":
			await dialogue_line(Lines.thoughts(["Рация включена. Одни помехи. Никто их не вызывает."]))
		&"tape":
			await dialogue_line(Lines.thoughts(["Эрни сам натянул ленту. Как всегда, криво."]))
		_:
			if not briefing_done:
				await dialogue_line(Lines.thoughts(["Сначала Эрни. Это его место преступления."]))
			else:
				await _inspect_clue(id)
	_set_busy(false)


func _talk_to_ernie() -> void:
	ernie.face_toward(player.global_position)
	if _can_offer_flask():
		await _offer_flask()
		return
	if briefing_done:
		var reply := "Овраг, говоришь? Джош, давай без геройства." if scene_reconstructed else "Не на меня смотри, Джош. На них."
		await dialogue_line([["Эрни", reply]])
		return
	var opening := [["Эрни", Lines.greeting(attitude)], ["Джошуа", "Сам не был уверен."]]
	await dialogue_line(opening + Lines.BRIEFING)
	dialogue.choose(Lines.BRIEF_OPTIONS)
	var selected: int = await dialogue.choice_selected
	await dialogue_line([["Эрни", Lines.BRIEF_REPLIES[selected]]] + Lines.BRIEF_WRAP)
	briefing_done = true
	CaseJournal.record(&"briefing")
	_sync_objective()


func _can_offer_flask() -> bool:
	return briefing_done and not flask_done and not scene_reconstructed and inspected.size() < Lines.CLUES.size() \
		and (inspected.has(&"knot") or inspected.has(&"scales") or inspected.has(&"sigil"))


func _offer_flask() -> void:
	await dialogue_line(Lines.FLASK_OFFER)
	dialogue.choose(Lines.FLASK_OPTIONS)
	var choice: int = await dialogue.choice_selected
	if choice == 2:
		await dialogue_line(Lines.FLASK_REPLY)
		dialogue.choose(Lines.FLASK_OPTIONS.slice(0, 2))
		choice = await dialogue.choice_selected
	flask_done = true
	flask_drank = choice == 0
	await dialogue_line(Lines.FLASK_DRINK if flask_drank else Lines.FLASK_REFUSE)
	_change_sanity(10 if flask_drank else 5)
	_sync_objective()


func _inspect_clue(id: StringName) -> void:
	var clue: Dictionary = Lines.CLUES[id]
	if inspected.has(id):
		await dialogue_line(Lines.thoughts([clue.repeat]))
		return

	var inspection: Array = Lines.thoughts(clue.lines)
	if meter.level < 3 and clue.has("shaken"):
		inspection.append(["Джошуа", clue.shaken, Lines.THOUGHT])
	if id == &"sigil":
		_flash_oak_memory()
		inspection.append_array(Lines.OAK_REACTION)
	await dialogue_line(inspection)
	if id == &"sigil":
		dialogue.choose(Lines.OAK_OPTIONS)
		var selected: int = await dialogue.choice_selected
		await dialogue_line([Lines.OAK_REPLIES[selected]])

	var had_offer := _can_offer_flask()
	inspected[id] = true
	CaseJournal.record(id)
	_change_sanity(clue.sanity)
	if not had_offer and _can_offer_flask():
		await dialogue_line([["Эрни", "Джош. Подойди на секунду."]])
	_sync_objective()
	if inspected.size() == Lines.CLUES.size():
		await _reconstruct()


func _reconstruct() -> void:
	var fade_in := create_tween().set_parallel()
	fade_in.tween_property(mist, "color:a", 0.24, 0.9)
	fade_in.tween_property(rain, "volume_db", RAIN_VOLUME - 10.0, 0.9)
	await fade_in.finished
	dialogue.line_started.connect(chime.play)
	await dialogue_line(Lines.thoughts(Lines.RECONSTRUCTION))
	dialogue.line_started.disconnect(chime.play)
	var fade_out := create_tween().set_parallel()
	fade_out.tween_property(mist, "color:a", 0.0, 0.65)
	fade_out.tween_property(rain, "volume_db", RAIN_VOLUME, 0.65)
	await fade_out.finished
	scene_reconstructed = true
	CaseJournal.record(&"reconstruction")
	_change_sanity(10)
	_sync_objective()


func _gate_conversation() -> void:
	_set_busy(true)
	ernie.face_toward(player.global_position)
	await dialogue_line(Lines.GATE_WARNING)
	dialogue.choose(Lines.GATE_OPTIONS)
	var choice: int = await dialogue.choice_selected
	await dialogue_line(Lines.GATE_REPLIES[choice] + Lines.GATE_WRAP)
	gate_open = true
	gate_blocker.set_deferred("disabled", true)
	clearing_art.gate_open = true
	background_canvas.render_target_update_mode = SubViewport.UPDATE_ONCE

	var snap := AudioStreamPlayer2D.new()
	snap.stream = BranchSnap
	snap.bus = &"SFX"
	snap.position = Layout.GATE
	snap.volume_db = -11.0
	add_child(snap)
	snap.finished.connect(snap.queue_free)
	snap.play()
	_sync_objective()
	_set_busy(false)


func _leave_clearing() -> void:
	_set_busy(true)
	await overlay.fade_to(1.0, 0.5)
	var error := Save.enter_checkpoint(get_tree(), Save.TRAIL, attitude, sanity, flask_drank)
	if error != OK:
		push_error("Could not enter the gully trail: " + error_string(error))
		player.position.x = Layout.GATE_BLOCK.position.x - 35.0 - feet.position.x * player.scale.x
		await overlay.fade_to(0.0, 0.4)
		_set_busy(false)


func _flash_oak_memory() -> void:
	mist.color.a = 0.34
	create_tween().tween_property(mist, "color:a", 0.0, 0.55)


func dialogue_line(lines: Array) -> void:
	dialogue.begin(lines, true, true)
	await dialogue.finished


func _set_busy(value: bool) -> void:
	busy = value
	player.set_controls_enabled(not busy)
	ernie.set_patrol_paused(busy)


func _change_sanity(change: int) -> void:
	sanity = clampi(sanity + change, 0, 100)
	meter.display_sanity(sanity)


func _sync_objective() -> void:
	if gate_open:
		overlay.hint.text = "Пройдите через ворота"
	elif scene_reconstructed:
		overlay.hint.text = "Идите по следам на восток"
	elif briefing_done:
		overlay.hint.text = "Осмотрите место преступления (%d/5)" % inspected.size()
		if _can_offer_flask():
			overlay.hint.text += "\nЭрни зовёт вас"
	else:
		overlay.hint.text = "Поговорите с Эрни"


func _add_background() -> void:
	background_canvas = SubViewport.new()
	background_canvas.size = Layout.SIZE / 2
	background_canvas.disable_3d = true
	background_canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(background_canvas)
	clearing_art = Art.new()
	clearing_art.position = Vector2(background_canvas.size) * 0.5
	clearing_art.scale = Vector2(0.5, 0.5)
	background_canvas.add_child(clearing_art)
	var background := Sprite2D.new()
	background.texture = background_canvas.get_texture()
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.scale = Vector2(2, 2)
	background.z_index = -3
	add_child(background)


func _add_lighting() -> void:
	var headlight := Layout.CRUISER + Vector2(65, 3)
	_light(self, headlight + Vector2(0, -14), Cone, 3.7, 0.84, Color("#e3ddc7")).rotation = -0.13
	_light(self, headlight + Vector2(0, 15), Cone, 4.1, 0.92, Color("#ebddc3")).rotation = 0.40
	_light(self, Vector2(135, -27), Glow, 2.6, 0.33, Color("#b4c5d2"))
	red_beacon = _light(self, Layout.CRUISER + Vector2(-8, -8), Glow, 1.75, 0.50, Color("#db625e"))
	blue_beacon = _light(self, Layout.CRUISER + Vector2(-8, 8), Glow, 1.75, 0.50, Color("#6b85d3"))
	personal = _light(player, Vector2(0, 30), Glow, 0.48, 0.35, Color("#cad3d3"))


func _light(parent: Node2D, at: Vector2, texture: Texture2D, radius: float, energy: float, colour: Color) -> PointLight2D:
	var light := PointLight2D.new()
	light.position = at
	light.texture = texture
	light.texture_scale = radius
	light.energy = energy
	light.color = colour
	parent.add_child(light)
	return light


func _add_boundaries() -> void:
	var solid := StaticBody2D.new()
	add_child(solid)
	for bounds: Rect2 in Layout.BLOCKS:
		_add_collision_rect(solid, bounds)
	gate_blocker = _add_collision_rect(solid, Layout.GATE_BLOCK)
	var trunk := LightOccluder2D.new()
	var polygon := OccluderPolygon2D.new()
	polygon.polygon = PackedVector2Array([Vector2(101, -166), Vector2(151, -164),
		Vector2(154, -134), Vector2(105, -139)])
	trunk.occluder = polygon
	add_child(trunk)


func _add_collision_rect(solid: StaticBody2D, bounds: Rect2) -> CollisionShape2D:
	var box := RectangleShape2D.new()
	box.size = bounds.size
	var hit := CollisionShape2D.new()
	hit.position = bounds.get_center()
	hit.shape = box
	solid.add_child(hit)
	return hit


func _add_weather() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var rain_overlay := ColorRect.new()
	rain_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material_weather := ShaderMaterial.new()
	material_weather.shader = Weather
	rain_overlay.material = material_weather
	layer.add_child(rain_overlay)
	rain_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mist.color = Color(0.68, 0.75, 0.77, 0.0)
	mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(mist)
	mist.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
