extends VBoxContainer

const UI = preload("res://menu/interface_style.gd")
const SAMPLE := "Посвети сбоку, тогда увидишь."

var text_mode := Button.new()
var motion_slider := HSlider.new()
var preview: Label
var amount: Label
var status: Label
var apply := Button.new()
var reset := Button.new()
var sample_clock := 0.0
var include_title := true


func _ready() -> void:
	add_theme_constant_override("separation", 13)
	if include_title:
		add_child(UI.label("ДОСТУПНОСТЬ", 27, UI.GOLD))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	UI.scrollbar(scroll)
	var form := VBoxContainer.new()
	form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_theme_constant_override("separation", 10)
	scroll.add_child(form)

	var text_content := _section(form)
	_add_row(text_content, "Текст диалогов", text_mode)
	UI.button(text_mode)
	text_mode.toggle_mode = true
	text_mode.custom_minimum_size.x = 160
	text_mode.toggled.connect(_preview_text)
	text_content.add_child(_description("Весь текст реплики появляется сразу. Автоматические сцены оставляют время на чтение."))
	var sample_box := PanelContainer.new()
	sample_box.add_theme_stylebox_override("panel", UI.frame(Color("#101216"), Color("#514739"), 10.0))
	text_content.add_child(sample_box)
	preview = UI.label(SAMPLE, 17, UI.GOLD)
	preview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sample_box.add_child(preview)

	var motion_content := _section(form)
	amount = UI.label("", 18, UI.GOLD)
	amount.custom_minimum_size.x = 72
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_add_row(motion_content, "Искажения экрана", amount)
	motion_slider.max_value = 100
	motion_slider.step = 5
	motion_slider.custom_minimum_size.y = 27
	motion_slider.tooltip_text = "Стрелки влево и вправо изменяют интенсивность"
	UI.slider(motion_slider)
	motion_slider.value_changed.connect(_display_motion)
	motion_content.add_child(motion_slider)
	motion_content.add_child(_description("Уменьшает дрожание и изгиб изображения. При 0% искажения отключаются, цветовые признаки рассудка сохраняются."))

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	add_child(footer)
	status = UI.label("", 15, UI.MUTED)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	footer.add_child(status)
	_add_button(footer, reset, "По умолчанию", _reset_draft)
	_add_button(footer, apply, "Применить", _apply)
	reload()


func reload() -> void:
	text_mode.set_pressed_no_signal(Presentation.instant_text)
	motion_slider.set_value_no_signal(roundi(Presentation.motion * 100.0))
	_preview_text(text_mode.button_pressed)
	_display_motion(motion_slider.value)
	status.text = ""


func focus_first() -> void:
	text_mode.grab_focus()


func _process(delta: float) -> void:
	if not is_visible_in_tree() or text_mode.button_pressed:
		return
	sample_clock = fposmod(sample_clock + delta, 3.7)
	preview.visible_characters = floori(sample_clock * 19.0)


func _preview_text(enabled: bool) -> void:
	text_mode.text = "Мгновенно" if enabled else "Постепенно"
	sample_clock = 0.0
	preview.visible_characters = -1 if enabled else 0
	if status != null:
		status.text = ""


func _display_motion(value: float) -> void:
	amount.text = "%d%%" % roundi(value)
	if status != null:
		status.text = ""


func _reset_draft() -> void:
	text_mode.button_pressed = false
	motion_slider.value = 100.0


func _apply() -> void:
	Presentation.set_preferences(text_mode.button_pressed, motion_slider.value / 100.0)
	var error := Presentation.save_preferences()
	status.text = "Настройки сохранены" if error == OK else "Не удалось сохранить настройки"


func _section(parent: VBoxContainer) -> VBoxContainer:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.frame(Color("#202023"), Color("#544639"), 13.0))
	parent.add_child(frame)
	var section := VBoxContainer.new()
	section.add_theme_constant_override("separation", 7)
	frame.add_child(section)
	return section


func _add_row(parent: VBoxContainer, title: String, control: Control) -> void:
	var row := HBoxContainer.new()
	var name_label := UI.label(title, 20)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	row.add_child(control)
	parent.add_child(row)


func _add_button(parent: HBoxContainer, control: Button, caption: String, action: Callable) -> void:
	control.text = caption
	UI.button(control)
	control.pressed.connect(action)
	parent.add_child(control)


func _description(value: String) -> Label:
	var result := UI.label(value, 16, UI.MUTED)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result
