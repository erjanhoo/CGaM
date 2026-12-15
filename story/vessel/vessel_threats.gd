extends RefCounted

const Save = preload("res://story/checkpoint_store.gd")
const Layout = preload("res://story/vessel/vessel_layout.gd")
const Tainted = preload("res://story/vessel/tainted.gd")
const Sound = preload("res://story/vessel/vessel_sound.gd")
const Patrol = preload("res://story/forest/shrouded_patrol.gd")
const Figure = preload("res://story/characters/shrouded_figure.tscn")
const Distortion = preload("res://story/forest/gully_distortion.gdshader")
const Rain = preload("res://story/vessel/vessel_rain.gdshader")
const STORM = preload("res://assets/audio/apartment_rain.wav")
const DARK_GRADE := Color("#4e656a")
const ASYLUM_EMERGENCY := Color("#354550")
const SEAL_WAIT := 5.0
const WORK_LIGHT_OUTAGE := 10.0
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
var work_light_outage := 0.0
var seal_drain_rate := 0.0
var seal_drain := 0.0
var lightning := 1.8
var until_lightning := 12.0
var amulet: AudioStreamPlayer
var gills: AudioStreamPlayer2D
var lullaby: AudioStreamPlayer2D
var chant: AudioStreamPlayer2D
var ambience: AudioStreamPlayer
var next_click := 0.40
var next_song := 0.5
var helen_wait := 0.0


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
		ambience = rain
	if world.map.get("dark", false):
		world.grade.color = DARK_GRADE
	if world.map.get("dark", false) or world.stage in [Save.VESSEL_ASYLUM, Save.VESSEL_HELEN, Save.VESSEL_BRINE]:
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
	if world.stage == Save.VESSEL_PIER and not world.local.has(&"procession_done"):
		_setup_procession()
	amulet = AudioStreamPlayer.new()
	amulet.stream = Sound.HUM
	amulet.bus = &"SFX"
	world.add_child(amulet)
	amulet.finished.connect(amulet.play)
	if not monsters.is_empty():
		gills = Sound.positioned(world, Sound.GILLS, -16.0, 230.0)
	if world.stage == Save.VESSEL_ASYLUM:
		lullaby = Sound.positioned(world, Sound.LULLABY, -24.0, 255.0)


func capture_progress() -> Dictionary:
	var creatures: Array[Dictionary] = []
	for enemy in monsters:
		creatures.append({"position": enemy.position, "awake": enemy.awake,
			"rise": enemy.rise, "dazzled": enemy.dazzled})
	var data := {"creatures": creatures, "elapsed_dark": elapsed_dark, "seal_wait": seal_wait,
		"lightning": lightning, "until_lightning": until_lightning, "exposure": exposure,
		"work_light_outage": work_light_outage, "seal_drain_rate": seal_drain_rate, "seal_drain": seal_drain}
	if patrol != null:
		data["patrol"] = patrol.capture_patrol()
	if is_instance_valid(procession) and not world.local.has(&"procession_done"):
		data["procession"] = procession.position
		data["stop"] = stop
	return data


func restore_progress(data: Dictionary) -> void:
	var creatures: Array = data.get("creatures", [])
	for index in mini(monsters.size(), creatures.size()):
		var enemy = monsters[index]
		var saved: Dictionary = creatures[index]
		enemy.position = saved.get("position", enemy.position)
		enemy.awake = saved.get("awake") == true
		enemy.rise = saved.get("rise", 0.0)
		enemy.dazzled = saved.get("dazzled", 0.0)
		enemy.queue_redraw()
	elapsed_dark = data.get("elapsed_dark", 0.0)
	seal_wait = data.get("seal_wait", 0.0)
	work_light_outage = data.get("work_light_outage", 0.0)
	seal_drain_rate = data.get("seal_drain_rate", 0.0)
	seal_drain = data.get("seal_drain", 0.0)
	if work_light_outage > 0.0:
		world.set_work_lights(false)
	lightning = data.get("lightning", lightning)
	until_lightning = data.get("until_lightning", until_lightning)
	exposure = data.get("exposure", 0.0)
	if patrol != null:
		patrol.restore_patrol(data.get("patrol", {}))
	if is_instance_valid(procession):
		procession.position = data.get("procession", procession.position)
		stop = clampi(int(data.get("stop", 0)), 0, Layout.PIER_STOPS.size() - 1)


