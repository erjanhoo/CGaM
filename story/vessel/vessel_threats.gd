extends RefCounted

const Save = preload("res://story/checkpoint_store.gd")
const Layout = preload("res://story/vessel/vessel_layout.gd")
const Tainted = preload("res://story/vessel/tainted.gd")
const Patrol = preload("res://story/forest/shrouded_patrol.gd")
const Figure = preload("res://story/characters/shrouded_figure.tscn")
const Distortion = preload("res://story/forest/gully_distortion.gdshader")
const Rain = preload("res://story/vessel/vessel_rain.gdshader")
const STORM = preload("res://assets/audio/apartment_rain.wav")
const DARK_GRADE := Color("#4e656a")
const FLASH_GRADE := Color("#becac5")
const POSITIONS := [Vector2(-115, -38), Vector2(-64, 24), Vector2(-33, -29),
	Vector2(42, 42), Vector2(78, -21), Vector2(120, 21)]

var world
var monsters: Array[CharacterBody2D] = []
var patrol: AnimatedSprite2D
var distortion: ShaderMaterial
var weather: ShaderMaterial
var procession: Node2D
var members: Array[AnimatedSprite2D] = []
var lily: Node2D
var stop := 0
var exposure := 0.0
var elapsed_dark := 0.0
var seal_wait := 0.0
var lightning := 1.8
var until_lightning := 12.0


func setup(scene) -> void:
	world = scene
	if world.stage in [Save.VESSEL_ASYLUM, Save.VESSEL_STREET, Save.VESSEL_PIER, Save.VESSEL_EBB]:
		var rain := AudioStreamPlayer.new()
		rain.stream = STORM
		rain.bus = &"World"
		rain.volume_db = -25.0 if world.stage == Save.VESSEL_ASYLUM else -17.0
		rain.finished.connect(rain.play)
		world.add_child(rain)
		rain.play()
	if world.map.get("dark", false):
		world.grade.color = DARK_GRADE
		_setup_distortion()
	if world.stage in [Save.VESSEL_PARK, Save.VESSEL_STREET, Save.VESSEL_PIER, Save.VESSEL_EBB]:
		_setup_weather()
	for point: Vector2 in world.map.get("tainted", []):
		var enemy := Tainted.new()
		enemy.rise = 1.45 if world.stage == Save.VESSEL_EBB else 0.0
		enemy.position = point
		world.add_child(enemy)
		monsters.append(enemy)
	if world.stage == Save.VESSEL_STREET:
		patrol = Figure.instantiate()
		patrol.set_script(Patrol)
		patrol.scale = Vector2(0.8, 0.8)
		patrol.patrol_speed = 71.0
		world.add_child(patrol)
		patrol.begin_patrol(PackedVector2Array(world.map.patrol))
	if world.stage == Save.VESSEL_PIER:
		_setup_procession()


func tick(delta: float) -> bool:
	var feet: Vector2 = world.feet.global_position
	if weather != null:
		weather.set_shader_parameter("visibility", 0.38 + Presentation.motion * 0.62)
	if world.stage == Save.VESSEL_EBB:
		_storm(delta)
	if world.map.get("dark", false):
		if _wear_down(delta, feet):
			return true
		if _move_threats(delta, feet):
			return true
	if world.stage == Save.VESSEL_CANNERY:
		_seal(delta, feet)
	if patrol != null:
		patrol.advance(delta)
		if patrol.observe(feet, _flashlight_on(), delta):
			world.caught("Красный фонарь повернулся ко мне. Они уже знают, что я здесь.")
			return true
	return world.stage == Save.VESSEL_PIER and _march(delta, feet)


func dismiss() -> void:
	for enemy in monsters:
		enemy.queue_free()
	monsters.clear()


