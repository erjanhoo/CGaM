extends Control

signal finished
signal line_started
signal choice_selected(index: int)

const CALL_PUNCTUATION := {",": 0.14, ":": 0.20, ";": 0.22, ".": 0.32,
	"?": 0.38, "!": 0.30, "…": 0.65, "—": 0.25, "\n": 0.20}
const PROLOGUE_PUNCTUATION := {",": 0.17, ".": 0.32}
const SPEAKER_COLORS := {
	"Сайлас": Color("#9dcecb"),
	"Крофт": Color("#dd827c"),
	"Джошуа": Color("#97c8f4"),
	"Эрни": Color("#f0c381"),
	"Марина": Color("#e9aadb"),
	"Лилит": Color("#a6dfbf"),
	"Хелен": Color("#b7c9a3"),
	"Брандт": Color("#b2bbeb"),
	"Дана": Color("#edaa91"),
	"Диспетчер": Color("#a1b9b6"),
}
const DEFAULT_SPEAKER_COLOR := Color("#e1e8f5")
const DIALOGUE_IVORY := Color("#fff9ef")
const CHOICE_HEIGHT := 39.0
const TRANSCRIPT_LINE = preload("res://story/dialogue_line.tscn")
const HoldButton = preload("res://story/hold_to_skip.gd")
const UI = preload("res://menu/interface_style.gd")

@export_range(8.0, 60.0, 1.0) var characters_per_second: float = 20.0
@export_range(0.5, 1.0, 0.05) var line_pause_seconds: float = 0.75
@export var call_character_seconds: float = 0.028
@export var call_timing_variation: float = 0.002
@export_range(0.06, 0.4, 0.01) var beep_interval: float = 0.07

@onready var card: PanelContainer = %Card
@onready var scroll: ScrollContainer = %Scroll
@onready var transcript: VBoxContainer = %Transcript
@onready var typing_sound: AudioStreamPlayer = %TypingSound

var lines: Array = []
var line_index: int = 0
var body: Label
var character_time: float = 0.0
var pause_remaining: float = 0.0
var beep_cooldown: float = 0.0
var scroll_tween: Tween
var follow_latest := true
var manual: bool = false
var single_card := false
var scripted_pause: bool = false
var line_complete: bool = false
var options: Dictionary
var hidden_pause_seconds := 0.0
var character_interval: float
var choice_buttons: Array[Button] = []
var formatting := RegEx.new()
var inner_voice_font := FontVariation.new()
var field_prompt := Label.new()
var skip_button := HoldButton.new()


func _ready() -> void:
	inner_voice_font.base_font = card.get_theme_font("font", "Label")
	inner_voice_font.variation_transform = Transform2D(Vector2.RIGHT, Vector2(0.18, 1), Vector2.ZERO)
	formatting.compile(r"\[/?[A-Za-z][^\[\]\r\n]*\]")
	add_child(field_prompt)
	field_prompt.anchor_left = 0.13
	field_prompt.anchor_right = 0.87
	field_prompt.anchor_top = 0.98
	field_prompt.anchor_bottom = 0.98
	field_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	field_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field_prompt.add_theme_font_override("font", inner_voice_font.base_font)
	field_prompt.add_theme_font_size_override("font_size", 15)
	field_prompt.add_theme_color_override("font_color", Color("#f2d9b1"))
	field_prompt.add_theme_color_override("font_outline_color", Color("#15121a"))
	field_prompt.add_theme_constant_override("outline_size", 5)
	field_prompt.hide()
	add_child(skip_button)
	skip_button.text = "Backspace  •  Пропустить"
	skip_button.hold_seconds = 0.9
	skip_button.tooltip_text = "Удерживайте Backspace или кнопку, чтобы пропустить оставшиеся реплики."
	skip_button.theme = card.theme
	skip_button.add_theme_font_size_override("font_size", 15)
	skip_button.focus_mode = Control.FOCUS_NONE
	skip_button.anchor_left = card.anchor_left
	skip_button.anchor_right = card.anchor_left
	skip_button.anchor_top = 0.98
	skip_button.anchor_bottom = 0.98
	skip_button.completed.connect(_skip_block)
	skip_button.hide()
	UI.scrollbar(scroll)
	var bar := scroll.get_v_scroll_bar()
	bar.changed.connect(_follow_latest_line)
	bar.value_changed.connect(_follow_at_bottom)
	bar.gui_input.connect(_on_scrollbar_input)
	transcript.minimum_size_changed.connect(_fit_manual_card, CONNECT_DEFERRED)
	resized.connect(_fit_manual_card)
	set_process(false)


