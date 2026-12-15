extends Node2D

const Save = preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")
const Layout = preload("res://story/hospital/hospital_layout.gd")
const Lines = preload("res://story/hospital/hospital_lines.gd")
const Art = preload("res://story/hospital/hospital_art.gd")
const Overlay = preload("res://story/street/travel_overlay.gd")
const Cue = preload("res://story/interaction_cue.gd")
const Outline = preload("res://story/interaction_outline.gdshader")
const Glow = preload("res://assets/lighting/lantern_light.png")
const MENU := "res://menu/MainMenu.tscn"

const GOALS := {
	Save.HOSPITAL: [&"register", "Проверьте журнал посещений", Layout.LOBBY_SPAWN],
	Save.HOSPITAL_WARD: [&"helen", "Найдите Хелен в палате 07", Layout.WARD_SPAWN],
	Save.HOSPITAL_SPIRAL: [&"mark", "Осветите стену фонарём (F)", Layout.MARK_SPAWN],
	Save.HOSPITAL_ARCHIVE: [&"archive", "Осмотрите дверь архива", Layout.ARCHIVE_SPAWN],
	Save.HOSPITAL_DONE: [&"exit", "Вернитесь к выходу", Layout.ARCHIVE_SPAWN],
}

@onready var player = $Joshua
@onready var foot: CollisionShape2D = $Joshua/CollisionShape2D
@onready var camera: Camera2D = $Joshua/Camera2D
@onready var helen = $Helen
@onready var dialogue = $Dialogue/DialogueUI
@onready var room_tone: AudioStreamPlayer = $RoomTone
@onready var knocks: AudioStreamPlayer2D = $Knocks

var art := Art.new()
var overlay := Overlay.new()
var cue := Cue.new()
var outline := ShaderMaterial.new()
var partition_gate: CollisionShape2D
var archive_light: PointLight2D
var story_state: Dictionary
var stage := Save.HOSPITAL
var target: StringName = &""
var locked := true


func _ready() -> void:
	story_state = Save.latest_snapshot()
	var saved_stage: StringName = story_state.get("stage", &"")
	var stepped_into_hospital := saved_stage not in Save.HOSPITAL_STAGES
	if not stepped_into_hospital:
		stage = saved_stage
	var manual := Manual.take(self, stage)
	CaseJournal.restore_checkpoint(stage)
	_build_room()
	add_child(overlay)
	add_child(cue)
	outline.shader = Outline
	_update_stage()
	var ground: Vector2 = GOALS[stage][2]
	player.position = ground - foot.position * player.scale
	player.facing = "up"
	helen.position = Layout.HELEN_AT
	helen.play_story_pose(&"trace_right")
	camera.limit_left = int(Layout.ROOM.position.x)
	camera.limit_top = int(Layout.ROOM.position.y) - 64
	camera.limit_right = int(Layout.ROOM.end.x)
	camera.limit_bottom = int(Layout.ROOM.end.y)
	camera.reset_smoothing()
	Manual.place(player, manual)
	_lock(true)
	room_tone.play()
	if stepped_into_hospital:
		_save()
	await overlay.fade_to(0.0, 1.2)
	_lock(false)


func _process(_delta: float) -> void:
	var can_read_mark: bool = stage == Save.HOSPITAL_ARCHIVE or stage == Save.HOSPITAL_DONE or (
		stage == Save.HOSPITAL_SPIRAL and player.lantern_light.enabled and _near(&"mark", 125.0))
	if art.mark_readable != can_read_mark:
		art.mark_readable = can_read_mark
		art.queue_redraw()
	var next := _nearest()
	if next == target:
		return
	target = next
	cue.visible = target != &""
	helen.sprite.material = outline if target == &"helen" else null
	if cue.visible:
		cue.show_border = target != &"helen"
		cue.configure(Layout.TARGETS[target], 4.0, target in [&"helen", &"mark", &"archive"])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo():
		var selected := _nearest()
		if selected != &"":
			get_viewport().set_input_as_handled()
			_interact(selected)


func _nearest() -> StringName:
	if locked:
		return &""
	var lead: StringName = GOALS[stage][0]
	if _near(lead):
		return lead
	if stage in [Save.HOSPITAL_SPIRAL, Save.HOSPITAL_ARCHIVE, Save.HOSPITAL_DONE] and _near(&"helen"):
		if _has_follow_up():
			return &"helen"
	return &"exit" if _near(&"exit", 39.0) else &""


func _near(id: StringName, reach: float = 66.0) -> bool:
	return foot.global_position.distance_squared_to(Layout.REACH_FROM[id]) <= reach * reach