func _setup_distortion() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	world.add_child(layer)
	var screen := ColorRect.new()
	distortion = ShaderMaterial.new()
	distortion.shader = Distortion
	screen.material = distortion
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _setup_weather() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 6
	world.add_child(layer)
	var screen := ColorRect.new()
	weather = ShaderMaterial.new()
	weather.shader = Rain
	weather.set_shader_parameter("visibility", 0.38 + Presentation.motion * 0.62)
	screen.material = weather
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _wear_down(delta: float, point: Vector2) -> bool:
	var lantern := _flashlight_on()
	var safe := lantern or _illuminated(point)
	world.meter.show_darkness_risk(not safe, world.stage != Save.VESSEL_PIER, lantern)
	if distortion != null:
		distortion.set_shader_parameter("motion_scale", Presentation.motion)
		distortion.set_shader_parameter("strain", clampf((62.0 - world.sanity) / 116.0, 0.0, 0.50))
	if safe:
		elapsed_dark = 0.0
		return false
	elapsed_dark += delta
	if elapsed_dark < 5.0:
		return false
	elapsed_dark -= 5.0
	if world.stage != Save.VESSEL_PIER or world.sanity > 5:
		world.change_sanity(-1)
	if world.sanity > 0 or world.stage == Save.VESSEL_PIER:
		return false
	world.caught("Шум воды заглушил всё. Надо собраться и вернуться к свету.")
	return true


func _move_threats(delta: float, point: Vector2) -> bool:
	for enemy in monsters:
		var lit := _illuminated(enemy.global_position) or _flash_hits(enemy.global_position)
		if not enemy.awake:
			if world.stage == Save.VESSEL_HYDRO:
				if not lit and enemy.global_position.distance_to(point) > 118.0:
					continue
				enemy.awake = true
				_introduce_tainted()
				return true
			if world.stage == Save.VESSEL_EBB and enemy.global_position.distance_to(point) > 216.0:
				continue
			enemy.awake = true
		var chase_point := point
		var pool := _light_pool(point)
		if pool.z > 0:
			var center := Vector2(pool.x, pool.y)
			chase_point = center + center.direction_to(enemy.global_position) * (pool.z + 12.0)
		if enemy.advance(delta, chase_point, lit, point) and pool.z == 0.0:
			world.caught("В темноте кто-то дышал у меня над ухом. Нужно держать их на свету.")
			return true
	return false


func _introduce_tainted() -> void:
	world.set_busy(true)
	await world.say("C2-05-T")
	world.set_busy(false)


func _flashlight_on() -> bool:
	return world.player.lantern_light.enabled and world.player.lantern_fade > 0.28


func _flash_hits(point: Vector2) -> bool:
	if not _flashlight_on():
		return false
	var from: Vector2 = world.player.lantern_light.global_position
	var offset := point - from
	var heading := Vector2.RIGHT.rotated(world.player.lantern_light.global_rotation)
	if offset.length_squared() > 274.0 * 274.0 or heading.dot(offset.normalized()) < 0.76:
		return false
	var query := PhysicsRayQueryParameters2D.create(from, point, 2)
	return world.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _illuminated(point: Vector2) -> bool:
	if world.stage == Save.VESSEL_EBB and lightning > 0.0:
		return true
	return _light_pool(point).z > 0.0


func _light_pool(point: Vector2) -> Vector3:
	for pool: Vector3 in world.map.get("pools", []):
		if point.distance_squared_to(Vector2(pool.x, pool.y)) <= pool.z * pool.z:
			return pool
	if world.stage == Save.VESSEL_HYDRO and world.local.has(&"lamp"):
		var drain: Vector2 = world.spots[&"drain"]
		if point.distance_squared_to(drain) <= 110.0 * 110.0:
			return Vector3(drain.x, drain.y, 110.0)
	return Vector3.ZERO


