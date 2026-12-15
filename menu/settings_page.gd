extends Control

signal closed
signal controls_requested

const Typography = preload("res://menu/menu_type.gd")
const ButtonArt = preload("res://menu/menu_button.gd")
const UI = preload("res://menu/interface_style.gd")
const Accessibility = preload("res://menu/accessibility_panel.gd")
const ART = preload("res://assets/menu/approved_settings.png")

var controls: Button
var back: Button
var access: Button
var access_overlay := ColorRect.new()
var access_panel := Accessibility.new()
var volume_controls: Array[HSlider] = []
var navigation: Array[Control] = []
var mode_value: Label
var resolution_value: Label
var obscure_left := false


func _ready() -> void:
	if obscure_left:
		# The title screen supplies its own left panel. Paused gameplay uses a dim backdrop.
		var dim := ColorRect.new()
		dim.color = Color("#0e1015db")
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)
		move_child(dim, 0)
		dim.anchor_right = 0.515
		dim.anchor_bottom = 1.0
	Typography.add_art_label(self, "НАСТРОЙКИ", Rect2(975, 45, 562, 90), 69, Typography.GOLD)
	var labels := ["Общая громкость", "Громкость музыки", "Громкость эффектов", "Режим экрана", "Разрешение", "Язык"]
	for index in labels.size():
		var y: int = [194, 269, 344, 422, 498, 577][index]
		Typography.add_art_label(self, labels[index], Rect2(995, y, 247, 52), 25,
			Typography.PAPER, HORIZONTAL_ALIGNMENT_LEFT)
	mode_value = Typography.add_art_label(self, "", Rect2(1248, 427, 278, 43), 27)
	resolution_value = Typography.add_art_label(self, "", Rect2(1288, 506, 206, 39), 29)
	Typography.add_art_label(self, "Русский", Rect2(1288, 584, 206, 39), 29)
	for index in SoundMix.CHANNELS.size():
		var y: float = [205.0, 280.0, 354.0][index]
		_add_volume(SoundMix.CHANNELS[index], labels[index], y)
	controls = _add_button("Управление", Rect2(969, 660, 583, 66), _show_controls_overlay)
	back = _add_button("Назад", Rect2(1093, 803, 323, 65), _close)
	access = Button.new()
	access.text = "Доступность"
	UI.button(access, 19)
	add_child(access)
	access.anchor_left = 1093.0 / Typography.DESIGN.x
	access.anchor_right = 1416.0 / Typography.DESIGN.x
	access.anchor_top = 738.0 / Typography.DESIGN.y
	access.anchor_bottom = 789.0 / Typography.DESIGN.y
	access.pressed.connect(_open_access)
	navigation.append_array([controls, access, back])
	for i in navigation.size():
		var item: Control = navigation[i]
		item.focus_neighbor_top = item.get_path_to(navigation[posmod(i - 1, navigation.size())])
		item.focus_neighbor_bottom = item.get_path_to(navigation[(i + 1) % navigation.size()])
		item.focus_previous = item.focus_neighbor_top
		item.focus_next = item.focus_neighbor_bottom
	_build_access_overlay()
	get_viewport().size_changed.connect(_sync_display)


func open() -> void:
	_sync_display()
	for i in volume_controls.size():
		volume_controls[i].value = SoundMix.levels[SoundMix.CHANNELS[i]]
	show()
	volume_controls[0].grab_focus()


func focus_controls() -> void:
	_set_navigation_enabled(true)
	controls.grab_focus()


func _sync_display() -> void:
	var mode := DisplayServer.window_get_mode()
	mode_value.text = "Полный экран" if mode in [
		DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN] else "В окне"
	var dimensions := DisplayServer.window_get_size()
	resolution_value.text = "%d × %d" % [dimensions.x, dimensions.y]


func _show_controls_overlay() -> void:
	_set_navigation_enabled(false)
	controls_requested.emit()


func _close() -> void:
	SoundMix.flush()
	hide()
	closed.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("ui_cancel"):
		return
	if access_overlay.visible:
		get_viewport().set_input_as_handled()
		go_back()
	elif get_viewport().gui_get_focus_owner() in navigation:
		get_viewport().set_input_as_handled()
		go_back()


func go_back() -> void:
	if access_overlay.visible:
		_close_access()
	else:
		_close()


func _build_access_overlay() -> void:
	add_child(access_overlay)
	access_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	access_overlay.color = Color("#08090cd9")
	var center := CenterContainer.new()
	access_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := PanelContainer.new()
	var style := UI.frame(UI.SURFACE, UI.GOLD, 22.0)
	style.shadow_color = Color("#000000a0")
	style.shadow_size = 12
	frame.add_theme_stylebox_override("panel", style)
	center.add_child(frame)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	frame.add_child(layout)
	var close_button := Button.new()
	close_button.text = "Назад  •  Esc"
	UI.button(close_button)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	close_button.pressed.connect(_close_access)
	layout.add_child(close_button)
	layout.add_child(access_panel)
	access_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.resized.connect(func(): frame.custom_minimum_size = Vector2(minf(720.0, center.size.x * 0.89), center.size.y * 0.83))
	access_overlay.hide()


func _open_access() -> void:
	_set_navigation_enabled(false)
	access_overlay.show()
	access_panel.reload()
	access_panel.focus_first()


func _close_access() -> void:
	access_overlay.hide()
	_set_navigation_enabled(true)
	access.grab_focus()


func _set_navigation_enabled(value: bool) -> void:
	for item in navigation:
		item.focus_mode = Control.FOCUS_ALL if value else Control.FOCUS_NONE


func _add_volume(channel: StringName, title: String, y: float) -> void:
	var slider := HSlider.new()
	slider.tooltip_text = title
	slider.max_value = 100.0
	slider.step = 5.0
	UI.slider(slider)
	add_child(slider)
	slider.anchor_left = 1251.0 / Typography.DESIGN.x
	slider.anchor_right = 1468.0 / Typography.DESIGN.x
	slider.anchor_top = y / Typography.DESIGN.y
	slider.anchor_bottom = (y + 36.0) / Typography.DESIGN.y
	var amount := Typography.add_art_label(self, "", Rect2(1470, y, 66, 36), 21,
		Typography.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var update_value := func(value: float): amount.text = "%d%%" % roundi(value)
	slider.set_value_no_signal(SoundMix.levels[channel])
	update_value.call(slider.value)
	slider.value_changed.connect(func(value: float):
		SoundMix.set_level(channel, value)
		update_value.call(value))
	volume_controls.append(slider)
	navigation.append(slider)


func _add_button(title: String, area: Rect2, action: Callable) -> Button:
	var button := ButtonArt.new()
	button.name = title
	add_child(button)
	var art_size := ART.get_size()
	button.anchor_left = area.position.x / art_size.x
	button.anchor_top = area.position.y / art_size.y
	button.anchor_right = area.end.x / art_size.x
	button.anchor_bottom = area.end.y / art_size.y
	button.configure(title, ART, area)
	button.pressed.connect(action)
	return button
