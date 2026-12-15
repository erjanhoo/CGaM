extends RefCounted

const Sound = preload("res://story/vessel/vessel_sound.gd")
const Still = preload("res://story/vessel/vessel_still.gd")
const Evidence = preload("res://story/vessel/vessel_evidence.gd")
const Cutout = preload("res://story/vessel/vessel_cutout.gd")
const Mist = preload("res://story/forest/dawn_mist.gdshader")
const ROAD_CAPTIONS := [
	["БЕРЕГОВАЯ ДОРОГА", "23:20"],
	["САЛОН СЕДАНА", ""],
	["ИННСМУТ", "23:40"],
]

var world
var shot: Still
var layer: CanvasLayer


func coast_road() -> void:
	world.overlay.hint.hide()
	world.meter.hide()
	await world.overlay.fade_to(1.0, 0.65)
	layer = CanvasLayer.new()
	layer.layer = 8
	world.add_child(layer)
	shot = Still.new()
	shot.motion_scale = world.get_tree().root.get_node("Presentation").motion
	layer.add_child(shot)
	shot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _cut(&"road", 0)
	var static_sound := Sound.play(world, Sound.STATIC, -28.0)
	await world.say("C2-08-scanner")
	if is_instance_valid(static_sound):
		static_sound.stop()
		static_sound.queue_free()
	await _cut(&"car", 1)
	await world.say("C2-08")
	var response: int = await world.branch("C2-08-06")
	world.state[&"road_bottle"] = response
	await _cut(&"cove", 2)
	await world.get_tree().create_timer(1.05, false).timeout
	await world.overlay.fade_to(1.0, 0.60)
	layer.queue_free()


func _cut(subject: StringName, index: int) -> void:
	if world.overlay.black.color.a < 0.95:
		await world.overlay.fade_to(1.0, 0.42)
	shot.subject = subject
	shot.queue_redraw()
	var captions: Array = ROAD_CAPTIONS[index]
	await world._card(captions[0] + ("\n" + captions[1] if captions[1] != "" else ""), 0.65, 28)
	await world.overlay.fade_to(0.0, 0.54)


func amulet_memory() -> void:
	world.overlay.hint.hide()
	await world.overlay.fade_to(1.0, 0.4)
	var insert := CanvasLayer.new()
	insert.layer = 8
	world.add_child(insert)
	var crib := Still.new()
	crib.subject = &"crib"
	insert.add_child(crib)
	crib.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sound.play(world, Sound.LULLABY, -18.0)
	await world.overlay.fade_to(0.0, 0.62)
	await world.say("C2-06-memory")
	await world.overlay.fade_to(1.0, 0.40)
	insert.queue_free()
	await world.overlay.fade_to(0.0, 0.57)
	world.overlay.hint.show()


func marina_rises() -> void:
	var marina: Node2D = world.actors[&"marina"]
	var reveal: Tween = world.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	reveal.tween_property(marina, "position:y", 288.0, 1.28)
	reveal.tween_property(marina, "modulate:a", 0.84, 1.28)
	await reveal.finished


func reconstruct() -> void:
	var veil := CanvasLayer.new()
	veil.layer = 7
	world.add_child(veil)
	var fog := ColorRect.new()
	var material := ShaderMaterial.new()
	material.shader = Mist
	fog.material = material
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog.modulate.a = 0.0
	veil.add_child(fog)
	fog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fade := world.create_tween() as Tween
	fade.tween_property(fog, "modulate:a", 0.56, 0.60)
	Sound.play(world, Sound.LULLABY, -22.0)
	world.dialogue.line_started.connect(world.play_chime)
	await world.say("C2-11-R")
	world.dialogue.line_started.disconnect(world.play_chime)
	fade = world.create_tween()
	fade.tween_property(fog, "modulate:a", 0.0, 0.60)
	await fade.finished
	veil.queue_free()


func dana_escapes() -> void:
	world.art.queue_redraw()
	var survivor := Cutout.new()
	survivor.subject = &"dana"
	survivor.position = world.spots[&"dana"]
	survivor.moving = true
	world.add_child(survivor)
	var exit: Tween = world.create_tween()
	exit.tween_property(survivor, "position", Vector2(675, 396), 0.78)
	exit.tween_property(survivor, "position", Vector2(459, 387), 1.40)
	exit.parallel().tween_property(survivor, "modulate:a", 0.0, 0.60).set_delay(0.80)
	await exit.finished
	survivor.queue_free()


func depart_pier(procession: Node2D, lily: Node2D, members: Array[AnimatedSprite2D]) -> void:
	var boat := Cutout.new()
	boat.subject = &"dory"
	boat.position = Vector2(1427, 465)
	world.add_child(boat)
	var camera: Camera2D = world.player.get_node("Camera2D")
	var original := camera.offset
	var focus: Vector2 = Vector2(1382, 351) - world.feet.global_position
	var pan: Tween = world.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pan.tween_property(camera, "offset", focus, 1.0)
	await pan.finished
	var board: Tween = world.create_tween().set_parallel()
	for index in members.size():
		var sailor := members[index]
		sailor.play(&"walk_down")
		board.tween_property(sailor, "global_position", boat.position + Vector2(-48 + index * 18, 0),
			1.2 + index * 0.09)
	board.tween_property(lily, "global_position", boat.position + Vector2(10, 0), 1.7)
	lily.play_story_pose(&"walk_right")
	await board.finished
	for sailor in members:
		sailor.play(&"idle_down")
		sailor.reparent(boat)
	lily.play_story_pose(&"idle_down")
	lily.reparent(boat)
	procession.hide()
	var row := Sound.positioned(boat, Sound.OARS, -14.0, 500.0)
	row.play()
	boat.moving = true
	var depart: Tween = world.create_tween().set_parallel()
	depart.tween_property(boat, "position", Vector2(1590, 514), 2.35)
	depart.tween_property(boat, "modulate:a", 0.0, 1.35).set_delay(0.9)
	depart.tween_property(camera, "offset", original, 1.35).set_delay(0.92)
	await depart.finished
	boat.queue_free()
	procession.queue_free()


func read_evidence(id: StringName) -> void:
	var reader := Evidence.new()
	reader.entry = id
	world.overlay.add_child(reader)
	reader.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await reader.dismissed