func begin(dialogue: Array, phone_call: bool = false, field_dialogue: bool = false) -> void:
	_clear_rows()
	manual = phone_call
	single_card = field_dialogue
	follow_latest = true
	scroll.follow_focus = false
	lines = dialogue
	line_index = 0

	var anchor := 0.98 if phone_call else 0.53
	card.anchor_top = anchor
	card.anchor_bottom = anchor
	card.offset_top = -135.0 if single_card else (-243.0 if phone_call else -143.0)
	card.offset_bottom = -12.0 if phone_call else 143.0
	if phone_call:
		card.remove_theme_stylebox_override("panel")
	else:
		card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	show()
	_add_line()
	skip_button.visible = manual and lines.size() > 1
	_fit_manual_card()
	set_process(true)


func cancel() -> void:
	set_process(false)
	skip_button.hide()
	typing_sound.stop()
	_clear_rows()
	hide()


func choose(captions: Array) -> void:
	skip_button.hide()
	_clear_rows()
	scroll.follow_focus = true
	show()
	card.show()
	for caption in captions:
		var button := Button.new()
		button.text = caption
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 24)
		button.custom_minimum_size.y = CHOICE_HEIGHT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.pressed.connect(_select_choice.bind(choice_buttons.size()))
		choice_buttons.append(button)
		transcript.add_child(button)
	if not choice_buttons.is_empty():
		choice_buttons[0].grab_focus.call_deferred()
	_fit_manual_card()
	_update_field_prompt("↑ ↓  Выбор    " + ("E" if single_card else "Enter") + "  Подтвердить")


func _select_choice(index: int) -> void:
	if choice_buttons.is_empty():
		return
	cancel()
	choice_selected.emit(index)


func _clear_rows() -> void:
	choice_buttons.clear()
	if scroll_tween and scroll_tween.is_running():
		scroll_tween.kill()
	for row in transcript.get_children():
		transcript.remove_child(row)
		row.queue_free()
	scroll.scroll_vertical = 0
	card.show()


func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and choice_buttons.is_empty() and _scroll_history(event):
		get_viewport().set_input_as_handled()
		return
	if is_visible_in_tree() and skip_button.is_visible_in_tree() and event.is_action("skip_dialogue"):
		if event.is_action_pressed("skip_dialogue"):
			skip_button.start_hold(&"keyboard")
		elif event.is_action_released("skip_dialogue"):
			skip_button.release_hold(&"keyboard")
		get_viewport().set_input_as_handled()
		return
	var field_accept := single_card and event.is_action_pressed("interact")
	if not choice_buttons.is_empty() and (field_accept or event.is_action("ui_accept")) and event.is_echo():
		get_viewport().set_input_as_handled()
		return
	if not choice_buttons.is_empty() and field_accept:
		var selected := choice_buttons.find(get_viewport().gui_get_focus_owner())
		if selected >= 0:
			get_viewport().set_input_as_handled()
			_select_choice(selected)
		return
	if not (visible and is_processing() and manual) or not (field_accept or event.is_action_pressed("ui_accept")):
		return
	var key := event as InputEventKey
	if not field_accept and (key == null or key.keycode not in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]):
		return
	get_viewport().set_input_as_handled()
	if line_complete:
		if not scripted_pause:
			_advance()
	else:
		_complete_line()


func _process(delta: float) -> void:
	if line_complete:
		if not manual or scripted_pause:
			pause_remaining -= delta
			if hidden_pause_seconds > 0.0 and pause_remaining <= hidden_pause_seconds:
				card.hide()
			if pause_remaining <= 0.0:
				_advance()
		return

	character_time += delta
	beep_cooldown -= delta
	var next_count := body.visible_characters
	while character_time >= character_interval and next_count < body.text.length():
		character_time -= character_interval
		var punctuation := body.text[next_count]
		var step := 1
		if manual and body.text.substr(next_count, 3) == "...":
			punctuation = "…"
			step = 3
		next_count += step
		if next_count < body.text.length():
			var defaults := CALL_PUNCTUATION if manual else PROLOGUE_PUNCTUATION
			var overrides: Dictionary = options.get("punctuation", {})
			character_time -= float(overrides.get(punctuation, defaults.get(punctuation, 0.0)))
		_set_character_interval()

	var newly_typed := body.text.substr(body.visible_characters, next_count - body.visible_characters)
	body.visible_characters = next_count
	if beep_cooldown <= 0.0 and not newly_typed.strip_edges().is_empty():
		typing_sound.play()
		beep_cooldown = beep_interval
	if next_count == body.text.length():
		_complete_line(false)


func _complete_line(skip_sound: bool = true) -> void:
	body.visible_characters = body.text.length()
	line_complete = true
	scripted_pause = options.has("pause")
	_update_field_prompt("E  Далее" if not scripted_pause else "")
	pause_remaining = float(options.get("pause", line_pause_seconds))
	if skip_sound or options.get("hide", false):
		typing_sound.stop()
	if options.get("hide", false):
		hidden_pause_seconds = pause_remaining
		pause_remaining += float(options.get("before_hide", 0.55))


func _advance() -> void:
	line_index += 1
	if line_index == lines.size():
		skip_button.hide()
		typing_sound.stop()
		set_process(false)
		hide()
		finished.emit()
	else:
		if manual:
			follow_latest = true
		_add_line()


