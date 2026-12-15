extends Node2D

const SAVE = preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")
const LINES = preload("res://story/forest/clearing_lines.gd")
const Leaks = preload("res://story/forest/cabin_leaks.gd")
const ART = preload("res://story/forest/wreck_art.gd")
const OVERLAY = preload("res://story/street/travel_overlay.gd")
const METER = preload("res://story/forest/sanity_meter.gd")
const CUE = preload("res://story/interaction_cue.gd")
const MARINA = preload("res://story/characters/marina.tscn")
const GLOW = preload("res://assets/lighting/lantern_light.png")
const BREAKING = preload("res://story/forest/wreck_breaking.gdshader")
const PERCEPTION = preload("res://story/forest/perception_audio.gd")
const SPAWN := Vector2(-377, 10)
const REACH := 55.0
const TARGETS := ART.TARGETS
const MARINA_OPENING := [
	["Марина", "Вот ты и пришёл."],
	["Джошуа", "Марина?.."],
	["Марина", "Лили всё поглядывала на дверь. До самого взлёта верила, что ты успеешь."],
]
const CHOICES := ["Прости. Я должен был лететь с вами.", "Эрни вызвал меня. Я не мог уйти.", "Промолчать."]
const REPLIES := [
	"Я тоже тебя ждала, Джош.",
	"Я так ей и сказала. «Папа на работе».",
	"Знаешь, что я ей сказала? «Ещё пять минут».",
]
const LAST_WORDS := [
	["Джошуа", "Где Лили? Ты её слышишь?"],
	["Марина", "Иногда. Когда вода стихает."],
	["Марина", "Не отдавай её им, Джош."],
	["Джошуа", "Кому?"],
	["Марина", "Присядь, Джош. Видишь щель в полу? Лили сразу её заметила."],
]
const WHALE := [
	"Панель шатается. Под ней что-то есть…",
	"Лилин кит. Я вырезал его к её пятилетию. Один плавник так и остался кривым.",
	"Сухой. Как он мог остаться сухим за два года?",
	"На брюшке свежая спираль. Стружка ещё в бороздках. Когда я дарил его Лили, знака не было.",
]
const FLAVOUR := {
	&"door": ["За дверью кто-то дышит. Он ещё там.", "Только не туда."],
	&"hatch": ["Раму перекосило. Этот люк не открыть.", "Заклинило."],
	&"seat": ["Кресло 3А промокло насквозь. А соседнее сухое.", "Всё ещё мокрое."],
	&"window": ["Трещина через всё стекло. А за ней мелькает красный свет.", "Отсюда почти ничего не видно."],
	&"prints": ["Маленькие отпечатки ладоней в грязи. Кто-то полз к креслу 3А.", "Следы ведут к 3А."],
	&"sigil": ["Под краской видны бороздки. Кто-то пытался закрасить спираль.", "Спираль под краской."],
	&"ring": ["Маринино кольцо? Даже царапина на месте…", "Просто язычок от банки."],
}

@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var camera: Camera2D = $Camera
@onready var dialogue = $Dialogue/DialogueUI
@onready var rain: AudioStreamPlayer = $Rain
var focus := 0.0
var art := ART.new()
var overlay := OVERLAY.new()
var meter := METER.new()
var cue := CUE.new()
var affect := ShaderMaterial.new()
var passing := PointLight2D.new()
var marina: CharacterBody2D
var target: StringName = &""
var sanity := 25
var attitude := ""
var flask_drank := false
var busy := true
var marina_seen := false
var has_whale := false
var examined: Dictionary = {}
var window_time := 0.0
var hearing := PERCEPTION.new()


