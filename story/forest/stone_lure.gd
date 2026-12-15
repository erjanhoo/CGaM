extends Node2D

const UI = preload("res://menu/interface_style.gd")
const IMPACT = preload("res://assets/audio/pebble_skip.wav")
const RANGE := 275.0
const REUSE := 4.5
const AIR_TIME := .48
const GOLD := Color("#f8d295")
const FORWARD := {"down": Vector2.DOWN, "up": Vector2.UP, "left": Vector2.LEFT, "right": Vector2.RIGHT}

var player
var feet: CollisionShape2D
var hunter
var aim := false
var pointer := Vector2.ZERO
var start := Vector2.ZERO
var landing := Vector2.ZERO
var cooldown := 0.0
var flight := 0.0
var echo := 0.0
var sound := AudioStreamPlayer2D.new()
var hint := Label.new()


func setup(actor, enemy, overlay: CanvasLayer) -> void:
	player = actor
	feet = actor.get_node("CollisionShape2D")
	hunter = enemy
	z_index = 5
	material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	sound.bus = &"SFX"
	sound.stream = IMPACT
	sound.volume_db = -7
	sound.max_distance = 900
	add_child(sound)
	overlay.add_child(hint)
	overlay.move_child(hint, overlay.black.get_index())
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	hint.offset_left = -273
	hint.offset_right = -20
	hint.offset_top = -48
	hint.offset_bottom = -18
	hint.add_theme_font_override("font", UI.FONT)
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", UI.HUD_INK)
	hint.add_theme_stylebox_override("normal", UI.frame(UI.HUD_SURFACE, UI.HUD_GOLD, 3, 1))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.draw.connect(_draw_meter)
	hint.hide()


func _draw_meter() -> void:
	if cooldown > 0:
		hint.draw_rect(Rect2(2, hint.size.y - 4, (hint.size.x - 4) * (1 - cooldown / REUSE), 2), GOLD)


func reset() -> void:
	aim = false
	cooldown = 0
	flight = 0
	echo = 0
	sound.stop()
	queue_redraw()


func available() -> bool:
	return player.controls_enabled and hunter.active and hunter.is_visible_in_tree() and not get_tree().paused


func _notification(what: int) -> void:
	if aim and what in [NOTIFICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		aim = false
		queue_redraw()


func _input(event: InputEvent) -> void:
	if aim and event is InputEventMouseMotion:
		pointer = event.position


func _unhandled_input(event: InputEvent) -> void:
	if not available() or cooldown > 0 or event.is_echo():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		pointer = event.position
		if event.pressed:
			aim = true
		elif aim:
			_throw(get_canvas_transform().affine_inverse() * pointer)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"throw_pebble"):
		_throw(feet.global_position + FORWARD[player.facing] * RANGE)
		get_viewport().set_input_as_handled()


func _destination(cursor: Vector2) -> Vector2:
	var from := feet.global_position
	var distance := minf(RANGE, from.distance_to(cursor))
	var direction := from.direction_to(cursor)
	var result := from
	for i in range(1, ceili(distance / 4.0) + 1):
		var point := from + direction * minf(i * 4.0, distance)
		if not hunter.paths.free_at(point):
			if i <= 2:
				continue
			break
		result = point
	return result


func _throw(cursor: Vector2) -> void:
	aim = false
	landing = _destination(cursor)
	if landing.distance_to(feet.global_position) < 26:
		queue_redraw()
		return
	start = feet.global_position - Vector2(0, 31)
	flight = AIR_TIME
	cooldown = REUSE
	queue_redraw()


func _process(delta: float) -> void:
	hint.visible = available()
	if not hint.visible:
		if aim:
			aim = false
			queue_redraw()
		return
	cooldown = maxf(0, cooldown - delta)
	var label := "Камень   G · Бросок   ПКМ · Прицел"
	if aim:
		label = "Отпустите ПКМ для броска"
		landing = _destination(get_canvas_transform().affine_inverse() * pointer)
		start = feet.global_position - Vector2(0, 31)
		queue_redraw()
	elif cooldown > 0:
		label = "Камень   ·   %d с" % ceili(cooldown)
		hint.queue_redraw()
	if hint.text != label:
		hint.text = label
	if flight > 0:
		flight = maxf(0, flight - delta)
		if flight == 0:
			sound.position = landing
			sound.pitch_scale = randf_range(.91, 1.12)
			sound.play()
			hunter.hear_impact(landing)
			echo = .63
		queue_redraw()
	elif echo > 0:
		echo = maxf(0, echo - delta)
		queue_redraw()


func _arc(t: float) -> Vector2:
	return (start.lerp(landing, t) - Vector2(0, 47 * sin(PI * t))).round()


func _draw() -> void:
	if aim:
		var tint := GOLD if feet.global_position.distance_to(landing) >= 26 else Color("#ef7966")
		for i in range(1, 13):
			draw_rect(Rect2(_arc(i / 13.0), Vector2(3, 3)), tint)
		draw_arc(landing, 9, 0, TAU, 16, tint, 2)
	elif flight > 0:
		var p := _arc(1 - flight / AIR_TIME)
		draw_rect(Rect2(p - Vector2(4, 4), Vector2(9, 8)), Color("#17131b"))
		draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 5)), Color("#a09e9d"))
		draw_rect(Rect2(p - Vector2(3, 3), Vector2(4, 2)), Color("#fff1c9"))
	elif echo > 0:
		var age := 1 - echo / .63
		draw_set_transform(landing, 0, Vector2(1.0, .53))
		for radius in [42 * age, 42 * age - 13]:
			if radius > 1:
				draw_arc(Vector2.ZERO, radius, 0, TAU, 24, Color(GOLD, 1 - age), 2)


func snapshot() -> Dictionary:
	return {"cooldown": cooldown, "flight": flight, "start": start, "landing": landing}


func restore(data: Dictionary) -> void:
	cooldown = data.get("cooldown", 0.0)
	flight = data.get("flight", 0.0)
	start = data.get("start", Vector2.ZERO)
	landing = data.get("landing", Vector2.ZERO)
