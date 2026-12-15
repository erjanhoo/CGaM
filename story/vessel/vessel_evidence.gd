extends Control

signal dismissed

const UI = preload("res://menu/interface_style.gd")
const Still = preload("res://story/vessel/vessel_still.gd")
const FILES := {
	&"vessel_map": ["КАРТА ХЕЛЕН",
		"Схема со стены палаты 7. Уотер-стрит выводит к заводу Халлорана. Оттуда путь идёт через затопленный причал к пещере, которую Хелен называет Устьем."],
	&"vessel_photo": ["ФОТОГРАФИЯ N417AR",
		"Салон N417AR · снимок двухлетней давности · 06:14\n\nНа алюминиевой обшивке видна вырезанная спираль. Поверх неё ещё нет краски.\n\nНа обороте, рукой Эрни\n«Закрасить. В рапорт не вносить. — Э.»"],
	&"vessel_transcript": ["ПОСЛЕДНЯЯ ПЕРЕДАЧА N417AR",
		"Диспетчерская служба Амброуза · расшифровка записи\n\n21:47:10  N417AR: Амброуз, четыре-один-семь Альфа Ромео. Снижаемся, проходим три тысячи.\n\n21:48:02  N417AR: Сильный туман. Земля… Земля не там, где должна быть.\n\n21:48:19  N417AR: Земля! Деревья… Они встают. Деревья встают!\n\n21:48:24  Речь неразборчива. На заднем плане ребёнок считает.\n\n21:48:26  Конец передачи."],
	&"vessel_report": ["ДЕЛО О ПРОПАЖЕ · 1998",
		"Управление полиции Амброуза · ноябрь 1998 года\n\nЗаявительница: Хелен. Подано через одиннадцать дней после рождения Джошуа.\n\nПоследний раз пропавшего видели в гавани Иннсмута, когда он садился на траулер «Глубокая милость». Свидетель утверждает, что он поднялся на борт добровольно.\n\nРЕШЕНИЕ: ДЕЛО ЗАКРЫТО. СОВЕРШЕННОЛЕТНИЙ УШЁЛ ДОБРОВОЛЬНО.\n\nПодпись: Э. Ковальчик."],
}

var entry: StringName


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color("#08090df0")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UI.frame(Color("#201c1b"), UI.GOLD, 16.0))
	add_child(card)
	card.anchor_left = 0.12
	card.anchor_right = 0.88
	card.anchor_top = 0.08
	card.anchor_bottom = 0.92
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	card.add_child(column)
	var file: Array = FILES[entry]
	column.add_child(UI.label(file[0], 24, UI.GOLD))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	UI.scrollbar(scroll)
	column.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	scroll.add_child(content)
	if entry in [&"vessel_photo", &"vessel_map"]:
		var illustration := Still.new()
		illustration.subject = entry
		illustration.custom_minimum_size.y = 232
		content.add_child(illustration)
	var body := UI.label(file[1], 19)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(body)
	var close := Button.new()
	close.text = "Закрыть  •  E / Esc"
	UI.button(close)
	column.add_child(close)
	close.pressed.connect(_dismiss)
	close.grab_focus()


func _input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"ui_cancel") \
			or event.is_action_pressed(&"open_case_notes"):
		get_viewport().set_input_as_handled()
		_dismiss()


func _dismiss() -> void:
	set_process_input(false)
	hide()
	dismissed.emit()
	queue_free()
