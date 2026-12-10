extends Node2D

const SAVE = preload("res://story/checkpoint_store.gd")
const LINES = preload("res://story/forest/clearing_lines.gd")
const ART = preload("res://story/forest/wreck_art.gd")
const OVERLAY = preload("res://story/street/travel_overlay.gd")
const METER = preload("res://story/forest/sanity_meter.gd")
const CUE = preload("res://story/interaction_cue.gd")
const MARINA = preload("res://story/characters/marina.tscn")
const GLOW = preload("res://assets/lighting/lantern_light.png")
const BREAKING = preload("res://story/forest/wreck_breaking.gdshader")
const PERCEPTION = preload("res://story/forest/perception_audio.gd")
const SPAWN := Vector2(-324, 111)
const REACH := 55.0
const TARGETS := {
	&"door": Rect2(-438, 84, 67, 93), &"hatch": Rect2(382, -67, 47, 91),
	&"seat": Rect2(-106, -147, 80, 78), &"window": Rect2(39, -224, 50, 38),
	&"prints": Rect2(-139, -14, 255, 49), &"panel": Rect2(306, -56, 68, 114),
	&"sigil": Rect2(253, -226, 53, 22), &"ring": Rect2(-255, 73, 81, 91),
}
const MARINA_OPENING := [
	["Марина", "Ты пришёл."], ["Джошуа", "Тебя здесь нет. Тебя здесь нет."],
	["Марина", "Ты не был в самолёте, Джош. Ты должен был быть в самолёте."],
]
const CHOICES := ["Я знаю. Прости.", "Эрни вызвал меня. У меня было дело.", "Промолчать."]
const REPLIES := ["«Прости» говорят те, кто не промок.", "У тебя всегда было дело.", "Ты так и не смог это сказать."]
const LAST_WORDS := [
	["Марина", "Там так громко. Вода ни на минуту не замолкает."],
	["Джошуа", "Где Лили? Марина. Где она?"],
	["Марина", "Не отдавай её им."],
	["Марина", "Посмотри вниз, Джош. Посмотри, как смотрела бы она."],
]
const WHALE := [
	"Под ногами шатается панель. Из щели тянет холодом.",
	"Что-то застряло внизу. Дерево, гладкое от прикосновений.",
	"Кит. Я вырезал его на её пятый день рождения. Левой рукой, кое-как. Она всё равно его любила.",
	"Он сухой. Два года в разбитом самолёте под дождём, а он сухой.",
	"На брюшке свежий надрез. Спираль.",
	"Кто-то держал его совсем недавно. Лили?..",
]
const FLAVOUR := {
	&"door": ["Он ещё снаружи. Через щель слышно, как он дышит.", "Только не туда."],
	&"hatch": ["Задний люк заклинило при ударе. С моей стороны его не открыть.", "Заклинило."],
	&"seat": ["Сиденье насквозь мокрое. Вокруг всё сухо.", "Всё ещё мокрое."],
	&"window": ["Трещина через всё стекло. Как на фотографии у меня на столе.", "Треснуло."],
	&"prints": ["Следы ладоней. Маленькие, в сырой грязи. Ведут к месту 3А.", "Маленькие ладони. В сторону 3А."],
	&"sigil": ["На стене спираль, а поверх неё слой краски. Кто стал бы закрашивать её здесь?", "Спираль под краской."],
	&"ring": ["Тонкое золотое кольцо. Царапина там, где она прищемила его дверцей…", "Всего лишь язычок от банки."],
}

@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var camera: Camera2D = $Camera
@onready var dialogue = $Dialogue/DialogueUI
@onready var rain: AudioStreamPlayer = $Rain
var art := ART.new()
var view: SubViewport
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
	_build_art()
	_make_breaking_layer()
	_add_collision()
	_place_lights()
	player.position = SPAWN - feet.position * player.scale
	player.facing = "right"
	player.set_controls_enabled(false)
	player.get_node("Camera2D").enabled = false
	camera.make_current()
	add_child(overlay)
	overlay.hint.text = "Найдите выход"
	overlay.hint.hide()
	overlay.add_child(meter)
	overlay.move_child(meter, overlay.black.get_index())
	meter.display_sanity(sanity)
	add_child(hearing)
	hearing.attach(meter)
	add_child(cue)
	rain.finished.connect(rain.play)
	rain.play()
	await _encounter()


