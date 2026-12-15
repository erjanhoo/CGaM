extends Control

signal closed
signal quit_confirmed
signal new_game_confirmed

const PAPER := Color("#e8d4b3")
const MUTED := Color("#ac9678")
const GOLD := Color("#bd8d49")

var panel: PanelContainer
var title: Label
var body: VBoxContainer
var actions: HBoxContainer
var theme_style := Theme.new()


func _ready() -> void:
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Noto Serif", "DejaVu Serif"])
	theme_style.default_font = serif
	theme_style.set_color("font_color", "Label", PAPER)
	for state in ["normal", "hover", "focus", "pressed"]:
		var shade := Color("#171317")
		if state == "hover" or state == "focus":
			shade = Color("#493728")
		elif state == "pressed":
			shade = Color("#694b31")
		theme_style.set_stylebox(state, "Button", _frame(shade))
	for color in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		theme_style.set_color(color, "Button", PAPER)
	theme_style.set_stylebox("scroll", "VScrollBar", _frame(Color("#19151a"), 3.0))
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		theme_style.set_stylebox(state, "VScrollBar", _frame(Color("#503c2a"), 3.0))
	theme = theme_style

	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.019, 0.023, 0.86)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _frame(Color("#151216"), 20.0))
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)

	title = Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", GOLD)
	column.add_child(title)
	column.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	scroll.add_child(body)

	actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	column.add_child(actions)
	resized.connect(_layout)
	hide()


func show_controls() -> void:
	_prepare("Управление")
	_add_text("WASD / Стрелки — движение")
	_add_text("Shift — бег")
	_add_text("G — бросить камень вперёд. Для точного броска зажмите ПКМ и отпустите.")
	_add_text("F — фонарик")
	_add_text("E — взаимодействие")
	_add_text("Удерживайте Backspace, чтобы пропустить реплики")
	_add_text("J — блокнот Джошуа")
	_add_text("Esc — пауза")
	_add_text("Удерживайте пробел 3 секунды, чтобы пропустить пролог")
	_add_button("Назад", dismiss).grab_focus()


func show_exit() -> void:
	_prepare("Выход")
	_add_text("Выйти из игры «Безумие»?")
	_add_button("Отмена", dismiss).grab_focus()
	_add_button("Выйти", func(): quit_confirmed.emit())


func show_new_game() -> void:
	_prepare("Новая игра")
	_add_text("Начать сначала? При первом автосохранении текущий прогресс будет заменён.")
	_add_button("Отмена", dismiss).grab_focus()
	_add_button("Начать", func(): new_game_confirmed.emit())


func dismiss() -> void:
	hide()
	closed.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		dismiss()


func _prepare(heading: String) -> void:
	for container in [body, actions]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()
	title.text = heading
	show()
	_layout()


func _add_text(content: String, color: Color = PAPER) -> void:
	var label := Label.new()
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", color)
	body.add_child(label)


func _add_button(caption: String, handler: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.x = minf(130.0, size.x * 0.24)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(handler)
	actions.add_child(button)
	var children := actions.get_children()
	for i in children.size():
		var choice := children[i] as Button
		var previous := choice.get_path_to(children[posmod(i - 1, children.size())])
		var next := choice.get_path_to(children[(i + 1) % children.size()])
		choice.focus_previous = previous
		choice.focus_neighbor_left = previous
		choice.focus_next = next
		choice.focus_neighbor_right = next
	return button


func _layout() -> void:
	if not panel:
		return
	var layout_scale := minf(size.x / 1152.0, size.y / 648.0)
	theme_style.default_font_size = clampi(roundi(layout_scale * 21.0), 12, 27)
	title.add_theme_font_size_override("font_size", clampi(roundi(layout_scale * 36.0), 19, 42))
	var panel_size := Vector2(minf(size.x * 0.89, 630.0), minf(size.y * 0.82, 440.0))
	if title.text in ["Выход", "Новая игра"]:
		panel_size.y = minf(size.y * 0.78, 260.0)
	panel.position = (size - panel_size) * 0.5
	panel.size = panel_size


func _frame(fill: Color, margin: float = 9.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = GOLD
	style.set_border_width_all(1)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(side, margin)
	return style
