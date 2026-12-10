extends Node2D

const Save = preload("res://story/checkpoint_store.gd")
const Layout = preload("res://story/vessel/vessel_layout.gd")
const Lines = preload("res://story/vessel/vessel_lines.gd")
const Art = preload("res://story/vessel/vessel_art.gd")
const EndIllustration = preload("res://story/vessel/vessel_finale.gd")
const Actions = preload("res://story/vessel/vessel_actions.gd")
const Threats = preload("res://story/vessel/vessel_threats.gd")
const Overlay = preload("res://story/street/travel_overlay.gd")
const Cue = preload("res://story/interaction_cue.gd")
const Meter = preload("res://story/forest/sanity_meter.gd")
const UI = preload("res://menu/interface_style.gd")
const Room = preload("res://joshua_room.gd")
const Glow = preload("res://assets/lighting/lantern_light.png")
const HELEN = preload("res://story/characters/helen.tscn")
const ERNIE = preload("res://story/characters/ernie.tscn")
const Brandt = preload("res://story/vessel/brandt.gd")
const MARINA = preload("res://story/characters/marina.tscn")
const LILITH = preload("res://story/characters/lilith.tscn")
const CRIMSON = preload("res://story/vessel/crimson_coat.gdshader")
const DeskPhone = preload("res://story/phone_interactable.tscn")
const HUM = preload("res://assets/audio/hospital_room_tone.wav")
const CHIME = preload("res://assets/audio/reconstruction_chime.wav")
const RANGE := 58.0

@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var dialogue = $Dialogue/DialogueUI

var stage: StringName
var map: Dictionary
var spots: Dictionary
var state: Dictionary
var local: Dictionary = {}
var sanity := 70
var entry_sanity := 70
var attitude := ""
var flask_drank := false
var busy := true
var target := &""
var hold_time := 0.0
var holding := &""
var hold_origin := Vector2.ZERO
var objective := ""
var gates: Dictionary = {}
var actors: Dictionary = {}
var actions := Actions.new()
var threats := Threats.new()
var overlay := Overlay.new()
var meter: Meter
var cue := Cue.new()
var art: Art
var grade: CanvasModulate
var hold_bar: ProgressBar
var phone: Node2D


func _ready() -> void:
	var saved := Save.latest_snapshot()
	var arrival: Dictionary = get_tree().root.get_meta(Save.CHAPTER_ARRIVAL_META, {})
	var previous: StringName = arrival.get("stage", saved.stage)
	stage = previous if previous in Save.VESSEL_STAGES else Save.VESSEL_APARTMENT
	if previous in Save.VESSEL_STAGES:
		var entered := Save.arrival_snapshot(get_tree(), stage)
		if not entered.is_empty():
			saved = entered
		sanity = int(saved.get("sanity", 70))
	var snapshot: Variant = saved.get("vessel", {})
	state = Save.vessel_progress(stage, snapshot if previous in Save.VESSEL_STAGES else {})
	if stage in [Save.VESSEL_HYDRO, Save.VESSEL_CANNERY, Save.VESSEL_PIER, Save.VESSEL_EBB] and sanity == 0:
		sanity = 30
	attitude = saved.get("ernie_first_call_attitude", "")
	flask_drank = saved.get("flask_drank", false)
	entry_sanity = sanity
	CaseJournal.restore_checkpoint(stage)
	add_child(overlay)
	add_child(cue)
	set_busy(true)
	if stage == Save.VESSEL_COMPLETE:
		show_end()
		return
	if previous not in Save.VESSEL_STAGES:
		Save.save_checkpoint(stage, attitude, sanity, flask_drank, state)
	map = Layout.MAPS[stage]
	spots = map.spots
	actions.world = self
	_build()
	_setup_hud()
	threats.setup(self)
	if stage == Save.VESSEL_APARTMENT and not state.has(&"recap_seen"):
		await _card("ГЛАВА II\nСОСУД", 1.8)
		for recap: String in Lines.RECAP:
			await _card(recap, 2.3, 24)
		state[&"recap_seen"] = true
		Save.save_checkpoint(stage, attitude, sanity, flask_drank, state)
	await _card(map.title, 1.05, 29)
	await overlay.fade_to(0.0, 0.95)
	await actions.start()
	set_busy(false)