func _seal(delta: float, point: Vector2) -> void:
	var seal_point: Vector2 = world.spots[&"seal"]
	if world.sanity <= 33 or point.distance_to(seal_point) > 108.0 or _flashlight_on() or not world.actions._all(Layout.VAT_LEADS):
		seal_wait = 0.0
	else:
		seal_wait += delta
		if seal_wait >= 5.0:
			world.change_sanity(0, 32)
			world.play_chime()
			world.actions.refresh()
	var visible: bool = world.sanity <= 33
	if world.art.reveal != visible:
		world.art.reveal = visible
		world.art.queue_redraw()


func _storm(delta: float) -> void:
	var prior := lightning
	lightning = maxf(0.0, lightning - delta)
	until_lightning -= delta
	if until_lightning <= 0.0:
		until_lightning = randf_range(9.0, 13.0)
		lightning = 1.45
	if lightning > 0.0 or prior > 0.0:
		var pulse := minf(lightning / 0.50, 1.0)
		var amplitude: float = lerpf(0.20, 0.67, Presentation.motion)
		world.grade.color = DARK_GRADE.lerp(FLASH_GRADE, pulse * amplitude)


func _setup_procession() -> void:
	procession = Node2D.new()
	procession.position = Vector2(450, 291)
	procession.y_sort_enabled = true
	world.add_child(procession)
	lily = world.crimson_lilith(procession.position)
	lily.reparent(procession)
	lily.play_story_pose(&"idle_right")
	for offset: Vector2 in POSITIONS:
		var carrier := Figure.instantiate() as AnimatedSprite2D
		carrier.scale = Vector2(0.76, 0.76)
		carrier.position = offset
		procession.add_child(carrier)
		carrier.play(&"idle_right")
		var light: PointLight2D = world._light(Vector2.ZERO, 109, Color("#ed4258"), 0.95)
		light.reparent(carrier, false)
		members.append(carrier)


func _march(delta: float, point: Vector2) -> bool:
	if world.local.has(&"procession_done"):
		return false
	var gap := procession.position.x - point.x
	var visible_center := absf(point.y - procession.position.y) < 53.0 and absf(gap) < 154.0
	var visible_lantern := _flashlight_on() and procession.position.distance_to(point) < 240.0
	var instruction := "Следуйте за Лили в темноте"
	if visible_lantern:
		instruction = "Погасите фонарь · F"
	elif gap < -28.0:
		instruction = "Дождитесь Лили у края настила"
	if world.objective != instruction:
		world.update_objective(instruction)
	exposure = exposure + delta if visible_center or visible_lantern else maxf(0.0, exposure - delta)
	world.overlay.show_pressure("Вас могут заметить", exposure / 0.60)
	if exposure > 0.60:
		world.caught("Сапоги стихли. Один за другим, красные фонари повернулись в мою сторону.")
		return true
	var moving := gap < 335.0
	for member in members:
		member.play(&"walk_right" if moving else &"idle_right")
	lily.play_story_pose(&"walk_right" if moving else &"idle_right")
	if not moving:
		return false
	var next: float = Layout.PIER_STOPS[stop]
	procession.position.x = move_toward(procession.position.x, next, delta * 84.0)
	if procession.position.x < next:
		return false
	_stop_procession()
	return true


func _stop_procession() -> void:
	for member in members:
		member.play(&"idle_right")
	lily.play_story_pose(&"idle_down")
	world.set_busy(true)
	world.overlay.show_pressure("", 0.0)
	var final_stop := stop == Layout.PIER_STOPS.size() - 1
	var key := "C2-13-E" if final_stop else "C2-13-P%d" % (stop + 1)
	await world.say(key)
	if final_stop:
		world.mark(&"procession_done")
		var tween: Tween = world.create_tween().set_parallel(true)
		tween.tween_property(procession, "position:x", 1530.0, 1.35)
		tween.tween_property(procession, "modulate:a", 0.0, 1.35)
		tween.finished.connect(procession.queue_free)
	else:
		stop += 1
	world.actions.refresh()
	world.set_busy(false)
