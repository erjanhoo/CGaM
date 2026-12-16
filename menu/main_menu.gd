extends Control

const Typography = preload("res://menu/menu_type.gd")
const ButtonArt = preload("res://menu/menu_button.gd")
const Save = preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")
const ART = preload("res://assets/menu/approved_main_menu.png")
const WORLD := "res://world.tscn"

@onready var artboard: Control = %Artboard
@onready var panel: Control = %MenuPanel
@onready var settings: Control = %SettingsPage
@onready var about: Control = %AboutPage
@onready var fade: ColorRect = %Fade
@onready var nocturne: AudioStreamPlayer = $Nocturne

var buttons: Array[ButtonArt] = []
var last_focus: Button
var transitioning := true


func _ready() -> void:
	Typography.add_art_label(artboard, "БЕЗУМИЕ", Rect2(982, 85, 567, 154), 96, Typography.GOLD)
	_add_button("NewGame", "Новая игра", Rect2(1061, 332, 410, 76), _new_game)
	var latest := Save.latest_snapshot()
	var resume_stage: StringName = latest.stage
	var starts_chapter_two := Manual.destination(latest).is_empty() and (resume_stage == Save.COMPLETE or resume_stage in Save.HOSPITAL_STAGES)
	var resume_title := "Глава II" if starts_chapter_two else "Продолжить"
	_add_button("Continue", resume_title, Rect2(1062, 422, 410, 77), _continue_game, true)
	_add_button("Settings", "Настройки", Rect2(1062, 512, 410, 77), _open_panel.bind(settings.open))
	_add_button("About", "Об игре", Rect2(1063, 603, 410, 77), _open_panel.bind(about.open))
	_add_button("Exit", "Выход", Rect2(1065, 694, 408, 77), _open_panel.bind(panel.show_exit))
	artboard.move_child(settings, -1)
	artboard.move_child(about, -1)
	about.closed.connect(_restore_menu)
	settings.closed.connect(_restore_menu)
	panel.closed.connect(_on_panel_closed)
	panel.quit_confirmed.connect(_quit_game)
	settings.controls_requested.connect(panel.show_controls)
	_set_buttons_enabled(true)
	panel.new_game_confirmed.connect(_launch.bind(&""))
	# Keyboard focus begins on the action appropriate for the current save.
	var default_button := buttons[0] if buttons[1].disabled else buttons[1]
	default_button.grab_focus()
	nocturne.finished.connect(nocturne.play)
	nocturne.play()
	await _fade_to(0.0, 0.40)
	transitioning = false


func _add_button(node_name: String, title: String, area: Rect2, action: Callable, highlighted_art := false) -> void:
	var button := ButtonArt.new()
	button.name = node_name
	artboard.add_child(button)
	var art_size := ART.get_size()
	button.anchor_left = area.position.x / art_size.x
	button.anchor_top = area.position.y / art_size.y
	button.anchor_right = area.end.x / art_size.x
	button.anchor_bottom = area.end.y / art_size.y
	button.configure(title, ART, area, highlighted_art)
	button.pressed.connect(action)
	buttons.append(button)


func _set_buttons_enabled(enabled: bool) -> void:
	for button in buttons:
		button.set_available(enabled)
	if enabled:
		buttons[1].set_available(Save.latest() != &"")

	var available := buttons.filter(func(button): return not button.disabled)
	for i in available.size():
		var button: Button = available[i]
		var previous := button.get_path_to(available[posmod(i - 1, available.size())])
		var next := button.get_path_to(available[(i + 1) % available.size()])
		button.focus_neighbor_top = previous
		button.focus_neighbor_bottom = next
		button.focus_previous = previous
		button.focus_next = next


func _open_panel(open: Callable) -> void:
	if transitioning:
		return
	last_focus = get_viewport().gui_get_focus_owner() as Button
	_set_buttons_enabled(false)
	open.call()


func _on_panel_closed() -> void:
	if settings.visible:
		settings.focus_controls()
	else:
		_restore_menu()


func _restore_menu() -> void:
	_set_buttons_enabled(true)
	if is_instance_valid(last_focus) and not last_focus.disabled:
		last_focus.grab_focus()
	else:
		buttons[0].grab_focus()


func _continue_game() -> void:
	var checkpoint := Save.latest()
	if checkpoint != &"":
		_launch(checkpoint)
	else:
		_set_buttons_enabled(true)
		buttons[0].grab_focus()


func _new_game() -> void:
	if Save.latest() == &"":
		_launch(&"")
	else:
		_open_panel(panel.show_new_game)


func _launch(checkpoint: StringName) -> void:
	if transitioning:
		return
	transitioning = true
	_set_buttons_enabled(false)
	await _fade_to(1.0, 0.36)
	var starts_vessel := checkpoint == Save.COMPLETE or checkpoint in Save.HOSPITAL_STAGES
	var destination: String = Save.VESSEL_SCENE if starts_vessel else Save.CHAPTER_SCENES.get(checkpoint, WORLD)
	var snapshot := Save.latest_snapshot()
	if checkpoint != &"" and snapshot.stage == checkpoint:
		var saved_scene := Manual.destination(snapshot)
		if not saved_scene.is_empty():
			destination = saved_scene
			get_tree().root.set_meta(Manual.ARRIVAL, snapshot.manual)
	if destination == WORLD and checkpoint in [Save.AFTER_CALL, Save.APARTMENT]:
		get_tree().root.set_meta(Save.SESSION_META, checkpoint)
	var error := get_tree().change_scene_to_file(destination)
	if error != OK:
		if get_tree().root.has_meta(Save.SESSION_META):
			get_tree().root.remove_meta(Save.SESSION_META)
		if get_tree().root.has_meta(Manual.ARRIVAL):
			get_tree().root.remove_meta(Manual.ARRIVAL)
		push_error("Could not open the game scene: %s" % error_string(error))
		transitioning = false
		panel.hide()
		_restore_menu()
		_fade_to(0.0, 0.22)


func _quit_game() -> void:
	if transitioning:
		return
	transitioning = true
	await _fade_to(1.0, 0.28)
	nocturne.stop()
	get_node("/root/Soundscape").silence_for_exit()
	# Allow the audio mixer to retire its Vorbis playback buffers before shutdown.
	await get_tree().create_timer(0.12, true, false, true).timeout
	get_tree().quit()


func _fade_to(target: float, seconds: float) -> void:
	fade.show()
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(fade, "color:a", target, seconds)
	if target == 1.0:
		tween.parallel().tween_property(nocturne, "volume_db", -48.0, seconds)
	else:
		tween.parallel().tween_property(nocturne, "volume_db", -21.0, seconds)
	await tween.finished
	if target == 0.0:
		fade.hide()
