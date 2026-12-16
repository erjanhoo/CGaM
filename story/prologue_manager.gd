extends CanvasLayer

enum Phase { PROLOGUE, REVEAL, APARTMENT, RINGING, CALL, COMPLETE }

const JoshuaController = preload("res://joshua_2d.gd")
const PhoneInteractable = preload("res://story/phone_interactable.gd")
const DialogueUI = preload("res://story/dialogue_ui.gd")
const DialogueLines = preload("res://story/opening_dialogue.gd")
const ErnieCall = preload("res://story/ernie_call.gd")
const TravelOverlay = preload("res://story/street/travel_overlay.gd")
const Cue = preload("res://story/interaction_cue.gd")
const OUTSIDE = "res://story/street/apartment_street.tscn"
const EXIT_DOOR := Rect2(-461, -272, 92, 148)
const SkipButton = preload("res://story/hold_to_skip.gd")
const Save = preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")

@export var player: JoshuaController
@export var interaction_origin: Node2D
@export var phone: PhoneInteractable
@export var opening_black_seconds: float = 2.0
@export var post_prologue_black_seconds: float = 2.0
@export var title_hold_seconds: float = 2.0
@export var title_fade_seconds: float = 1.0
@export var reveal_seconds: float = 2.65
@export var ring_delay_seconds: float = 1.25

@onready var blackout: ColorRect = $Blackout
@onready var time_card: Label = $TimeCard
@onready var dialogue: DialogueUI = $DialogueUI
@onready var skip_button: SkipButton = $SkipPrologue
@onready var door_close: AudioStreamPlayer = $DoorClose

var phase := Phase.PROLOGUE
var ernie_call := ErnieCall.new()
var ernie_first_call_attitude := ""
var ernie_first_call_completed := false
var current_objective := ""
var travel := TravelOverlay.new()
var cue := Cue.new()
var leaving_apartment := false


func _ready() -> void:
	add_child(travel)
	travel.black.color.a = 0.0
	travel.hint.hide()
	get_parent().add_child.call_deferred(cue)
	add_child(ernie_call)
	ernie_call.completed.connect(_on_call_completed)
	player.set_controls_enabled(false)
	dialogue.finished.connect(_on_dialogue_finished)
	skip_button.completed.connect(_skip_prologue)
	phone.answered.connect(_on_phone_answered)
	var root := get_tree().root
	var checkpoint: StringName = root.get_meta(Save.SESSION_META, &"")
	if root.has_meta(Save.SESSION_META):
		root.remove_meta(Save.SESSION_META)
	if checkpoint == &"":
		_start_prologue()
	else:
		_resume_apartment(checkpoint)


func _start_prologue() -> void:
	await get_tree().process_frame
	await get_tree().create_timer(opening_black_seconds, false).timeout
	if phase == Phase.PROLOGUE:
		dialogue.begin(DialogueLines.PROLOGUE)
		skip_button.show()


func _input(event: InputEvent) -> void:
	if phase == Phase.PROLOGUE and event.is_action("skip_prologue"):
		if event.is_action_pressed("skip_prologue"):
			skip_button.show()
			skip_button.start_hold(&"keyboard")
		elif event.is_action_released("skip_prologue"):
			skip_button.release_hold(&"keyboard")
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("interact"):
		return
	if phase == Phase.COMPLETE and not leaving_apartment and _near_apartment_door():
		get_viewport().set_input_as_handled()
		_leave_apartment()
	elif phase == Phase.RINGING and phone.try_answer(interaction_origin.global_position):
		get_viewport().set_input_as_handled()


func _near_apartment_door() -> bool:
	var threshold := Vector2(EXIT_DOOR.get_center().x, EXIT_DOOR.end.y)
	return interaction_origin.global_position.distance_to(threshold) <= 84.0


func _leave_apartment() -> void:
	leaving_apartment = true
	cue.hide()
	travel.hint.hide()
	player.set_controls_enabled(false)
	await travel.fade_out_at_door()
	get_tree().root.set_meta(Save.CALL_ATTITUDE_META, ernie_first_call_attitude)
	var error := get_tree().change_scene_to_file(OUTSIDE)
	if error != OK:
		get_tree().root.remove_meta(Save.CALL_ATTITUDE_META)
		push_error("Could not open the apartment street: %s" % error_string(error))
		await travel.fade_to(0.0, 0.65)
		player.set_controls_enabled(true)
		leaving_apartment = false
		travel.hint.show()


