extends VBoxContainer

signal connection_made(id: StringName)

const Catalog = preload("res://story/evidence_catalog.gd")
const Notes = preload("res://story/case_notes.gd")
const Save = preload("res://story/checkpoint_store.gd")
const Graph = preload("res://story/evidence_graph.gd")
const UI = preload("res://menu/interface_style.gd")
const Chime = preload("res://assets/audio/reconstruction_chime.wav")

var graph := Graph.new()
var edges: Array[StringName] = []
var selected: StringName = &""
var counter: Label
var selection_title: Label
var selection_badge: Label
var selection_body: Label
var feedback: Label
var links := VBoxContainer.new()
var chime := AudioStreamPlayer.new()
var scene_links := 0


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	var caption := HBoxContainer.new()
	add_child(caption)
	var instruction := UI.label("Выберите две карточки, чтобы сопоставить улики.", 17, UI.MUTED)
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instruction.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.add_child(instruction)
	counter = UI.label("", 17, UI.GOLD)
	caption.add_child(counter)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	add_child(scroll)
	UI.scrollbar(scroll)
	var layout := BoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 15)
	scroll.add_child(layout)
	graph.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(graph)
	graph.picked.connect(_pick)

	var side := PanelContainer.new()
	side.custom_minimum_size.x = 280
	side.add_theme_stylebox_override("panel", UI.frame(Color("#1e1e24"), UI.EDGE, 13.0))
	layout.add_child(side)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation", 7)
	side.add_child(details)
	selection_badge = UI.label("", 13, UI.GOLD)
	selection_title = UI.label("", 20)
	selection_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	selection_body = _body("")
	feedback = _body("", UI.GOLD)
	details.add_child(selection_badge)
	details.add_child(selection_title)
	details.add_child(selection_body)
	details.add_child(feedback)
	var delimiter := ColorRect.new()
	delimiter.color = UI.EDGE
	delimiter.custom_minimum_size.y = 1
	details.add_child(delimiter)
	details.add_child(UI.label("УСТАНОВЛЕННЫЕ СВЯЗИ", 14, UI.GOLD))
	links.add_theme_constant_override("separation", 9)
	details.add_child(links)
	resized.connect(func(): layout.vertical = size.x < 815.0)
	layout.vertical = size.x < 815.0
	chime.stream = Chime
	chime.bus = &"SFX"
	chime.volume_db = -21.0
	add_child(chime)


func show_case(discovered: Array[StringName], existing: Array[StringName]) -> void:
	selected = &""
	var scene := get_tree().current_scene
	var legacy := scene != null and scene.scene_file_path == Save.HOSPITAL_SCENE
	var order: Array[StringName] = Catalog.ORDER if legacy else Catalog.CHAPTER_ORDER
	edges.clear()
	scene_links = 0
	for id: StringName in Catalog.CONNECTIONS:
		var pair: Array = Catalog.CONNECTIONS[id].pair
		if pair[0] in order and pair[1] in order:
			scene_links += 1
			if id in existing:
				edges.append(id)
	graph.populate(discovered, edges, order)
	_clear_selection()
	_show_links()


func _pick(id: StringName) -> void:
	if selected == id:
		_clear_selection()
		return
	_show_card(id)
	if selected == &"":
		selected = id
		graph.show_selection(selected)
		feedback.text = "Воспоминание помогает искать улики. Для связи нужны наблюдаемые детали." if id == &"memory" else "Выберите карточку с общей деталью."
		return
	var connection := Catalog.find_connection(selected, id)
	if connection == &"":
		graph.show_selection(selected)
		feedback.text = "Прямой связи пока нет. Выберите другую карточку."
		return
	selected = &""
	graph.show_selection(selected)
	var found: Dictionary = Catalog.CONNECTIONS[connection]
	if connection in edges:
		feedback.text = "Связь уже установлена."
		return
	edges.append(connection)
	connection_made.emit(connection)
	graph.update_links(edges)
	feedback.text = found.title + ". Связь добавлена в блокнот."
	chime.play()
	_show_links()


func _show_card(id: StringName) -> void:
	var card: Dictionary = Catalog.CARDS[id]
	var category: Array = Catalog.TYPES[card.kind]
	selection_badge.text = category[0]
	selection_badge.add_theme_color_override("font_color", category[1])
	selection_title.text = card.title
	selection_body.text = Notes.ENTRIES[id][1]


func _clear_selection() -> void:
	selected = &""
	graph.show_selection(selected)
	selection_badge.text = "МАТЕРИАЛЫ ДЕЛА"
	selection_badge.add_theme_color_override("font_color", UI.GOLD)
	selection_title.text = "Сопоставьте улики"
	selection_body.text = "Откройте карточку, чтобы изучить её. Воспоминания отмечены отдельно от находок."
	feedback.text = ""


func _show_links() -> void:
	counter.text = "Связи  %d / %d" % [edges.size(), scene_links]
	for row in links.get_children():
		links.remove_child(row)
		row.queue_free()
	if edges.is_empty():
		links.add_child(_body("Связей пока нет.", UI.MUTED))
	for id in edges:
		var item: Dictionary = Catalog.CONNECTIONS[id]
		var section := VBoxContainer.new()
		section.add_theme_constant_override("separation", 2)
		section.add_child(_body(item.title, UI.GOLD))
		section.add_child(_body(item.detail, UI.MUTED))
		links.add_child(section)


func _body(text: String, color := UI.IVORY) -> Label:
	var label := UI.label(text, 16, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label