func tick(delta: float) -> bool:
	var feet: Vector2 = world.feet.global_position
	_update_audio(delta, feet)
	if weather != null:
		weather.set_shader_parameter("visibility", 0.38 + Presentation.motion * 0.62)
	if world.stage == Save.VESSEL_EBB:
		_storm(delta)
	if world.stage == Save.VESSEL_CANNERY:
		_seal(delta, feet)
	elif world.stage == Save.VESSEL_HELEN:
		_helen_map(delta)
	elif world.stage == Save.VESSEL_STREET and world.art.reveal != (world.sanity <= 33):
		world.art.reveal = world.sanity <= 33
		world.art.queue_redraw()
	_update_distortion()
	if _dark_at(feet):
		if _wear_down(delta, feet):
			return true
	else:
		elapsed_dark = 0.0
		if world.meter.darkness_status != null:
			world.meter.darkness_status.hide()
	if _move_threats(delta, feet):
		return true
	if patrol != null:
		patrol.advance(delta)
		if patrol.observe(feet, _flashlight_on(), delta):
			world.caught("Красный фонарь повернулся ко мне. Они уже знают, что я здесь.")
			return true
	return world.stage == Save.VESSEL_PIER and _march(delta, feet)


func _update_audio(delta: float, point: Vector2) -> void:
	var closest: CharacterBody2D
	var distance := INF
	for enemy in monsters:
		var gap := point.distance_to(enemy.global_position)
		if gap < distance:
			distance = gap
			closest = enemy
	var has_amulet: bool = world.state.has(&"amulet")
	var intensity := 1.0 - clampf((distance - 22.0) / 158.0, 0.0, 1.0) if has_amulet else 0.0
	world.amulet_indicator.visible = has_amulet
	if has_amulet:
		world.amulet_indicator.update_signal(intensity, delta)
	amulet.volume_db = lerpf(-62.0, -21.0, sqrt(intensity))
	if intensity > 0.0 and not amulet.playing:
		amulet.play()
	elif intensity == 0.0 and amulet.playing:
		amulet.stop()
	if closest != null and distance < 235.0:
		next_click -= delta
		if next_click <= 0.0:
			next_click = randf_range(1.4, 3.1)
			gills.global_position = closest.global_position
			gills.play()
	if is_instance_valid(lullaby):
		next_song -= delta
		if next_song <= 0.0:
			next_song = randf_range(7.0, 10.0)
			lullaby.position = Vector2(clampf(point.x + 132.0, 490.0, 1190.0), 207.0)
			lullaby.play()


func dismiss(animate := false) -> void:
	amulet.stop()
	if is_instance_valid(gills):
		gills.stop()
	for enemy in monsters:
		if animate:
			enemy.play_exit(true)
		else:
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


func _dark_at(point: Vector2) -> bool:
	return world.map.get("dark", false) or (world.stage == Save.VESSEL_ASYLUM
		and world.local.has(&"wing") and point.x > 552.0) \
		or (world.stage == Save.VESSEL_HELEN and world.local.has(&"ward_dark") and not world.local.has(&"map"))


func _update_distortion() -> void:
	if distortion != null:
		distortion.set_shader_parameter("motion_scale", Presentation.motion)
		distortion.set_shader_parameter("strain", clampf((62.0 - world.sanity) / 116.0, 0.0, 0.50))