func _process(_delta: float) -> void:
	if not cue.is_inside_tree():
		return
	cue.visible = ((phase == Phase.RINGING and phone.can_answer(interaction_origin.global_position))
		or (phase == Phase.COMPLETE and not leaving_apartment and _near_apartment_door()))


func _on_dialogue_finished() -> void:
	if phase == Phase.PROLOGUE:
		_reveal_apartment()


func _skip_prologue() -> void:
	if phase != Phase.PROLOGUE:
		return

	dialogue.cancel()
	_reveal_apartment(true)


func _reveal_apartment(skipped := false) -> void:
	phase = Phase.REVEAL
	skip_button.hide()
	door_close.play()
	await get_tree().create_timer(0.3 if skipped else post_prologue_black_seconds, false).timeout

	var title := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var card_fade := 0.35 if skipped else title_fade_seconds
	title.tween_property(time_card, "modulate:a", 1.0, card_fade)
	title.tween_interval(0.9 if skipped else title_hold_seconds)
	title.tween_property(time_card, "modulate:a", 0.0, card_fade)
	await title.finished
	time_card.hide()

	await _fade_into_apartment(0.75 if skipped else reveal_seconds)
	_begin_apartment(true)


func _resume_apartment(checkpoint: StringName) -> void:
	phase = Phase.REVEAL
	var manual := Manual.take(get_parent(), checkpoint)
	if not manual.is_empty():
		Manual.place(player, manual)
		$"../JoshuaRoom".restore_walkable_position()
	await _fade_into_apartment(0.55)
	if checkpoint == Save.AFTER_CALL:
		var snapshot := Save.latest_snapshot()
		ernie_first_call_attitude = snapshot.get("ernie_first_call_attitude", "")
		_show_forest_objective()
	else:
		_begin_apartment(false)


func _fade_into_apartment(seconds: float) -> void:
	Soundscape.apartment_revealed()
	var reveal := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	reveal.tween_property(blackout, "modulate:a", 0.0, seconds)
	await reveal.finished
	blackout.hide()
	player.set_controls_enabled(true)


func _begin_apartment(save_progress: bool) -> void:
	CaseJournal.record(&"home")
	phase = Phase.APARTMENT
	if save_progress:
		_save_checkpoint(Save.APARTMENT)
	_ring_after_delay()


func _save_checkpoint(stage: StringName) -> void:
	var error := Save.save_checkpoint(stage, ernie_first_call_attitude)
	if error != OK:
		push_warning("Checkpoint could not be saved: %s" % error_string(error))


func _ring_after_delay() -> void:
	await get_tree().create_timer(ring_delay_seconds, false).timeout
	phase = Phase.RINGING
	phone.start_ringing()
	cue.configure(Rect2(phone.position + Vector2(-16, -16), Vector2(32, 32)), 3.0)
	travel.hint.text = "Ответьте на звонок"
	travel.hint.show()


func _on_phone_answered() -> void:
	phase = Phase.CALL
	cue.hide()
	travel.hint.hide()
	player.set_controls_enabled(false)
	ernie_call.begin(dialogue)


func _on_call_completed(attitude: String) -> void:
	ernie_first_call_attitude = attitude
	_show_forest_objective()
	player.set_controls_enabled(true)
	_save_checkpoint(Save.AFTER_CALL)


func _show_forest_objective() -> void:
	CaseJournal.record(&"home")
	CaseJournal.record(&"call")
	ernie_first_call_completed = true
	current_objective = Save.FOREST_OBJECTIVE
	phase = Phase.COMPLETE
	cue.z_index = -1
	cue.configure(EXIT_DOOR, 3.0)
	cue.caption_at = Vector2(EXIT_DOOR.end.x + 56, EXIT_DOOR.position.y + 40)
	travel.hint.text = "Выйдите через дверь у стола"
	travel.hint.show()
