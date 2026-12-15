extends CanvasLayer

const Save = preload("res://story/checkpoint_store.gd")
const FieldNote = preload("res://story/field_note.gd")
const Notes = preload("res://story/case_notes.gd")
const Catalog = preload("res://story/evidence_catalog.gd")
const Board = preload("res://story/evidence_board.gd")
const Evidence = preload("res://story/vessel/vessel_evidence.gd")
const UI = preload("res://menu/interface_style.gd")

enum Page { NOTES, BOARD }

var discovered: Array[StringName] = []
var connections: Array[StringName] = []
var shortcut := Button.new()
var backdrop := ColorRect.new()
var panel := PanelContainer.new()
var close_button := Button.new()
var scroll := ScrollContainer.new()
var entries := VBoxContainer.new()
var board := Board.new()
var tab_buttons: Array[Button] = []
var page := Page.NOTES
var evidence_reader: Evidence


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().scene_changed.connect(_on_scene_changed)
	_build_overlay()


func record(id: StringName) -> void:
	if Notes.ENTRIES.has(id) and id not in discovered:
		discovered.append(id)


func record_optional(id: StringName) -> void:
	if id in Notes.OPTIONAL_ENTRIES and id not in discovered:
		record(id)
		_save_investigation()


func _record_connection(id: StringName) -> void:
	if id not in connections:
		connections.append(id)
		_save_investigation()


func _save_investigation() -> void:
	var clues := PackedStringArray()
	for id in Notes.OPTIONAL_ENTRIES:
		if id in discovered:
			clues.append(String(id))
	var names := PackedStringArray()
	for id in connections:
		names.append(String(id))
	var error := Save.save_investigation(clues, names)
	if error != OK:
		push_warning("Could not save investigation details: " + error_string(error))


func _on_scene_changed() -> void:
	var scene_path := get_tree().current_scene.scene_file_path
	if scene_path in ["res://menu/MainMenu.tscn", "res://world.tscn"]:
		discovered.clear()
		connections.clear()
		return
	var stage: StringName = Save.CHAPTER_SCENES.find_key(scene_path) if scene_path in Save.CHAPTER_SCENES.values() else &""
	if stage == &"" or stage in Save.HOSPITAL_STAGES or stage in Save.VESSEL_STAGES:
		# The hospital scene restores the specific checkpoint reached inside the building.
		return
	restore_checkpoint(Save.DAWN if stage == Save.COMPLETE else stage)


func restore_checkpoint(stage: StringName) -> void:
	for reached: StringName in Save.STAGES:
		if reached in Save.HOSPITAL_STAGES and stage not in Save.HOSPITAL_STAGES:
			continue
		for id in Notes.CHECKPOINT_ENTRIES.get(reached, []):
			record(id)
		if reached == stage:
			break
	var progress: Variant = Save.latest_snapshot().get("investigation", {})
	if not progress is Dictionary:
		return
	var clues: Variant = progress.get("clues", PackedStringArray())
	if clues is PackedStringArray:
		for id in Notes.OPTIONAL_ENTRIES:
			if String(id) in clues:
				record(id)
	var links: Variant = progress.get("connections", PackedStringArray())
	if links is PackedStringArray:
		for id: StringName in Catalog.CONNECTIONS:
			var pair: Array = Catalog.CONNECTIONS[id].pair
			if String(id) in links and pair[0] in discovered and pair[1] in discovered and id not in connections:
				connections.append(id)


func restore_manual_notes(data: Dictionary) -> void:
	var notes: Variant = data.get("notes", [])
	if notes is Array:
		for id in notes:
			if id is StringName or id is String:
				record(StringName(id))
	var links: Variant = data.get("links", [])
	if links is Array:
		for id in links:
			if Catalog.CONNECTIONS.has(id) and id not in connections:
				connections.append(StringName(id))