func _physics_process(delta: float) -> void:
	if busy or spots.is_empty():
		return
	if threats.tick(delta):
		return
	var next := _nearest()
	if next != target:
		target = next
		cue.visible = target != &""
		if cue.visible:
			var center: Vector2 = spots[target]
			var npc := actors.has(target)
			var bounds := Rect2(center - Vector2(22, 32), Vector2(44, 45))
			if npc:
				bounds = Rect2(center - Vector2(25, 67), Vector2(50, 70))
			if map.has("cue_bounds"):
				bounds = map.cue_bounds.get(target, bounds)
			cue.configure(bounds, 4.0)
	var duration := hold_duration(target)
	var caption := "Удерживайте E" if duration > 0.0 and actions.hold_allowed(target) else Cue.CAPTION
	if caption != cue.text_value:
		cue.text_value = caption
		cue.queue_redraw()
	if holding != &"" and holding == target and Input.is_action_pressed("interact") \
			and actions.hold_allowed(target) and feet.global_position.distance_to(hold_origin) < 9.0:
		hold_time += delta
		hold_bar.value = hold_time / duration
		hold_bar.show()
		if hold_time >= duration:
			_consume(target)
	elif holding != &"":
		_cancel_hold()


func _unhandled_input(event: InputEvent) -> void:
	if stage == Save.VESSEL_COMPLETE and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_return_to_menu()
		return
	if busy or not event.is_action_pressed("interact") or event.is_echo():
		return
	var id := _nearest()
	if id == &"":
		return
	get_viewport().set_input_as_handled()
	if hold_duration(id) > 0.0 and actions.hold_allowed(id):
		holding = id
		hold_origin = feet.global_position
	else:
		_consume(id)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_cancel_hold()


func hold_duration(id: StringName) -> float:
	match id:
		&"drain": return 2.0
		&"seal": return 1.5
		_: return 0.0


func _nearest() -> StringName:
	var best := RANGE * RANGE
	var result := &""
	for key: StringName in spots:
		if not actions.available(key):
			continue
		var point: Vector2 = spots[key]
		var distance := feet.global_position.distance_squared_to(point)
		if distance < best:
			best = distance
			result = key
	return result


func _consume(id: StringName) -> void:
	set_busy(true)
	var transferring: bool = await actions.perform(id)
	if not transferring:
		actions.refresh()
		set_busy(false)


func set_busy(value: bool) -> void:
	busy = value
	player.set_controls_enabled(not value)
	# Flush the last nearby object so its prompt is rebuilt after any cutscene.
	target = &""
	cue.hide()
	_cancel_hold()


func _cancel_hold() -> void:
	holding = &""
	if hold_bar != null:
		hold_bar.hide()
	hold_time = 0.0


func mark(id: StringName) -> void:
	local[id] = true
	art.queue_redraw()


func change_sanity(change: int, ceiling := 100) -> void:
	sanity = clampi(sanity + change, 0, ceiling)
	meter.display_sanity(sanity)


func update_objective(text_value: String) -> void:
	objective = text_value
	overlay.hint.text = text_value


func say(key: String) -> void:
	await speak(Lines.BLOCKS[key])


func think(text_value: String) -> void:
	await speak(Lines.thoughts(text_value))


func speak(lines: Array) -> void:
	dialogue.begin(lines, true, true)
	await dialogue.finished


func choose(options: Array) -> int:
	dialogue.choose(options)
	return await dialogue.choice_selected


func go(next: StringName, next_sanity := -1) -> bool:
	await overlay.fade_to(1.0, 0.9)
	await get_tree().create_timer(0.36, false).timeout
	var starting := sanity if next_sanity < 0 else next_sanity
	var error := Save.enter_checkpoint(get_tree(), next, attitude, starting, flask_drank, state)
	if error != OK:
		await overlay.fade_to(0.0, 0.5)
		push_warning("Failed to open the Chapter 2 scene: " + error_string(error))
	return error == OK


