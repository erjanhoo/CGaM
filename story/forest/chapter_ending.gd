extends Control

const Save = preload("res://story/checkpoint_store.gd")
const Lines = preload("res://story/forest/dawn_lines.gd")
const Art = preload("res://story/forest/ending_car_art.gd")
const Overlay = preload("res://story/street/travel_overlay.gd")
const Door = preload("res://assets/audio/door_close_placeholder.wav")
const Rain = preload("res://assets/audio/apartment_rain.wav")
const MENU := "res://menu/MainMenu.tscn"
const STATE := &"chapter_ending_state"

@onready var dialogue = $Dialogue/DialogueUI
var overlay := Overlay.new()
var card := Label.new()
var audio := AudioStreamPlayer.new()
var can_return := false
var returning := false


func _ready() -> void:
	var state: Dictionary = get_tree().root.get_meta(STATE, Save.latest_snapshot())
	if get_tree().root.has_meta(STATE):
		get_tree().root.remove_meta(STATE)
	_add_illustration()
	add_child(overlay)
	overlay.hint.hide()
	overlay.black.color = Color("#101820")
	_add_card()
	add_child(audio)
	audio.stream = Door
	audio.bus = &"SFX"
	audio.volume_db = -14.0
	audio.play()
	await get_tree().create_timer(0.85, false).timeout

	audio.stream = Rain
	audio.volume_db = -31.0
	audio.finished.connect(audio.play)
	audio.play()
	await overlay.fade_to(0.0, 1.2)
	dialogue.begin(Lines.WHALE, true, true)
	await dialogue.finished
	CaseJournal.record(&"memory")
	await overlay.fade_to(1.0, 0.45)
	audio.stop()
	await get_tree().create_timer(2.0, false).timeout

	await _show_card("ПСИХИАТРИЧЕСКАЯ БОЛЬНИЦА
АМБРОУЗА", 3.0)
	await _show_card("КОНЕЦ ПЕРВОЙ ГЛАВЫ", 3.0)
	if Save.latest() != Save.COMPLETE:
		var error := Save.save_checkpoint(Save.COMPLETE, state.get("attitude", state.get("ernie_first_call_attitude", "")),
			state.get("sanity", 50), state.get("flask_drank", false))
		if error != OK:
			push_warning("Could not save chapter completion: " + error_string(error))
	can_return = true
	await _show_card("БЕЗУМИЕ

Team ASTRA

E  ·  Глава II     Esc  ·  Главное меню", 7.0)
	if not returning:
		_return_to_menu()


func _unhandled_input(event: InputEvent) -> void:
	if not can_return or returning:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_leave_credits(Save.VESSEL_SCENE)
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_return_to_menu()


func _return_to_menu() -> void:
	_leave_credits(MENU)


func _leave_credits(destination: String) -> void:
	returning = true
	var error := get_tree().change_scene_to_file(destination)
	if error != OK:
		returning = false
		push_warning("Could not leave the credits: " + error_string(error))


func _show_card(caption: String, hold_seconds: float) -> void:
	card.text = caption
	var cue := create_tween().set_trans(Tween.TRANS_SINE)
	cue.tween_property(card, "modulate:a", 1.0, 0.65)
	cue.tween_interval(hold_seconds)
	cue.tween_property(card, "modulate:a", 0.0, 0.65)
	await cue.finished


func _add_card() -> void:
	card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_font_override("font", Overlay.SCENE_FONT)
	card.add_theme_font_size_override("font_size", 32)
	card.add_theme_color_override("font_color", Color("#e4e4dc"))
	card.modulate.a = 0.0
	overlay.add_child(card)
	card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.offset_left = 32
	card.offset_right = -32


func _add_illustration() -> void:
	var letterbox := ColorRect.new()
	letterbox.color = Color("#101820")
	letterbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(letterbox)
	letterbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(384, 216)
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(viewport)
	viewport.add_child(Art.new())
	var picture := TextureRect.new()
	picture.texture = viewport.get_texture()
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(picture)
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
