extends Node2D

const Layout = preload("res://story/street/street_layout.gd")
const StreetArt = preload("res://story/street/street_art.gd")
const HomeExterior = preload("res://story/street/home_exterior.gd")
const Patrol = preload("res://story/street/patrol_officer.gd")
const TravelOverlay = preload("res://story/street/travel_overlay.gd")
const Cue = preload("res://story/interaction_cue.gd")
const Manual = preload("res://story/manual_save.gd")
const GLOW = preload("res://assets/lighting/lantern_light.png")
const CLEARING := "res://story/forest/hollow_oak.tscn"
const STATION_INTERIOR := "res://story/police_station.tscn"

@export var station := false
@export var drive_seconds := 1.45
@onready var player = $Joshua
@onready var feet: CollisionShape2D = $Joshua/CollisionShape2D
@onready var camera: Camera2D = $Joshua/Camera2D

var overlay := TravelOverlay.new()
var cue := Cue.new()
var busy := true
var patrols: Array[Node2D] = []
var working_lights: Array[PointLight2D] = []
var exterior: HomeExterior


func _ready() -> void:
	var manual := Manual.take(self, &"after_call")
	player.set_controls_enabled(false)
	player.facing = "down"
	add_child(cue)
	if station:
		_setup_station()
	else:
		exterior = HomeExterior.new()
		add_child(exterior)
		exterior.setup(player, camera, cue)
		_add_collision()
	add_child(overlay)
	overlay.hint.text = "Войдите в полицейский участок" if station else "Сядьте за руль"
	overlay.hint.hide()
	if not manual.is_empty():
		Manual.place(player, manual)
		if not station:
			exterior.check_spawn(feet)
	elif station:
		player.hide()
	camera.reset_smoothing()
	await overlay.fade_to(0.0, 0.9)
	if station and manual.is_empty():
		await _get_out_of_car()
	player.set_controls_enabled(true)
	busy = false
	overlay.hint.show()


func _setup_station() -> void:
	_add_street_art()
	_add_collision()
	_add_street_lamps()
	_add_patrols()
	player.scale = Vector2(0.62, 0.62)
	player.position = _interact_point() - feet.position * player.scale
	cue.configure(Rect2(Layout.STATION_DOOR - Vector2(37, 68), Vector2(74, 70)), 2.0)
	camera.zoom = Vector2(1.08, 1.08)
	camera.limit_left = -640
	camera.limit_right = 640
	camera.limit_top = -380
	camera.limit_bottom = 322


func _process(_delta: float) -> void:
	cue.visible = not busy and _near_target()


func _unhandled_input(event: InputEvent) -> void:
	if busy or not event.is_action_pressed("interact") or not _near_target():
		return
	get_viewport().set_input_as_handled()
	_leave_street()


func _near_target() -> bool:
	var target := Layout.STATION_DOOR + Vector2(0, 19) if station else _interact_point()
	return feet.global_position.distance_squared_to(target) < 74.0 * 74.0


func _interact_point() -> Vector2:
	return Layout.STATION_ARRIVAL_CAR + Vector2(-14, 38) if station else HomeExterior.DRIVER


func _leave_street() -> void:
	busy = true
	cue.hide()
	overlay.hint.hide()
	player.set_controls_enabled(false)
	if station:
		await overlay.fade_out_at_door()
	else:
		await exterior.enter_car()
		await overlay.fade_to(1.0, 0.65)
		player.hide()
		await get_tree().create_timer(drive_seconds, false).timeout
	var next := STATION_INTERIOR if station else CLEARING
	var error := get_tree().change_scene_to_file(next)
	if error != OK:
		push_error("Street transition failed: %s" % error_string(error))
		if not station:
			exterior.resume_rain()
		player.show()
		await overlay.fade_to(0.0, 0.25)
		overlay.hint.show()
		player.set_controls_enabled(true)
		busy = false


func _get_out_of_car() -> void:
	player.show()
	player.velocity = Vector2(0.0, 72.0)
	var step := create_tween()
	step.tween_property(player, "position", player.position + Vector2(0, 19), 0.34)
	await step.finished
	player.velocity = Vector2.ZERO


func _add_street_art() -> void:
	var canvas := SubViewport.new()
	canvas.size = Layout.SIZE / 2
	canvas.disable_3d = true
	canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(canvas)
	var art := StreetArt.new()
	art.station = station
	art.position = Vector2(canvas.size) * 0.5
	art.scale = Vector2(0.5, 0.5)
	canvas.add_child(art)
	var background := Sprite2D.new()
	background.texture = canvas.get_texture()
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.scale = Vector2(2, 2)
	background.z_index = -2
	add_child(background)


func _add_collision() -> void:
	var blocks := StaticBody2D.new()
	add_child(blocks)
	var area := Layout.BOUNDS if station else HomeExterior.WALKABLE
	_block(blocks, Rect2(area.position - Vector2(36, 32), Vector2(area.size.x + 72, 32)))
	_block(blocks, Rect2(Vector2(area.position.x - 32, area.end.y), Vector2(area.size.x + 64, 32)))
	_block(blocks, Rect2(area.position - Vector2(32, 0), Vector2(32, area.size.y)))
	_block(blocks, Rect2(Vector2(area.end.x, area.position.y), Vector2(32, area.size.y)))
	if not station:
		for rect in HomeExterior.OBSTACLES:
			_block(blocks, rect)
		return
	_block(blocks, Layout.STATION)
	_block(blocks, Layout.car_rect(Layout.STATION_ARRIVAL_CAR))
	for spot in Layout.STATION_CARS:
		_block(blocks, Layout.car_rect(spot))
	for pole in Layout.POWER:
		_block(blocks, Rect2(pole - Vector2(6, 5), Vector2(12, 10)))
	for info in Layout.LAMPS:
		_block(blocks, Rect2(info[0] - Vector2(4, 5), Vector2(9, 10)))


func _block(container: StaticBody2D, rect: Rect2) -> void:
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	collision.shape = rectangle
	collision.position = rect.get_center()
	container.add_child(collision)


func _add_street_lamps() -> void:
	for info in Layout.LAMPS:
		if info[1]:
			_add_glow(info[0] + Vector2(25, -24), 1.28, 0.76)
	if station:
		_add_glow(Layout.STATION_DOOR + Vector2(1, 1), 0.93, 0.55)


func _add_glow(at: Vector2, radius: float, energy: float) -> void:
	var glow := PointLight2D.new()
	glow.position = at
	glow.texture = GLOW
	glow.color = Color("#ffd3a1")
	glow.texture_scale = radius
	glow.energy = energy
	add_child(glow)
	working_lights.append(glow)


func _add_patrols() -> void:
	_add_officer(PackedVector2Array([Vector2(123, -50), Vector2(123, 30), Vector2(298, 30), Vector2(298, -47)]),
		Color("#354052"))
	_add_officer(PackedVector2Array([Vector2(327, -43), Vector2(330, 52), Vector2(541, 52), Vector2(542, -49)]),
		Color("#383c51"))
	_add_officer(PackedVector2Array([Vector2(215, -145)]), Color("#344655"))
	_add_officer(PackedVector2Array([Vector2(463, 172)]), Color("#3b4354"))


func _add_officer(path: PackedVector2Array, uniform: Color) -> void:
	var officer := Patrol.new()
	officer.points = path
	officer.position = path[0]
	officer.coat = uniform
	officer.scale = Vector2(0.82, 0.82)
	if patrols.size() % 2 == 1:
		officer.skin = Color("#8a654e")
	officer.z_index = 1
	add_child(officer)
	patrols.append(officer)