func caught(message: String) -> void:
	set_busy(true)
	await think(message)
	var safe_sanity := maxi(entry_sanity, 40) if stage == Save.VESSEL_HYDRO else maxi(entry_sanity, 25)
	if not await go(stage, safe_sanity):
		set_busy(false)


func show_end() -> void:
	player.hide()
	overlay.hint.hide()
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 20)
	center.add_child(content)
	var title := UI.label("КОНЕЦ ГЛАВЫ II", 36, UI.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var chapter := UI.label("СОСУД", 25, Color("#e8d6bb"))
	chapter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(chapter)
	var credit := UI.label("Team ASTRA", 18, UI.MUTED)
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(credit)
	var menu := Button.new()
	menu.text = "Главное меню"
	UI.button(menu, 20)
	content.add_child(menu)
	menu.pressed.connect(_return_to_menu)
	menu.grab_focus()


func play_epilogue() -> void:
	await overlay.fade_to(1.0, 1.25)
	overlay.hint.hide()
	meter.hide()
	var layer := CanvasLayer.new()
	layer.layer = 8
	add_child(layer)
	var still := EndIllustration.new()
	layer.add_child(still)
	still.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	still.mouse_filter = Control.MOUSE_FILTER_IGNORE
	await get_tree().create_timer(0.45, false).timeout
	await overlay.fade_to(0.0, 1.25)
	await say("C2-15")
	await overlay.fade_to(1.0, 0.7)
	layer.queue_free()
	await _card("НИЗКАЯ ВОДА · 1 НОЯБРЯ · 03:12\n25 ЧАСОВ", 2.7, 28)


func _return_to_menu() -> void:
	get_tree().change_scene_to_file("res://menu/MainMenu.tscn")


func _card(message: String, seconds: float, font_size := 33) -> void:
	var card := UI.label(message, font_size, Color("#eadfc9"))
	card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(card)
	card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.offset_left = 88.0
	card.offset_right = -88.0
	card.modulate.a = 0.0
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(card, "modulate:a", 1.0, 0.41)
	tween.tween_interval(seconds)
	tween.tween_property(card, "modulate:a", 0.0, 0.46)
	await tween.finished
	card.queue_free()


func _setup_hud() -> void:
	meter = Meter.new()
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
	meter.display_sanity(sanity)
	hold_bar = ProgressBar.new()
	overlay.add_child(hold_bar)
	overlay.move_child(hold_bar, overlay.black.get_index())
	hold_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hold_bar.offset_left = -96
	hold_bar.offset_right = 96
	hold_bar.offset_top = -66
	hold_bar.offset_bottom = -54
	hold_bar.max_value = 1.0
	hold_bar.show_percentage = false
	hold_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_bar.add_theme_stylebox_override("background", UI.frame(Color("#171419"), UI.GOLD, 2.0))
	hold_bar.add_theme_stylebox_override("fill", UI.frame(UI.GOLD, UI.GOLD, 2.0))
	hold_bar.hide()


func _build() -> void:
	grade = CanvasModulate.new()
	grade.color = Color("#829391")
	add_child(grade)
	if stage == Save.VESSEL_APARTMENT:
		var room := Room.new()
		room.position = Vector2(480, 320)
		add_child(room)
		room.z_index = -2
		_light(Vector2(272, 150), 255.0, Color("#d7b181"), 0.6)
	var size: Vector2 = map.size
	art = Art.new()
	art.stage = stage
	art.map = map
	art.local = local
	art.flags = state
	art.z_index = -1
	add_child(art)
	_solid(Rect2(-42, -42, size.x + 84, 62))
	_solid(Rect2(-42, size.y - 20, size.x + 84, 62))
	_solid(Rect2(-42, 0, 64, size.y))
	_solid(Rect2(size.x - 22, 0, 64, size.y))
	for block: Rect2 in map.get("blocks", []):
		_solid(block)
	for pool: Vector3 in map.get("pools", []):
		_light(Vector2(pool.x, pool.y), pool.z * 2.2, Color("#b7c4ad"), 0.6)
	var speed: float = map.get("speed", 1.0)
	player.walk_speed *= speed
	player.run_speed *= speed
	player.collision_mask = 3
	player.position = Vector2(map.spawn) - feet.position * player.scale
	player.facing = "right"
	var camera: Camera2D = $Joshua/Camera2D
	camera.zoom = Vector2(1.34, 1.34)
	camera.limit_left = -42
	camera.limit_top = -42
	camera.limit_right = int(size.x) + 42
	camera.limit_bottom = int(size.y) + 42
	camera.reset_smoothing()
	match stage:
		Save.VESSEL_APARTMENT:
			phone = DeskPhone.instantiate()
			phone.position = Vector2(315, 135)
			add_child(phone)
		Save.VESSEL_ASYLUM:
			gates[&"wing"] = _solid(Rect2(527, 277, 25, 101))
			gates[&"ward"] = _solid(Rect2(1044, 277, 28, 103))
			var nurse := Brandt.new()
			nurse.position = spots[&"nurse"]
			add_child(nurse)
			actors[&"nurse"] = nurse
			_solid(Rect2(nurse.position - Vector2(13, 4), Vector2(26, 12)))
			var helen := actor(HELEN, spots[&"helen"], &"helen")
			helen.play_story_pose(&"trace_up")
		Save.VESSEL_HELEN:
			actor(HELEN, spots[&"helen_bone"], &"helen_bone")
		Save.VESSEL_PARK:
			actor(ERNIE, spots[&"ernie"], &"ernie")
			_light(Vector2(442, 283), 318, Color("#ffe2a6"), 0.65)
		Save.VESSEL_HYDRO:
			var vision := crimson_lilith(spots[&"tub"] + Vector2(0, 23))
			actors[&"vision"] = vision
			vision.hide()
		Save.VESSEL_CANNERY:
			var hum := AudioStreamPlayer2D.new()
			hum.stream = HUM
			hum.volume_db = -23.0
			hum.position = spots[&"seal"]
			hum.max_distance = 615.0
			hum.bus = &"World"
			hum.finished.connect(hum.play)
			add_child(hum)
			hum.play()
		Save.VESSEL_BRINE:
			var marina := actor(MARINA, Vector2(445, 288))
			marina.modulate = Color("#a7c6c5d7")
			marina.play_story_pose(&"float_down")
			actors[&"marina"] = marina
			_light(Vector2(445, 260), 272, Color("#a1dee3"), 0.68)


func _solid(rect: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collider.shape = shape
	body.position = rect.get_center()
	body.add_child(collider)
	add_child(body)
	return body


func open_gate(id: StringName) -> void:
	mark(id)
	var gate: StaticBody2D = gates.get(id)
	if is_instance_valid(gate):
		gate.collision_layer = 0


func _light(point: Vector2, width: float, tone: Color, energy: float) -> PointLight2D:
	var lamp := PointLight2D.new()
	lamp.position = point
	lamp.texture = Glow
	lamp.texture_scale = width / float(Glow.get_width())
	lamp.color = tone
	lamp.energy = energy
	add_child(lamp)
	return lamp


func actor(scene: PackedScene, point: Vector2, id := &"") -> Node2D:
	var npc := scene.instantiate() as Node2D
	npc.position = point
	npc.scale = Vector2(0.76, 0.76)
	if npc is AnimatedSprite2D:
		npc.offset = Vector2(0, -48)
		npc.play(&"idle_down")
	else:
		npc.collision_layer = 0
		npc.collision_mask = 0
	add_child(npc)
	if id != &"":
		actors[id] = npc
	return npc


func crimson_lilith(point: Vector2) -> Node2D:
	var child := actor(LILITH, point)
	var material := ShaderMaterial.new()
	material.shader = CRIMSON
	child.sprite.material = material
	return child


func play_chime() -> void:
	var chime := AudioStreamPlayer.new()
	chime.bus = &"SFX"
	chime.stream = CHIME
	chime.volume_db = -10.0
	add_child(chime)
	chime.finished.connect(chime.queue_free)
	chime.play()
