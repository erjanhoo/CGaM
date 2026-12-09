extends Control

signal closed

const Typography = preload("res://menu/menu_type.gd")
const ButtonArt = preload("res://menu/menu_button.gd")
const ART = preload("res://assets/menu/approved_about.png")
const SECTIONS = [
	["Идея игры", "«Безумие» — психологический детективный хоррор с видом сверху. Вам предстоит расследовать странные исчезновения и решить, каким уликам ещё можно верить."],
	["Сюжет и атмосфера", "Джошуа давно ушёл из полиции. Один ночной звонок возвращает его к работе, от которой он пытался отойти. В основе истории — вина, одержимость и ненадёжная память."],
	["Разработка", "Мы собираем и проверяем игру по частям: исследование, улики, диалоги, свет и звук. По мере разработки меняются и дело, и места, где оно разворачивается."],
	["О разработчиках", "«Безумие» — студенческий проект, который объединяет игровой дизайн, программирование, пиксельную графику, сценарий и звук."],
	["Инструменты", "Игра создаётся в Godot 4. Логика написана на GDScript, эффекты погоды работают на шейдерах, а версии проекта хранятся в Git."],
	["Цель проекта", "Создать короткий детективный хоррор, в котором история, исследование и атмосфера работают вместе."],
]

@onready var scroll: ScrollContainer = $Description
@onready var sections: VBoxContainer = $Description/Sections
var back: Button


func _ready() -> void:
	Typography.add_art_label(self, "ОБ ИГРЕ", Rect2(850, 22, 610, 61), 51, Typography.GOLD)
	var style := Theme.new()
	style.default_font = Typography.face()
	style.set_color("font_color", "Label", Color("#e8d9c5"))
	style.set_stylebox("scroll", "VScrollBar", _frame(Color("#271e1d")))
	style.set_stylebox("grabber", "VScrollBar", _frame(Color("#b58243")))
	style.set_stylebox("grabber_highlight", "VScrollBar", _frame(Color("#d1a458")))
	scroll.theme = style
	for entry in SECTIONS:
		_add_section(entry[0], entry[1])

	back = ButtonArt.new()
	back.name = "Back"
	add_child(back)
	back.anchor_left = 1013.0 / 1672.0
	back.anchor_top = 828.0 / 941.0
	back.anchor_right = 1297.0 / 1672.0
	back.anchor_bottom = 889.0 / 941.0
	back.configure("Назад", ART, Rect2(1013, 828, 284, 61))
	back.pressed.connect(_close)
	resized.connect(_resize)
	_resize()


func open() -> void:
	show()
	scroll.scroll_vertical = 0
	back.grab_focus()


func _close() -> void:
	hide()
	closed.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
	elif event.is_action_pressed("ui_page_down") or event.is_action_pressed("ui_page_up"):
		var direction := 1 if event.is_action_pressed("ui_page_down") else -1
		scroll.scroll_vertical += direction * roundi(scroll.size.y * 0.78)
		get_viewport().set_input_as_handled()


func _add_section(title: String, content: String) -> void:
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 3)
	sections.add_child(block)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 10)
	block.add_child(heading)

	var label := Label.new()
	label.text = title
	label.add_theme_color_override("font_color", Color("#e0ab61"))
	heading.add_child(label)
	var rule := ColorRect.new()
	rule.color = Color("#bf8b4a")
	rule.custom_minimum_size.y = 2.0
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading.add_child(rule)

	var text := Label.new()
	text.text = content
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_constant_override("line_spacing", 2)
	block.add_child(text)


func _resize() -> void:
	var unit := size.x / 1152.0
	scroll.theme.default_font_size = clampi(roundi(16.0 * unit), 11, 32)
	for block in sections.get_children():
		block.get_child(0).get_child(0).add_theme_font_size_override(
			"font_size", clampi(roundi(21.0 * unit), 14, 42))


func _frame(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#926b41")
	style.set_border_width_all(1)
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	return style