func _ready() -> void:
	var snapshot := SAVE.arrival_snapshot(get_tree(), SAVE.WRECK)
	sanity = clampi(int(snapshot.get("sanity", 25)), 1, 25)
	attitude = snapshot.get("ernie_first_call_attitude", "")
	flask_drank = snapshot.get("flask_drank", false)
	var manual := Manual.take(self, SAVE.WRECK)
	_build_art()
	_make_breaking_layer()
	_add_collision()
	_place_lights()
	player.position = SPAWN - feet.position * player.scale
	player.facing = "right"
	player.set_controls_enabled(false)
	player.get_node("Camera2D").enabled = false
	camera.make_current()
	get_viewport().size_changed.connect(_frame_cabin)
	_frame_cabin()
	add_child(overlay)
	overlay.hint.text = "Найдите выход"
	overlay.hint.hide()
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
	meter.display_sanity(sanity)
	add_child(hearing)
	hearing.attach(meter)
	add_child(cue)
	cue.z_index = -1
	rain.finished.connect(rain.play)
	rain.play()
	if manual.is_empty():
		await _encounter()
	else:
		Manual.place(player, manual)
		await get_tree().physics_frame
		await get_tree().physics_frame
		_set_distortion(0.42)
		if player.test_move(player.global_transform, Vector2.ZERO, null, 0.08, true):
			var aisle := Vector2(clampf(feet.global_position.x, -387.0, 395.0), SPAWN.y)
			player.position += aisle - feet.global_position
		art.revealed = marina_seen
		art.opened = has_whale
		art.ring_known = examined.has(&"ring")
		art.spiral_known = examined.has(&"sigil")
		_redraw_art()
		overlay.hint.text = "Проползите через щель" if has_whale else "Найдите выход"
		overlay.hint.show()
		await overlay.fade_to(0.0, 0.45)
		_set_busy(false)


func _process(delta: float) -> void:
	window_time += delta
	var phase := fposmod(window_time, 8.0)
	passing.position.x = lerpf(-280, 258, phase / 2.6)
	passing.energy = sin(PI * phase / 2.6) * 0.85 if phase < 2.6 else 0.0
	if is_instance_valid(marina):
		marina.modulate.a = 0.88 + sin(window_time * 3.1) * 0.07
	var next: StringName = &"" if busy else _nearest()
	if target != next:
		target = next
		cue.visible = next != &""
		if cue.visible:
			cue.configure(TARGETS[target], 4)
			cue.caption_at.x = clampf(cue.caption_at.x, -448, 448)
	cue.clear_player(feet.global_position, -250.0)


func _unhandled_input(event: InputEvent) -> void:
	if busy or not event.is_action_pressed(&"interact") or event.is_echo():
		return
	var selected := _nearest()
	if selected == &"":
		return
	get_viewport().set_input_as_handled()
	_examine(selected)


func _nearest() -> StringName:
	var best := REACH * REACH
	var nearest := &""
	for id: StringName in TARGETS:
		if id in [&"prints", &"panel", &"ring"] and not marina_seen:
			continue
		# The service gap behind row 3 is narrow. At the wall, inspect the glass.
		if id == &"seat" and feet.global_position.y < TARGETS[&"seat"].position.y:
			continue
		var rect: Rect2 = TARGETS[id]
		var distance := feet.global_position.distance_squared_to(feet.global_position.clamp(rect.position, rect.end))
		if distance < best:
			nearest = id
			best = distance
	return nearest


func _frame_cabin() -> void:
	_focus_on_seat(focus)


func _focus_on_seat(value: float) -> void:
	focus = value
	var ratio := get_viewport_rect().size / (-ART.ORIGIN * 2.0)
	var amount := value * Presentation.motion
	camera.zoom = Vector2.ONE * minf(ratio.x, ratio.y) * (1.0 + 0.22 * amount)
	camera.position = Vector2(9, -51) * amount


func _encounter() -> void:
	await overlay.fade_to(0.0, 0.85)
	await _say(LINES.thoughts(["Тише… Он за дверью."]))
	var flash := create_tween()
	flash.tween_method(_set_distortion, 0.0, 1.0, 0.32)
	flash.tween_interval(0.38)
	flash.tween_method(_set_distortion, 1.0, 0.82, 0.48)
	await flash.finished
	await _say(LINES.thoughts(["Сквозь рёв моторов слышу, как Лили считает вслух. Марина вцепилась в подлокотник.",
		"Но меня здесь не было. Откуда я это помню?"]))
	marina = MARINA.instantiate()
	marina.position = ART.ORIGIN + ART.WET_POSITION + Vector2(60, 48)
	marina.set("initial_pose", &"idle_seated")
	add_child(marina)
	marina.get_node("AnimatedSprite2D").flip_h = true
	marina.z_index = 2
	hearing.set_underwater(true)
	_fade_marina(0.0)
	var appear := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	appear.tween_method(_focus_on_seat, 0.0, 1.0, 1.55)
	appear.tween_method(_fade_marina, 0.0, 1.0, 1.05).set_delay(0.28)
	await appear.finished
	await _say(MARINA_OPENING)
	dialogue.choose(CHOICES)
	var answer: int = await dialogue.choice_selected
	await _say([["Марина", REPLIES[answer]]] + LAST_WORDS)
	var vanish := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	vanish.tween_method(_focus_on_seat, 1.0, 0.0, 1.15)
	vanish.tween_method(_set_distortion, 0.82, 0.42, 1.05)
	vanish.tween_method(_fade_marina, 1.0, 0.0, 0.8)
	await vanish.finished
	hearing.set_underwater(false)
	marina.queue_free()
	marina = null
	marina_seen = true
	CaseJournal.record(&"marina")
	art.revealed = true
	_redraw_art()
	overlay.hint.show()
	_set_busy(false)