func _skip_block() -> void:
	if not is_visible_in_tree() or not is_processing() or not skip_button.is_visible_in_tree():
		return
	line_index = lines.size() - 1
	_advance()


func _add_line() -> void:
	card.show()
	if transcript.get_child_count() > 0:
		transcript.get_child(-1).modulate = Color(0.87, 0.88, 0.91)
	var row: VBoxContainer = TRANSCRIPT_LINE.instantiate()
	var speaker: Label = row.get_node("Speaker")
	var line: Array = lines[line_index]
	speaker.text = line[0]
	var speaker_color: Color = SPEAKER_COLORS.get(speaker.text, DEFAULT_SPEAKER_COLOR)
	speaker.add_theme_color_override("font_color", speaker_color)
	body = row.get_node("Body")
	if single_card:
		body.add_theme_font_size_override("font_size", 28)
	body.add_theme_color_override("font_color", DIALOGUE_IVORY.lerp(speaker_color, 0.32))
	if line.size() > 2 and line[2].get("thought", false):
		body.add_theme_font_override("font", inner_voice_font)
	body.text = formatting.sub(line[1], "", true).replace("​", "").replace("⁠", "")
	body.visible_characters = 0
	transcript.add_child(row)
	options = line[2] if line.size() > 2 else {}
	line_complete = false
	scripted_pause = false
	hidden_pause_seconds = 0.0
	character_time = 0.0
	beep_cooldown = 0.0
	_set_character_interval()
	_update_field_prompt("E  Показать текст")
	line_started.emit()
	if Presentation.instant_text:
		_complete_line()
		if not manual:
			pause_remaining += float(body.text.length()) / characters_per_second


func _update_field_prompt(caption: String) -> void:
	field_prompt.visible = manual and (single_card or not choice_buttons.is_empty()) and not caption.is_empty()
	field_prompt.text = caption
	field_prompt.offset_top = card.offset_top - 25.0
	field_prompt.offset_bottom = card.offset_top - 3.0


func _fit_manual_card() -> void:
	if not manual or not is_visible_in_tree():
		return
	var width_margin := 0.06 if size.x < 920.0 else 0.13
	card.anchor_left = width_margin
	card.anchor_right = 1.0 - width_margin
	field_prompt.anchor_left = card.anchor_left
	field_prompt.anchor_right = card.anchor_right
	skip_button.anchor_left = card.anchor_left
	skip_button.anchor_right = card.anchor_left
	var choices := not choice_buttons.is_empty()
	var preferred := transcript.get_combined_minimum_size().y + 38.0
	var limit := size.y * (0.53 if choices else 0.41)
	if not single_card and not choices:
		preferred = 243.0
	card.offset_top = -minf(maxf(118.0, preferred), limit)
	skip_button.offset_top = card.offset_top - 37.0
	skip_button.offset_bottom = card.offset_top - 7.0
	field_prompt.offset_top = card.offset_top - 25.0
	field_prompt.offset_bottom = card.offset_top - 3.0


func _set_character_interval() -> void:
	var base: float = options.get("character_seconds", call_character_seconds if manual else 1.0 / characters_per_second)
	var variation := call_timing_variation if manual else 0.0
	character_interval = maxf(0.003, base + randf_range(-variation, variation))


func _follow_latest_line() -> void:
	if not visible or not follow_latest or not choice_buttons.is_empty():
		return
	var bar := scroll.get_v_scroll_bar()
	var target := maxf(0.0, bar.max_value - bar.page)
	if is_equal_approx(bar.value, target):
		return
	if scroll_tween and scroll_tween.is_running():
		scroll_tween.kill()
	scroll_tween = create_tween()
	scroll_tween.tween_property(bar, "value", target, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _scroll_history(event: InputEvent) -> bool:
	var direction := 0
	var distance := 0.0
	if event.is_action_pressed("ui_page_up", true) or event.is_action_pressed("ui_page_down", true):
		direction = -1 if event.is_action_pressed("ui_page_up", true) else 1
		distance = scroll.size.y * 0.8
	elif event is InputEventMouseButton and event.pressed and scroll.get_global_rect().has_point(event.position):
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			direction = -1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1
			distance = 54.0 * maxf(1.0, event.factor)
	var bar := scroll.get_v_scroll_bar()
	if direction == 0 or bar.max_value <= bar.page:
		return false
	_stop_following()
	bar.value += direction * distance
	_follow_at_bottom(bar.value)
	return true


func _on_scrollbar_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_stop_following()


func _stop_following() -> void:
	follow_latest = false
	if scroll_tween and scroll_tween.is_running():
		scroll_tween.kill()


func _follow_at_bottom(value: float) -> void:
	var bar := scroll.get_v_scroll_bar()
	if is_equal_approx(value, bar.max_value - bar.page):
		follow_latest = true