func _build_overlay() -> void:
	add_child(shortcut)
	shortcut.text = "J  ·  Блокнот"
	UI.button(shortcut, 16)
	shortcut.add_theme_stylebox_override("normal", UI.frame(UI.HUD_SURFACE, UI.HUD_GOLD, 4, 1))
	shortcut.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	shortcut.offset_left = 20.0
	shortcut.offset_right = 148.0
	shortcut.offset_top = -48.0
	shortcut.offset_bottom = -18.0
	shortcut.focus_mode = Control.FOCUS_NONE
	shortcut.pressed.connect(_open)
	shortcut.hide()

	add_child(backdrop)
	backdrop.color = Color("#08090de0")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.hide()
	backdrop.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.anchor_left = 0.065
	panel.anchor_right = 0.935
	panel.anchor_top = 0.075
	panel.anchor_bottom = 0.925
	var chrome := UI.frame(UI.SURFACE, UI.GOLD, 20.0)
	chrome.shadow_color = Color("#000000b0")
	chrome.shadow_size = 11
	panel.add_theme_stylebox_override("panel", chrome)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	panel.add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	var title := UI.label("БЛОКНОТ ДЖОШУА", 26, UI.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	close_button.text = "Закрыть  •  Esc"
	UI.button(close_button)
	close_button.pressed.connect(_close)
	header.add_child(close_button)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	layout.add_child(tabs)
	var group := ButtonGroup.new()
	var names := ["Записи", "Доска улик"]
	for i in names.size():
		var tab := Button.new()
		tab.text = names[i]
		tab.toggle_mode = true
		tab.button_group = group
		UI.button(tab)
		tab.pressed.connect(_show_tab.bind(i))
		tab_buttons.append(tab)
		tabs.add_child(tab)
	var rule := ColorRect.new()
	rule.color = UI.EDGE
	rule.custom_minimum_size.y = 1.0
	layout.add_child(rule)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	UI.scrollbar(scroll)
	entries.add_theme_constant_override("separation", 7)
	entries.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(entries)
	layout.add_child(board)
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.connection_made.connect(_record_connection)
	board.hide()
	tab_buttons[Page.NOTES].set_pressed_no_signal(true)


func _process(_delta: float) -> void:
	shortcut.visible = _can_open()


func _can_open() -> bool:
	if get_tree().paused or discovered.is_empty():
		return false
	var scene := get_tree().current_scene
	if is_instance_valid(scene) and scene.scene_file_path == Save.ENDING_SCENE:
		return scene.get("can_return") == true
	var joshua = get_tree().get_first_node_in_group("player_joshua")
	return is_instance_valid(joshua) and joshua.controls_enabled


func _input(event: InputEvent) -> void:
	if is_instance_valid(evidence_reader):
		return
	if backdrop.visible and (event.is_action_pressed("open_case_notes") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_close()
	elif backdrop.visible and page == Page.NOTES and (event.is_action_pressed("ui_up", true) or event.is_action_pressed("ui_down", true)):
		get_viewport().set_input_as_handled()
		scroll.scroll_vertical += 45 if event.is_action_pressed("ui_down", true) else -45
	elif event.is_action_pressed("open_case_notes") and _can_open():
		get_viewport().set_input_as_handled()
		_open()


func _open() -> void:
	if not _can_open():
		return
	get_tree().paused = true
	backdrop.show()
	_show_tab(page)
	tab_buttons[page].grab_focus()


func _show_tab(next: Page) -> void:
	page = next
	tab_buttons[page].set_pressed_no_signal(true)
	scroll.visible = page == Page.NOTES
	board.visible = page == Page.BOARD
	match page:
		Page.NOTES:
			_show_notes()
			scroll.set_deferred("scroll_vertical", 0)
		Page.BOARD:
			board.show_case(discovered, connections)


func _show_notes() -> void:
	for row in entries.get_children():
		entries.remove_child(row)
		row.queue_free()
	for index in range(discovered.size() - 1, -1, -1):
		var id := discovered[index]
		var sheet := FieldNote.new()
		var row := sheet.setup(id, Notes.ENTRIES[id], index + 1)
		if Evidence.FILES.has(id):
			var read := Button.new()
			read.text = "Открыть карту" if id == &"vessel_map" else "Открыть документ"
			UI.button(read, 16)
			read.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			read.pressed.connect(_read_evidence.bind(id, read))
			row.add_child(read)
		entries.add_child(sheet)


func _read_evidence(id: StringName, source: Button) -> void:
	evidence_reader = Evidence.new()
	evidence_reader.entry = id
	backdrop.add_child(evidence_reader)
	evidence_reader.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await evidence_reader.dismissed
	evidence_reader = null
	if is_instance_valid(source):
		source.grab_focus()


func _close() -> void:
	backdrop.hide()
	get_tree().paused = false