func _fade_marina(value: float) -> void:
	if is_instance_valid(marina):
		marina.get_node("AnimatedSprite2D").self_modulate.a = value


func _set_distortion(value: float) -> void:
	affect.set_shader_parameter("intensity", value)


func _examine(id: StringName) -> void:
	_set_busy(true)
	if id == &"panel":
		if has_whale:
			await _say(LINES.thoughts(["Выход только один. Вниз."]))
			await overlay.fade_to(1.0, 1.0)
			var error := SAVE.enter_checkpoint(get_tree(), SAVE.BANK, attitude, sanity, flask_drank)
			if error == OK:
				return
			push_error("Leaving the wreck failed: " + error_string(error))
			await overlay.fade_to(0.0, 0.45)
		else:
			await _say(LINES.thoughts(WHALE))
			has_whale = true
			CaseJournal.record(&"whale")
			art.opened = true
			_redraw_art()
			overlay.hint.text = "Проползите через щель"
	else:
		await _inspect_flavour(id)
	_set_busy(false)


func _inspect_flavour(id: StringName) -> void:
	var lines: Array = FLAVOUR[id]
	if examined.has(id):
		await _say(LINES.thoughts([lines[1]]))
		return
	await _say(LINES.thoughts([lines[0]]))
	examined[id] = true
	if id == &"sigil":
		CaseJournal.record_optional(&"wreck_wall")
		art.spiral_known = true
		_redraw_art()
	elif id == &"prints":
		CaseJournal.record_optional(&"wreck_prints")
	if id == &"ring":
		player.lantern_light.hide()
		await get_tree().create_timer(0.3, false).timeout
		player.lantern_light.show()
		art.ring_known = true
		_redraw_art()
		await _say(LINES.thoughts(["Нет. Ржавый язычок от банки."]))
	if id in [&"ring", &"sigil"]:
		sanity = maxi(1, sanity - 5)
		meter.display_sanity(sanity)


func _set_busy(value: bool) -> void:
	busy = value
	player.set_controls_enabled(not value)
	if value:
		cue.hide()
		target = &""


func _say(lines: Array) -> void:
	dialogue.begin(lines, true, true)
	await dialogue.finished


func _build_art() -> void:
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.z_index = -3
	add_child(art)
	add_child(Leaks.new())


func _redraw_art() -> void:
	art.queue_redraw()


func _make_breaking_layer() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var screen := ColorRect.new()
	affect.shader = BREAKING
	var update_motion := func(): affect.set_shader_parameter("motion_scale", Presentation.motion)
	Presentation.updated.connect(update_motion)
	update_motion.call()
	_set_distortion(0.0)
	screen.material = affect
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _add_collision() -> void:
	var body := StaticBody2D.new()
	add_child(body)
	var bounds := [Rect2(-464, -268, 928, 58), Rect2(-464, 205, 928, 68),
		Rect2(-484, -211, 68, 421), Rect2(419, -211, 67, 421)]
	for point in ART.seat_positions():
		bounds.append(ART.seat_base(point))
	for bag in ART.CASES:
		bounds.append(Rect2(ART.ORIGIN + bag - Vector2(21, 11), Vector2(42, 27)))
	for rect: Rect2 in bounds:
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		var collision := CollisionShape2D.new()
		collision.shape = shape
		collision.position = rect.get_center()
		body.add_child(collision)


func _place_lights() -> void:
	passing.texture = GLOW
	passing.position = Vector2(-279, -196)
	passing.color = Color("#e45562")
	passing.texture_scale = 1.65
	add_child(passing)
	for point in [Vector2(20, -160), Vector2(365, 92), Vector2(-380, 18)]:
		var light := PointLight2D.new()
		light.texture = GLOW
		light.texture_scale = 1.4
		light.energy = 0.35
		light.color = Color("#b3a1bb")
		light.position = point
		add_child(light)