func _interact(selected: StringName) -> void:
	_lock(true)
	match selected:
		&"register":
			await _say(Lines.REGISTER)
			_advance(Save.HOSPITAL_WARD, &"hospital_register")
		&"helen":
			if stage == Save.HOSPITAL_WARD:
				await _talk_to_helen()
			else:
				await _follow_up()
		&"mark":
			if player.lantern_light.enabled:
				player.facing = "up"
				await _say(Lines.MARK)
				_advance(Save.HOSPITAL_ARCHIVE, &"hospital_mark")
			else:
				await _say(Lines.DARK)
		&"archive":
			await _say(Lines.ARCHIVE)
			_advance(Save.HOSPITAL_DONE, &"hospital_slip")
			knocks.play()
			var flicker := create_tween()
			flicker.tween_property(archive_light, "energy", 0.13, 0.1)
			flicker.tween_property(archive_light, "energy", 0.57, 0.48)
		&"exit":
			await overlay.fade_out_at_door()
			var error := get_tree().change_scene_to_file(MENU)
			if error == OK:
				return
			push_warning("Could not return to the menu: " + error_string(error))
			await overlay.fade_to(0.0, 0.35)
	_lock(false)


func _talk_to_helen() -> void:
	helen.clear_story_pose()
	helen.face_toward(foot.global_position)
	await _say(Lines.HELEN_OPENING)
	dialogue.choose(Lines.OPTIONS)
	var choice: int = await dialogue.choice_selected
	await _say([Lines.REPLIES[choice]] + Lines.HELEN_END)
	helen.play_story_pose(&"trace_right")
	_advance(Save.HOSPITAL_SPIRAL, &"helen_visit")


func _available(question: Dictionary) -> bool:
	var unlocked: bool = (question.get("clue", &"") in CaseJournal.discovered
		or question.get("connection", &"") in CaseJournal.connections)
	return unlocked and question.note not in CaseJournal.discovered


func _has_follow_up() -> bool:
	return Lines.FOLLOW_UPS.any(_available)


func _follow_up() -> void:
	helen.clear_story_pose()
	helen.face_toward(foot.global_position)
	await _say([["Джошуа", "Мам, можно ещё кое-что спросить?"]])
	while _has_follow_up():
		var questions: Array = Lines.FOLLOW_UPS.filter(_available)
		var captions := questions.map(func(item): return item.prompt)
		captions.append("Закончить разговор")
		dialogue.choose(captions)
		var choice: int = await dialogue.choice_selected
		if choice == questions.size():
			dialogue.cancel()
			break
		var selected: Dictionary = questions[choice]
		await _say(selected.lines)
		CaseJournal.record_optional(selected.note)
	helen.play_story_pose(&"trace_right")


func _say(lines: Array) -> void:
	dialogue.begin(lines, true, true)
	await dialogue.finished


func _advance(next: StringName, note: StringName) -> void:
	stage = next
	CaseJournal.record(note)
	_update_stage()
	_save()


func _update_stage() -> void:
	overlay.hint.text = GOALS[stage][1]
	art.gate_open = stage != Save.HOSPITAL
	partition_gate.set_deferred("disabled", art.gate_open)
	art.slip_taken = stage == Save.HOSPITAL_DONE
	art.queue_redraw()


func _save() -> void:
	var error := Save.save_checkpoint(stage, story_state.get("ernie_first_call_attitude", ""),
		story_state.get("sanity", 70), story_state.get("flask_drank", false))
	if error != OK:
		push_warning("Could not save hospital checkpoint: " + error_string(error))


func _lock(value: bool) -> void:
	locked = value
	player.set_controls_enabled(not value)


func _build_room() -> void:
	add_child(art)
	art.z_index = -5
	var grade := CanvasModulate.new()
	grade.color = Color("#a9abb2")
	add_child(grade)
	var walls := StaticBody2D.new()
	add_child(walls)
	for area: Rect2 in Layout.SOLID:
		_collision(walls, area)
	partition_gate = _collision(walls, Layout.WARD_GATE)
	_light_at(Vector2(-358, -118), Color("#e4caa4"), 0.62)
	_light_at(Vector2(-75, 110), Color("#8ab7b1"), 0.43)
	_light_at(Vector2(149, -153), Color("#c1d6cb"), 0.52)
	archive_light = _light_at(Vector2(430, -158), Color("#ddd5a8"), 0.57)


func _collision(parent: StaticBody2D, area: Rect2) -> CollisionShape2D:
	var edge := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	edge.shape = shape
	edge.position = area.get_center()
	parent.add_child(edge)
	return edge


func _light_at(at: Vector2, color: Color, energy: float) -> PointLight2D:
	var lamp := PointLight2D.new()
	lamp.position = at
	lamp.texture = Glow
	lamp.texture_scale = 1.2
	lamp.color = color
	lamp.energy = energy
	add_child(lamp)
	return lamp
