extends Node2D

const Detail = preload("res://story/surface_detail.gd")

const Lines = preload("res://story/ernie_call_lines.gd")
const Save = preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")
const Patrol = preload("res://story/street/patrol_officer.gd")
const TravelOverlay = preload("res://story/street/travel_overlay.gd")
const Cue = preload("res://story/interaction_cue.gd")
const OUTLINE = preload("res://story/interaction_outline.gdshader")
const GLOW = preload("res://assets/lighting/lantern_light.png")
const PIXEL_FONT = preload("res://assets/fonts/LanaPixel.ttf")
const CABINETS := [Rect2(-363, -213, 69, 86), Rect2(-290, -213, 69, 86)]
const BENCH := Rect2(294, 90, 78, 110)
const SIDE_DESK := Rect2(220, -175, 140, 55)
const DESK_POSITION := Vector2(0, 80)

@onready var ernie: AnimatedSprite2D = $Ernie
@onready var player = $Joshua
@onready var dialogue = $UI/DialogueUI
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var camera: Camera2D = $Joshua/Camera2D
@onready var station_bounds: StaticBody2D = $StationBounds

var overlay := TravelOverlay.new()
var cue := Cue.new()
var ernie_outline := ShaderMaterial.new()
var patrols: Array[Node2D] = []
var attitude := ""
var waiting_for_joshua := false


func _ready() -> void:
	var manual := Manual.take(self, Save.AFTER_CALL)
	attitude = get_tree().root.get_meta(Save.CALL_ATTITUDE_META, Save.latest_snapshot().get("ernie_first_call_attitude", ""))
	if get_tree().root.has_meta(Save.CALL_ATTITUDE_META):
		get_tree().root.remove_meta(Save.CALL_ATTITUDE_META)
	player.facing = "up"
	player.set_controls_enabled(false)
	camera.top_level = true
	camera.global_position = Vector2(0, 9)
	camera.zoom = Vector2(1.10, 1.10)
	camera.reset_smoothing()
	_add_ceiling_light(Vector2(-164, -55), 0.44)
	_add_ceiling_light(Vector2(149, -92), 0.43)
	for cabinet in CABINETS:
		_add_obstacle(cabinet)
	_add_obstacle(BENCH)
	_add_obstacle(SIDE_DESK)
	_add_obstacle(Rect2(-24, -55, 48, 22))
	ernie_outline.shader = OUTLINE
	add_child(cue)
	cue.show_border = false
	cue.configure(Rect2(ernie.position - Vector2(24, 51), Vector2(48, 90)))
	_add_officer(PackedVector2Array([Vector2(-330, 104), Vector2(-330, -115), Vector2(-212, -117), Vector2(-212, 104)]),
		Color("#344151"), 34.0)
	_add_officer(PackedVector2Array([Vector2(235, 152), Vector2(234, 17), Vector2(337, 19), Vector2(240, 60)]),
		Color("#3d4756"), 43.0)
	_add_officer(PackedVector2Array([Vector2(153, -143), Vector2(-140, -153), Vector2(-147, -87), Vector2(150, -96)]),
		Color("#344253"), 30.0)
	add_child(overlay)
	overlay.hint.text = "Поговорите с Эрни"
	overlay.hint.hide()
	await overlay.fade_to(0.0, 1.0)
	Manual.place(player, manual)
	waiting_for_joshua = manual.is_empty() or manual.get("progress", {}).get("waiting") == true
	overlay.hint.visible = waiting_for_joshua
	player.set_controls_enabled(true)


func capture_manual_progress() -> Dictionary:
	return {"waiting": waiting_for_joshua}


func _process(_delta: float) -> void:
	var nearby := _near_ernie()
	cue.visible = nearby
	ernie.material = ernie_outline if nearby else null


func _near_ernie() -> bool:
	return waiting_for_joshua and feet.global_position.distance_squared_to(DESK_POSITION) < 64.0 * 64.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _near_ernie():
		get_viewport().set_input_as_handled()
		_greet_ernie()


func _greet_ernie() -> void:
	waiting_for_joshua = false
	cue.hide()
	ernie.material = null
	overlay.hint.hide()
	player.facing = "up"
	player.set_controls_enabled(false)
	dialogue.begin([
		["Эрни", "Ну как дорога, Джош?"],
		["Джошуа", "Доехал. Чуть мимо не проехал. У вас на парковке темно."],
		["Эрни", "Знаю. Я ещё весной заявку подавал. Кофе будешь?"],
		["Джошуа", "Если всё ещё варишь ты, то нет."],
		["Эрни", Lines.station_greeting(attitude)],
		["Джошуа", "Давай начнём с того, кто их нашёл."],
	], true)
	await dialogue.finished
	player.set_controls_enabled(true)


func _add_officer(path: PackedVector2Array, uniform: Color, speed: float) -> void:
	var officer := Patrol.new()
	officer.points = path
	officer.position = path[0]
	officer.coat = uniform
	officer.speed = speed
	if patrols.size() % 2 == 1:
		officer.skin = Color("#825d4d")
	add_child(officer)
	patrols.append(officer)