func _wear_down(delta: float, point: Vector2) -> bool:
	var lantern := _flashlight_on()
	var safe := lantern or _illuminated(point)
	world.meter.show_darkness_risk(not safe, world.stage != Save.VESSEL_PIER, lantern)
	world.meter.darkness_status.show()
	world.meter.darkness_status.position.y = world.amulet_indicator.position.y \
		+ (world.amulet_indicator.size.y + 5.0 if world.amulet_indicator.visible else 0.0)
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
				if not world.local.has(&"tainted_intro"):
					world.mark(&"tainted_intro")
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
	if work_light_outage > 0.0 or (world.stage == Save.VESSEL_HELEN and world.local.has(&"ward_dark")):
		return Vector3.ZERO
	for pool: Vector3 in world.map.get("pools", []):
		if point.distance_squared_to(Vector2(pool.x, pool.y)) <= pool.z * pool.z:
			return pool
	if world.stage == Save.VESSEL_HYDRO and world.local.has(&"lamp"):
		var drain: Vector2 = world.spots[&"drain"]
		if point.distance_squared_to(drain) <= 110.0 * 110.0:
			return Vector3(drain.x, drain.y, 110.0)
	return Vector3.ZERO


func _helen_map(delta: float) -> void:
	if not world.local.has(&"helen_bone") or world.local.has(&"map"):
		return
	if world.local.has(&"ward_dark"):
		if not _flashlight_on() and world.sanity > 33:
			helen_wait += delta
			if helen_wait >= 0.45:
				helen_wait = 0.0
				world.change_sanity(-1)
		var revealed: bool = world.sanity <= 33
		if world.art.reveal != revealed:
			world.art.reveal = revealed
			world.art.queue_redraw()
	elif world.sanity >= 37:
		helen_wait += delta
		if helen_wait >= 20.0:
			world.mark(&"ward_dark")
			world.set_work_lights(false)
			world.update_objective("Хелен просит погасить фонарь · F")
			helen_wait = 0.0
	else:
		helen_wait = 0.0


func _seal(delta: float, point: Vector2) -> void:
	var seal_point: Vector2 = world.spots[&"seal"]
	var investigating: bool = point.distance_to(seal_point) <= 108.0 and not _flashlight_on() \
		and world.sanity > 33 and world.actions._all(Layout.VAT_LEADS)
	if work_light_outage > 0.0:
		if investigating:
			seal_drain += delta * seal_drain_rate
			var loss := mini(floori(seal_drain), world.sanity - 33)
			if loss > 0:
				seal_drain -= loss
				world.change_sanity(-loss)
		work_light_outage = maxf(0.0, work_light_outage - delta)
		if work_light_outage == 0.0:
			world.set_work_lights(true)
			world.actions.refresh()
	elif investigating:
		seal_wait += delta
		if seal_wait >= SEAL_WAIT:
			seal_wait = 0.0
			work_light_outage = WORK_LIGHT_OUTAGE
			seal_drain = 0.0
			seal_drain_rate = (world.sanity - 33.0) / (WORK_LIGHT_OUTAGE - 1.0)
			world.set_work_lights(false)
			world.update_objective("Амулет тянет к стене. Оставайтесь в темноте.")
	else:
		seal_wait = 0.0
	var visible: bool = world.sanity <= 33
	if world.art.reveal != visible or world.seal_light.visible != visible:
		world.set_seal_visible(visible)
		if visible:
			world.play_chime()
		world.actions.refresh()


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
	chant = Sound.positioned(procession, Sound.CHOIR, -16.0, 560.0)
	chant.finished.connect(chant.play)
	chant.play()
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
	if stop == 0 and not world.local.has(&"heard_chant"):
		world.mark(&"heard_chant")
		await world.say("C2-13-chant")
	await world.say("C2-13-P%d" % (stop + 1))
	if final_stop:
		chant.stop()
		if is_instance_valid(ambience):
			ambience.volume_db = -37.0
		world.mark(&"boat_dropped")
		Sound.play(world, Sound.BREATH, -22.0, &"SFX")
		await world.say("C2-13-E")
		await world.cinematics.depart_pier(procession, lily, members)
		if is_instance_valid(ambience):
			ambience.volume_db = -17.0
		world.mark(&"procession_done")
	else:
		stop += 1
	world.actions.refresh()
	world.set_busy(false)
