extends Node2D

const Layout = preload("res://story/forest/clearing_layout.gd")
const ClearingArt = preload("res://story/forest/clearing_art.gd")
const Lines = preload("res://story/forest/dawn_lines.gd")
const Save = preload("res://story/checkpoint_store.gd")
const Cue = preload("res://story/interaction_cue.gd")
const Overlay = preload("res://story/street/travel_overlay.gd")
const Meter = preload("res://story/forest/sanity_meter.gd")
const Outline = preload("res://story/interaction_outline.gdshader")
const Mist = preload("res://story/forest/dawn_mist.gdshader")
const Spawn := Vector2(460, 45)
const ErniePosition := Vector2(329, -82)

@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var ernie: AnimatedSprite2D = $Ernie
@onready var dialogue = $Dialogue/DialogueUI
@onready var ambience: AudioStreamPlayer = $Ambience

var overlay := Overlay.new()
var meter := Meter.new()
var cue := Cue.new()
var outline := ShaderMaterial.new()
var busy := true
var talk_done := false
var ending_choice := -1
var sanity := 50
var attitude := ""
var flask_drank := false
var target: StringName = &""


func _ready() -> void:
	var snapshot := Save.arrival_snapshot(get_tree(), Save.DAWN)
	sanity = clampi(int(snapshot.get("sanity", 25)) + 25, 0, 100)
	attitude = snapshot.get("ernie_first_call_attitude", "")
	flask_drank = snapshot.get("flask_drank", false)
	_build_clearing()
	_place_player(Spawn)
	ernie.position = ErniePosition
	ernie.play(&"idle_right")
	$ErnieBody.position = ErniePosition + Vector2(0, 31)
	$Ernie/Ember.hide()

	add_child(overlay)
	overlay.hint.text = "Поговорите с Эрни"
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
	meter.display_sanity(sanity)
	outline.shader = Outline
	add_child(cue)
	player.set_controls_enabled(false)

	var clock_card := Label.new()
	clock_card.text = "06:20"
	clock_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clock_card.add_theme_font_override("font", Overlay.SCENE_FONT)
	clock_card.add_theme_font_size_override("font_size", 42)
	clock_card.add_theme_color_override("font_color", Color("#dfded6"))
	clock_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(clock_card)
	clock_card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await get_tree().create_timer(1.2).timeout
	var fade := create_tween()
	fade.tween_property(clock_card, "modulate:a", 0.0, 0.45)
	await fade.finished
	clock_card.queue_free()
	ambience.play()
	await overlay.fade_to(0.0, 0.85)
	await _confront_ernie()


func _process(_delta: float) -> void:
	var next := &"" if busy else _nearest()
	if next == target:
		return
	target = next
	cue.visible = target != &""
	ernie.material = outline if target == &"ernie" else null
	if cue.visible:
		cue.show_border = target != &"ernie"
		cue.configure(_bounds(target), 6.0)


func _unhandled_input(event: InputEvent) -> void:
	if busy or not event.is_action_pressed("interact") or event.is_echo():
		return
	var selected := _nearest()
	if selected != &"":
		get_viewport().set_input_as_handled()
		_interact(selected)


func _confront_ernie() -> void:
	await get_tree().create_timer(0.35).timeout
	await _say(Lines.OPENING)
	dialogue.choose(Lines.OPTIONS)
	ending_choice = await dialogue.choice_selected
	var reply: Array = Lines.REPLIES[ending_choice].duplicate()
	if ending_choice == 0 and flask_drank:
		reply[1] = ["Джошуа", "Один глоток. Несколько часов назад."]
	await _say(reply + Lines.WRAP_UP)
	var thought: String = Lines.AFTERMATH[0 if ending_choice == 0 else 1]
	await _say([["Джошуа", thought, Lines.THOUGHT]] + Lines.DEPARTURE)
	talk_done = true
	CaseJournal.record(&"dawn")
	overlay.hint.text = "Поезжайте домой"
	_set_busy(false)


func _interact(id: StringName) -> void:
	_set_busy(true)
	match id:
		&"sedan":
			if talk_done:
				await _leave()
				return
		&"ernie":
			ernie.play(&"idle_left" if player.position.x < ernie.position.x else &"idle_right")
			await _say([["Эрни", "Поезжай домой, сынок."]])
		&"sigil":
			await _say([["Джошуа", "При дневном свете просто резьба. Не верь этому.", Lines.THOUGHT]])
		&"gate":
			await _say([["Джошуа", "Только не снова. Не сегодня.", Lines.THOUGHT]])
		_:
			await _say([["Джошуа", "Они всё ещё здесь. Ждут полицию штата.", Lines.THOUGHT]])
	_set_busy(false)


func _leave() -> void:
	await overlay.fade_to(1.0, 0.9)
	var tree := get_tree()
	tree.root.set_meta(&"chapter_ending_state", {
		"attitude": attitude, "sanity": sanity, "flask_drank": flask_drank,
	})
	var error := tree.change_scene_to_file(Save.ENDING_SCENE)
	if error != OK:
		tree.root.remove_meta(&"chapter_ending_state")
		push_warning("Could not open the chapter ending: " + error_string(error))
		await overlay.fade_to(0.0, 0.45)
		_set_busy(false)


func _nearest() -> StringName:
	var best := 52.0 * 52.0
	var result := &""
	for id in [&"ernie", &"sedan", &"sigil", &"gate", &"knot", &"scales"]:
		var rect := _bounds(id)
		var distance := feet.global_position.distance_squared_to(feet.global_position.clamp(rect.position, rect.end))
		if distance < best:
			best = distance
			result = id
	return result


func _bounds(id: StringName) -> Rect2:
	if id == &"ernie":
		return Rect2(ernie.position - Vector2(29, 47), Vector2(58, 85))
	return Layout.TARGETS[id]


func _say(lines: Array) -> void:
	dialogue.begin(lines, true, true)
	await dialogue.finished


func _set_busy(value: bool) -> void:
	busy = value
	player.set_controls_enabled(not value)


func _place_player(location: Vector2) -> void:
	player.position = location - feet.position * player.scale
	player.facing = "left"
	var camera: Camera2D = $Joshua/Camera2D
	camera.zoom = Vector2(1.12, 1.12)
	camera.limit_left = -624
	camera.limit_right = 624
	camera.limit_top = -360
	camera.limit_bottom = 360
	camera.reset_smoothing()


func _build_clearing() -> void:
	var canvas := SubViewport.new()
	canvas.size = Layout.SIZE / 2
	canvas.disable_3d = true
	canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(canvas)
	var art := ClearingArt.new()
	art.position = Vector2(canvas.size) / 2.0
	art.scale = Vector2(0.5, 0.5)
	art.gate_open = true
	canvas.add_child(art)
	var background := Sprite2D.new()
	background.texture = canvas.get_texture()
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.scale = Vector2(2, 2)
	background.z_index = -3
	add_child(background)

	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var haze := ColorRect.new()
	var material_mist := ShaderMaterial.new()
	material_mist.shader = Mist
	haze.material = material_mist
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(haze)
	haze.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var solid := StaticBody2D.new()
	add_child(solid)
	var terrain := Layout.BLOCKS.duplicate()
	terrain.append(Rect2(544, -14, 84, 86))
	for bounds: Rect2 in terrain:
		var shape := RectangleShape2D.new()
		shape.size = bounds.size
		var hit := CollisionShape2D.new()
		hit.shape = shape
		hit.position = bounds.get_center()
		solid.add_child(hit)