func _add_ceiling_light(at: Vector2, power: float) -> void:
	var light := PointLight2D.new()
	light.position = at
	light.texture = GLOW
	light.texture_scale = 1.28
	light.color = Color("#d6e3f1")
	light.energy = power
	add_child(light)


func _add_obstacle(rect: Rect2) -> void:
	var collider := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	collider.shape = rectangle
	collider.position = rect.get_center()
	station_bounds.add_child(collider)


func _draw() -> void:
	draw_rect(Rect2(-420, -270, 840, 560), Color("#352f2c"))
	for y in range(-250, 280, 28):
		for x in range(-406, 410, 48):
			var shade := Color("#464447") if (floori(x / 48.0) + floori(y / 28.0)) % 2 == 0 else Color("#3f3d41")
			draw_rect(Rect2(x, y, 46, 26), shade)
	Detail.scatter(self,Rect2(-381,-211,753,464),"room",590)
	Detail.scatter(self,Rect2(-346,70,661,163),"wet",4)
	draw_rect(Rect2(-420, -270, 840, 44), Color("#242833"))
	draw_rect(Rect2(-420, -229, 840, 6), Color("#65503c"))
	draw_rect(Rect2(-190, -26, 380, 61), Color("#271f22"))
	draw_rect(Rect2(-184, -26, 368, 48), Color("#634438"))
	draw_rect(Rect2(-174, -20, 348, 4), Color("#896048"))
	for x in [-120, 85]:
		draw_rect(Rect2(x, -12, 28, 20), Color("#a29879"))
		draw_rect(Rect2(x + 4, -8, 19, 2), Color("#655d4f"))
		draw_rect(Rect2(x + 4, -3, 15, 2), Color("#655d4f"))
	for bounds in [Rect2(-420, -270, 840, 44), Rect2(-420, 262, 840, 32),
			Rect2(-420, -270, 28, 560), Rect2(392, -270, 28, 560), Rect2(-190, -26, 380, 61)]:
		# Collisions are installed in the scene, aligned to this artwork.
		draw_rect(bounds, Color("#241f26"), false, 3)


	draw_rect(Rect2(-392, -225, 784, 13), Color("#252631"))
	for x in [-177, 164]:
		draw_rect(Rect2(x - 22, -229, 44, 5), Color("#8f9397"))
		draw_rect(Rect2(x - 15, -224, 30, 3), Color("#c7bd9c"))
	draw_rect(Rect2(-78, -239, 156, 19), Color("#181d28"))
	draw_string(PIXEL_FONT, Vector2(-68, -225), "ДЕЖУРНАЯ ЧАСТЬ", HORIZONTAL_ALIGNMENT_CENTER, 136, 14, Color("#d3cbb3"))

	for cabinet in CABINETS:
		draw_rect(cabinet.grow(2), Color("#1e222b"))
		draw_rect(cabinet, Color("#45515a"))
		for y in [12, 36, 60]:
			var drawer := Rect2(cabinet.position + Vector2(5, y), Vector2(cabinet.size.x - 10, 19))
			draw_rect(drawer, Color("#363d49"))
			draw_rect(Rect2(drawer.get_center() - Vector2(7, 2), Vector2(14, 4)), Color("#807c6c"))
	draw_rect(SIDE_DESK.grow(3), Color("#28242a"))
	draw_rect(SIDE_DESK, Color("#54413b"))
	draw_rect(Rect2(SIDE_DESK.position + Vector2(7, 4), Vector2(124, 4)), Color("#80604c"))
	draw_rect(Rect2(307, -157, 39, 25), Color("#28313d"))
	draw_rect(Rect2(313, -153, 27, 13), Color("#4f6062"))
	draw_rect(Rect2(240, -161, 36, 23), Color("#8b826c"))
	draw_rect(Rect2(245, -157, 24, 8), Color("#514d45"))

	draw_rect(BENCH.grow(3), Color("#27262d"))
	draw_rect(BENCH, Color("#443832"))
	for x in [5, 23, 41, 59]:
		draw_rect(Rect2(BENCH.position + Vector2(x, 4), Vector2(13, 101)), Color("#6c5243"))
	draw_rect(Rect2(-16, -15, 15, 16), Color("#2e383e"))
	draw_rect(Rect2(-14, -14, 11, 9), Color("#897c69"))
	draw_rect(Rect2(43, -12, 11, 11), Color("#b1ab94"))
	draw_rect(Rect2(54, -10, 3, 6), Color("#a29c8a"))
	draw_rect(Rect2(-62, 208, 124, 48), Color("#292832"))
	draw_rect(Rect2(-57, 213, 114, 39), Color("#3e3a42"))
	for x in range(-50, 54, 8):
		draw_rect(Rect2(x, 215, 2, 35), Color("#49434a"))
	draw_rect(Rect2(-64, 258, 128, 9), Color("#625c56"))
	draw_rect(Rect2(-62, 266, 124, 17), Color("#222330"))