func _process(delta: float) -> void:
	window_time += delta
	var phase := fposmod(window_time, 8.0)
	passing.position.x = lerpf(-280, 258, phase / 2.6)
	passing.energy = sin(PI * phase / 2.6) * 0.85 if phase < 2.6 else 0.0
	if is_instance_valid(marina):
		marina.modulate.a = 0.76 + sin(window_time * 10.25) * 0.08 + sin(window_time * 3.1) * 0.05
	var next: StringName = &"" if busy else _nearest()
	if target == next:
		return
	target = next
	cue.visible = next != &""
	if cue.visible:
		cue.configure(TARGETS[target], 4)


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
		if id in [&"prints", &"panel"] and not marina_seen:
			continue
		var rect: Rect2 = TARGETS[id]
		var distance := feet.global_position.distance_squared_to(feet.global_position.clamp(rect.position, rect.end))
		if distance < best:
			nearest = id
			best = distance
	return nearest


func _encounter() -> void:
	await overlay.fade_to(0.0, 0.85)
	await _say(LINES.thoughts(["Внутри. Дверь закрылась. Не дыши."]))
	var flash := create_tween()
	flash.tween_method(_set_distortion, 0.0, 1.0, 0.32)
	flash.tween_interval(0.38)
	flash.tween_method(_set_distortion, 1.0, 0.82, 0.48)
	await flash.finished
	await _say(LINES.thoughts(["Рёв двигателя. Марина вцепилась в подлокотник. Лили считает вслух.",
		"Меня не было в самолёте. Откуда я это помню?"]))
	marina = MARINA.instantiate()
	marina.position = Vector2(-65, -76)
	marina.set("initial_pose", &"idle_seated")
	add_child(marina)
	marina.z_index = 2
	hearing.set_underwater(true)
	await get_tree().create_timer(0.65, false).timeout
	await _say(MARINA_OPENING)
	dialogue.choose(CHOICES)
	var answer: int = await dialogue.choice_selected
	await _say([["Марина", REPLIES[answer]]] + LAST_WORDS)
	var vanish := create_tween()
	vanish.tween_method(_fade_marina, 1.0, 0.0, 0.45)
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
		marina.self_modulate.a = value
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
	elif id == &"prints":
		CaseJournal.record_optional(&"wreck_prints")
	if id == &"ring":
		player.lantern_light.hide()
		await get_tree().create_timer(0.3, false).timeout
		player.lantern_light.show()
		art.ring_known = true
		_redraw_art()
		await _say(LINES.thoughts(["Нет. Это язычок от банки. Ржавый насквозь.", "Соберись, Джош."]))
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
	view = SubViewport.new()
	view.size = Vector2i(620, 370)
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	art.position = Vector2(view.size) * 0.5
	art.scale = Vector2(0.5, 0.5)
	view.add_child(art)
	var background := Sprite2D.new()
	background.texture = view.get_texture()
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.scale = Vector2(2, 2)
	background.z_index = -3
	add_child(background)


func _redraw_art() -> void:
	art.queue_redraw()
	view.render_target_update_mode = SubViewport.UPDATE_ONCE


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
	var bounds := [Rect2(-464, -270, 928, 74), Rect2(-464, 196, 928, 77),
		Rect2(-484, -199, 77, 399), Rect2(406, -199, 77, 399)]
	bounds.append_array(ART.SEATS)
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
	for point in [Vector2(-96, -99), Vector2(299, 8), Vector2(-330, 100)]:
		var light := PointLight2D.new()
		light.texture = GLOW
		light.texture_scale = 1.4
		light.energy = 0.35
		light.color = Color("#b3a1bb")
		light.position = point
		add_child(light)
