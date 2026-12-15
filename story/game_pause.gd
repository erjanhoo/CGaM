extends CanvasLayer

const UI = preload("res://menu/interface_style.gd")
const SAVE = preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")
const SettingsScene = preload("res://menu/SettingsPage.tscn")
const MenuPanel = preload("res://menu/menu_panel.gd")
const MENU := "res://menu/MainMenu.tscn"
const STARTUP := "res://story/startup.tscn"

var backdrop := ColorRect.new()
var resume := Button.new()
var save_game := Button.new()
var journal_button := Button.new()
var settings_button := Button.new()
var menu := Button.new()
var pause_panel: PanelContainer
var settings: Control
var controls_panel := MenuPanel.new()
var settings_fit := AspectRatioContainer.new()
var title: Label
var message: Label
var confirm_menu := false
var previous_focus: WeakRef


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	add_child(backdrop)
	backdrop.color = Color("#07080cc9")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	backdrop.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_panel = PanelContainer.new()
	var frame := UI.frame(UI.SURFACE, UI.GOLD, 24.0)
	frame.shadow_color = Color("#000000b0")
	frame.shadow_size = 10
	pause_panel.add_theme_stylebox_override("panel", frame)
	pause_panel.custom_minimum_size.x = 342.0
	center.add_child(pause_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	pause_panel.add_child(layout)
	title = UI.label("ПАУЗА", 27, UI.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	message = UI.label("Продолжить с последнего сохранения можно из главного меню.", 16, UI.MUTED)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.custom_minimum_size.x = 252.0
	message.hide()
	layout.add_child(message)
	resume.text = "Продолжить"
	UI.button(resume, 18)
	resume.pressed.connect(_cancel_or_resume)
	layout.add_child(resume)
	save_game.text = "Сохранить игру"
	UI.button(save_game, 18)
	save_game.pressed.connect(_save_here)
	layout.add_child(save_game)
	journal_button.text = "Блокнот"
	UI.button(journal_button, 18)
	journal_button.pressed.connect(_open_journal)
	layout.add_child(journal_button)
	settings_button.text = "Настройки"
	UI.button(settings_button, 18)
	settings_button.pressed.connect(_open_settings)
	layout.add_child(settings_button)
	menu.text = "Главное меню"
	UI.button(menu, 18)
	menu.pressed.connect(_leave_game)
	layout.add_child(menu)
	_build_settings()
	backdrop.hide()


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if backdrop.visible:
		get_viewport().set_input_as_handled()
		if controls_panel.visible:
			controls_panel.dismiss()
		elif settings.visible:
			settings.go_back()
		else:
			_cancel_or_resume()
	elif _can_pause():
		get_viewport().set_input_as_handled()
		_pause()


func _can_pause() -> bool:
	var scene := get_tree().current_scene
	if get_tree().paused or not is_instance_valid(scene):
		return false
	if scene.scene_file_path in [MENU, STARTUP]:
		return false
	if scene.scene_file_path == SAVE.VESSEL_SCENE and scene.get("stage") == SAVE.VESSEL_COMPLETE:
		return false
	return scene.scene_file_path != SAVE.ENDING_SCENE or scene.get("can_return") != true


func _pause() -> void:
	if not _can_pause():
		return
	var focus := get_viewport().gui_get_focus_owner()
	previous_focus = weakref(focus) if focus != null else null
	get_tree().paused = true
	backdrop.show()
	var player = get_tree().get_first_node_in_group("player_joshua")
	save_game.disabled = not is_instance_valid(player) or not player.controls_enabled or Manual.stage_for(get_tree().current_scene) == &""
	journal_button.disabled = not is_instance_valid(player) or not player.controls_enabled or CaseJournal.discovered.is_empty()
	message.visible = save_game.disabled
	message.text = "Сохранение доступно во время исследования."
	resume.grab_focus()


func _open_journal() -> void:
	_resume()
	CaseJournal._open()


func _resume() -> void:
	backdrop.hide()
	get_tree().paused = false
	if previous_focus != null:
		var focus := previous_focus.get_ref() as Control
		if is_instance_valid(focus) and focus.is_visible_in_tree():
			focus.grab_focus()
	previous_focus = null


func _cancel_or_resume() -> void:
	if confirm_menu:
		_set_confirm_menu(false)
		resume.grab_focus()
	else:
		_resume()


func _leave_game() -> void:
	if not confirm_menu:
		_set_confirm_menu(true)
		resume.grab_focus()
		return
	var tree := get_tree()
	if tree.change_scene_to_file(MENU) == OK:
		_set_confirm_menu(false)
		_resume()
	else:
		message.text = "Не удалось открыть главное меню."


func _set_confirm_menu(value: bool) -> void:
	confirm_menu = value
	title.text = "ВЫЙТИ В МЕНЮ?" if value else "ПАУЗА"
	journal_button.visible = not value
	message.text = "Прогресс после последнего сохранения будет потерян."
	message.visible = value
	resume.text = "Отмена" if value else "Продолжить"
	menu.text = "Выйти в меню" if value else "Главное меню"
	save_game.visible = not value
	settings_button.visible = not value


func _save_here() -> void:
	var tree := get_tree()
	var player := tree.get_first_node_in_group("player_joshua") as CharacterBody2D
	var result := Manual.write(tree.current_scene, player, CaseJournal)
	message.text = "Игра сохранена." if result == OK else "Не удалось сохранить игру."
	message.show()


func _build_settings() -> void:
	settings_fit.ratio = 1672.0 / 941.0
	backdrop.add_child(settings_fit)
	settings_fit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings = SettingsScene.instantiate()
	settings.obscure_left = true
	settings_fit.add_child(settings)
	settings.closed.connect(_close_settings)
	backdrop.add_child(controls_panel)
	controls_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings.controls_requested.connect(controls_panel.show_controls)
	controls_panel.closed.connect(settings.focus_controls)
	settings_fit.hide()


func _open_settings() -> void:
	pause_panel.hide()
	settings_fit.show()
	settings.open()


func _close_settings() -> void:
	settings_fit.hide()
	pause_panel.show()
	settings_button.grab_focus()
