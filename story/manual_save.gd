extends RefCounted

const Save = preload("res://story/checkpoint_store.gd")
const ARRIVAL := &"manual_save_arrival"
const WORLD := "res://world.tscn"
const STREETS := ["res://story/street/apartment_street.tscn", "res://story/street/station_street.tscn"]
const STATION := "res://story/police_station.tscn"
const FIELDS := {
	Save.CLEARING: [&"inspected", &"checked_props", &"briefing_done", &"flask_done", &"scene_reconstructed", &"gate_open"],
	Save.TRAIL: [&"phase", &"checkpoint_sanity", &"checkpoint_position", &"darkness", &"darkness_streak",
		&"darkness_hint_shown", &"first_voice_done", &"second_voice_done", &"lantern_seen", &"backtrack_warned", &"inspected", &"respawn_count"],
	Save.WRECK: [&"marina_seen", &"has_whale", &"examined"],
	Save.BANK: [&"visited", &"spoken", &"dark_timer", &"lamp_timer"],
	Save.DAWN: [&"talk_done", &"ending_choice"],
}


static func stage_for(scene: Node) -> StringName:
	if not is_instance_valid(scene):
		return &""
	var path := scene.scene_file_path
	if path == WORLD:
		var prologue = scene.get_node("Prologue")
		return Save.AFTER_CALL if prologue.ernie_first_call_completed else Save.APARTMENT
	if path in STREETS or path == STATION:
		return Save.AFTER_CALL
	if path == Save.TEETH_SCENE or path == Save.VESSEL_SCENE or path == Save.HOSPITAL_SCENE:
		return scene.get("stage")
	for stage: StringName in FIELDS:
		if Save.CHAPTER_SCENES[stage] == path:
			return stage
	return &""


static func write(scene: Node, player: CharacterBody2D, journal: CanvasLayer) -> Error:
	var stage := stage_for(scene)
	if stage == &"" or not is_instance_valid(player) or not player.controls_enabled:
		return ERR_UNAVAILABLE
	var previous := Save.latest_snapshot()
	var attitude: String = previous.get("ernie_first_call_attitude", "")
	var sanity: int = previous.get("sanity", -1)
	var drank: bool = previous.get("flask_drank", false)
	var vessel := {}
	var progress := {}
	var path := scene.scene_file_path
	if path in Save.CHAPTER_SCENES.values() and path != Save.HOSPITAL_SCENE:
		attitude = scene.attitude
		sanity = scene.sanity
		drank = scene.flask_drank
	elif path == WORLD:
		attitude = scene.get_node("Prologue").ernie_first_call_attitude
	for property: StringName in FIELDS.get(stage, []):
		progress[property] = scene.get(property)
	if scene.has_method("capture_manual_progress"):
		progress.merge(scene.capture_manual_progress(), true)
	if path == Save.TEETH_SCENE or path == Save.VESSEL_SCENE:
		vessel = scene.state
	var data := {
		"path": path, "position": player.position, "direction": player.facing,
		"lantern": player.lantern_state in [player.LanternState.RAISED, player.LanternState.RAISING],
		"progress": progress, "notes": journal.discovered.duplicate(),
		"links": journal.connections.duplicate(),
	}
	return Save.save_checkpoint(stage, attitude, sanity, drank, vessel, data)


static func destination(snapshot: Dictionary) -> String:
	var data: Variant = snapshot.get("manual", {})
	if not data is Dictionary or not data.get("position") is Vector2 or not data.position.is_finite() \
			or not data.get("progress") is Dictionary:
		return ""
	var stage: StringName = snapshot.get("stage", &"")
	var path: String = data.get("path", "") if data.get("path") is String else ""
	if stage == Save.APARTMENT:
		return path if path == WORLD else ""
	if stage == Save.AFTER_CALL:
		return path if path == WORLD or path in STREETS or path == STATION else ""
	return path if path == Save.CHAPTER_SCENES.get(stage, "") and stage not in [Save.COMPLETE, Save.VESSEL_COMPLETE] else ""


static func take(scene: Node, stage: StringName) -> Dictionary:
	var root := scene.get_tree().root
	var data: Dictionary = root.get_meta(ARRIVAL, {})
	if data.is_empty() or data.get("path") != scene.scene_file_path:
		return {}
	root.remove_meta(ARRIVAL)
	var progress: Variant = data.get("progress", {})
	if progress is Dictionary:
		for property: StringName in FIELDS.get(stage, []):
			if progress.has(property) and typeof(progress[property]) == typeof(scene.get(property)):
				scene.set(property, progress[property])
	return data


static func place(player: CharacterBody2D, data: Dictionary) -> void:
	if data.is_empty():
		return
	player.position = data.position
	var direction: Variant = data.get("direction")
	if direction in ["up", "down", "left", "right"]:
		player.facing = direction
	player.velocity = Vector2.ZERO
	player.restore_lantern(data.get("lantern") == true)
	var camera := player.get_node("Camera2D") as Camera2D
	camera.reset_smoothing()
	player.get_tree().root.get_node("CaseJournal").restore_manual_notes(data)
