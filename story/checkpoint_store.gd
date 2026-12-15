extends RefCounted

const APARTMENT := &"apartment"
const AFTER_CALL := &"after_call"
const CLEARING := &"hollow_oak"
const TRAIL := &"gully_trail"
const WRECK := &"wreck"
const BANK := &"gully_bank"
const DAWN := &"dawn"
const COMPLETE := &"chapter_one_complete"
const HOSPITAL := &"hospital_lobby"
const HOSPITAL_WARD := &"hospital_ward"
const HOSPITAL_SPIRAL := &"hospital_spiral"
const HOSPITAL_ARCHIVE := &"hospital_archive"
const HOSPITAL_DONE := &"hospital_done"
const VESSEL_APARTMENT := &"vessel_apartment"
const VESSEL_ASYLUM := &"vessel_asylum"
const VESSEL_HYDRO := &"vessel_hydro"
const VESSEL_HELEN := &"vessel_helen"
const VESSEL_PARK := &"vessel_car_park"
const VESSEL_STREET := &"vessel_water_street"
const VESSEL_CANNERY := &"vessel_cannery"
const VESSEL_DRY := &"vessel_dry_room"
const VESSEL_BRINE := &"vessel_brine"
const VESSEL_PIER := &"vessel_pier"
const VESSEL_EBB := &"vessel_ebb"
const VESSEL_COMPLETE := &"vessel_complete"
const TEETH := &"teeth"
const TEETH_SCENE := "res://story/teeth/teeth.tscn"
const FOREST_OBJECTIVE := "go_to_hollow_oak"
const CHAPTER_SCENE := "res://story/forest/hollow_oak.tscn"
const TRAIL_SCENE := "res://story/forest/gully_trail.tscn"
const WRECK_SCENE := "res://story/forest/wreck.tscn"
const BANK_SCENE := "res://story/forest/gully_bank.tscn"
const DAWN_SCENE := "res://story/forest/dawn.tscn"
const ENDING_SCENE := "res://story/forest/chapter_ending.tscn"
const HOSPITAL_SCENE := "res://story/hospital/hospital.tscn"
const VESSEL_SCENE := "res://story/vessel/vessel.tscn"
const HOSPITAL_STAGES := [HOSPITAL, HOSPITAL_WARD, HOSPITAL_SPIRAL, HOSPITAL_ARCHIVE, HOSPITAL_DONE]
const VESSEL_STAGES := [VESSEL_APARTMENT, VESSEL_ASYLUM, VESSEL_HYDRO, VESSEL_HELEN, VESSEL_PARK,
	VESSEL_STREET, VESSEL_CANNERY, VESSEL_DRY, VESSEL_BRINE, VESSEL_PIER, VESSEL_EBB, VESSEL_COMPLETE]
const CHAPTER_SCENES := {
	TEETH: TEETH_SCENE,
	CLEARING: CHAPTER_SCENE, TRAIL: TRAIL_SCENE, WRECK: WRECK_SCENE, BANK: BANK_SCENE,
	DAWN: DAWN_SCENE, COMPLETE: ENDING_SCENE,
	HOSPITAL: HOSPITAL_SCENE, HOSPITAL_WARD: HOSPITAL_SCENE, HOSPITAL_SPIRAL: HOSPITAL_SCENE,
	HOSPITAL_ARCHIVE: HOSPITAL_SCENE, HOSPITAL_DONE: HOSPITAL_SCENE,
	VESSEL_APARTMENT: VESSEL_SCENE, VESSEL_ASYLUM: VESSEL_SCENE, VESSEL_HYDRO: VESSEL_SCENE,
	VESSEL_HELEN: VESSEL_SCENE, VESSEL_PARK: VESSEL_SCENE, VESSEL_STREET: VESSEL_SCENE,
	VESSEL_CANNERY: VESSEL_SCENE, VESSEL_DRY: VESSEL_SCENE, VESSEL_BRINE: VESSEL_SCENE,
	VESSEL_PIER: VESSEL_SCENE, VESSEL_EBB: VESSEL_SCENE, VESSEL_COMPLETE: VESSEL_SCENE,
}
const STAGES := [APARTMENT, AFTER_CALL, CLEARING, TRAIL, WRECK, BANK, DAWN, COMPLETE,
	HOSPITAL, HOSPITAL_WARD, HOSPITAL_SPIRAL, HOSPITAL_ARCHIVE, HOSPITAL_DONE] + VESSEL_STAGES + [TEETH]
const DEFAULT_SANITY := {CLEARING: 70, TRAIL: 60, WRECK: 25, BANK: 25, DAWN: 25, COMPLETE: 50}
const ATTITUDES := ["curious", "professional", "hostile"]
const VERSION := 1
const CALL_ATTITUDE_META := &"ernie_call_attitude"
const CHAPTER_ARRIVAL_META := &"madness_chapter_arrival"
const SESSION_META := &"madness_resume_checkpoint"
const SLOTS := ["user://checkpoint_a.cfg", "user://checkpoint_b.cfg"]
static var pending_investigation: Dictionary = {}


static func latest() -> StringName:
	return latest_snapshot().stage


static func latest_snapshot() -> Dictionary:
	var first := _read(SLOTS[0])
	var second := _read(SLOTS[1])
	return first if first.revision >= second.revision else second


static func enter_checkpoint(tree: SceneTree, stage: StringName, attitude: String, sanity: int,
		flask_drank: bool = false, vessel: Dictionary = {}) -> Error:
	var destination: String = CHAPTER_SCENES.get(stage, "")
	if destination.is_empty():
		return ERR_INVALID_PARAMETER
	var error := tree.change_scene_to_file(destination)
	if error != OK:
		return error
	# Keep the incoming state available even if writing the on-disk checkpoint fails.
	tree.root.set_meta(CHAPTER_ARRIVAL_META, {
		"stage": stage, "ernie_first_call_attitude": attitude, "sanity": clampi(sanity, 0, 100),
		"flask_drank": flask_drank, "vessel": vessel,
	})
	var saved := save_checkpoint(stage, attitude, sanity, flask_drank, vessel)
	if saved != OK:
		push_warning("Chapter checkpoint could not be saved: " + error_string(saved))
	return OK


static func arrival_snapshot(tree: SceneTree, stage: StringName) -> Dictionary:
	var incoming: Dictionary = tree.root.get_meta(CHAPTER_ARRIVAL_META, {})
	if not incoming.is_empty():
		tree.root.remove_meta(CHAPTER_ARRIVAL_META)
		if incoming.get("stage") == stage:
			return incoming
	var saved := latest_snapshot()
	return saved if saved.get("stage") == stage else {}


static func save_checkpoint(stage: StringName, attitude: String = "", sanity: int = -1,
		flask_drank: bool = false, vessel: Dictionary = {}, manual: Dictionary = {}) -> Error:
	if stage not in STAGES:
		return ERR_INVALID_PARAMETER

	var first := _read(SLOTS[0])
	var second := _read(SLOTS[1])
	var next_slot: String = SLOTS[0] if first.revision <= second.revision else SLOTS[1]
	var previous := first if first.revision >= second.revision else second
	var revision: int = previous.revision + 1
	var data := ConfigFile.new()
	data.set_value("checkpoint", "version", VERSION)
	data.set_value("checkpoint", "revision", revision)
	data.set_value("checkpoint", "stage", String(stage))
	if stage != APARTMENT:
		data.set_value("story", "ernie_first_call_attitude", attitude if attitude in ATTITUDES else "")
		data.set_value("story", "ernie_first_call_completed", true)
		data.set_value("story", "current_objective", _objective(stage))
	if stage in CHAPTER_SCENES:
		var initial: int = DEFAULT_SANITY.get(stage, 70) if sanity < 0 else clampi(sanity, 0, 100)
		data.set_value("story", "sanity", initial)
		data.set_value("story", "flask_drank", flask_drank)
	if stage == TEETH:
		data.set_value("story", "vessel", vessel)
	elif stage in VESSEL_STAGES:
		var payload := vessel
		if payload.is_empty() and previous.stage in VESSEL_STAGES:
			payload = previous.vessel
		data.set_value("story", "vessel", vessel_progress(stage, payload))
	var investigation := pending_investigation if not pending_investigation.is_empty() else _investigation(previous)
	if stage == APARTMENT:
		investigation = {}
		pending_investigation = {}
	if not investigation.is_empty():
		data.set_value("story", "investigation", investigation)
	if not manual.is_empty():
		data.set_value("story", "manual", manual)
	# A partial or interrupted write must leave both existing checkpoints readable.
	var temporary := next_slot + ".tmp"
	var error := data.save(temporary)
	if error == OK:
		error = DirAccess.rename_absolute(temporary, next_slot)
	if error == OK:
		pending_investigation = {}
	return error


static func save_investigation(clues: PackedStringArray, connections: PackedStringArray) -> Error:
	var snapshot := latest_snapshot()
	if snapshot.stage == &"":
		return ERR_UNCONFIGURED
	pending_investigation = {"clues": clues, "connections": connections}
	return save_checkpoint(snapshot.stage, snapshot.get("ernie_first_call_attitude", ""),
		snapshot.get("sanity", -1), snapshot.get("flask_drank", false), snapshot.vessel, snapshot.manual)


static func _investigation(snapshot: Dictionary) -> Dictionary:
	var stored: Variant = snapshot.get("investigation", {})
	return stored if stored is Dictionary else {}


static func _objective(stage: StringName) -> String:
	return String(stage) if stage in HOSPITAL_STAGES or stage in VESSEL_STAGES or stage == TEETH else FOREST_OBJECTIVE


static func vessel_progress(stage: StringName, stored: Variant) -> Dictionary:
	var progress: Dictionary = stored.duplicate(true) if stored is Dictionary else {}
	# A checkpoint beyond a required pickup implies that pickup happened.
	var index := VESSEL_STAGES.find(stage)
	if index >= VESSEL_STAGES.find(VESSEL_HELEN):
		progress[&"amulet"] = true
	if index >= VESSEL_STAGES.find(VESSEL_EBB):
		progress[&"boat"] = true
	for flag in [&"recap_seen", &"dana_freed", &"shown_whale"]:
		if progress.get(flag) != true:
			progress.erase(flag)
	return progress


static func _read(path: String) -> Dictionary:
	var invalid := {"stage": &"", "revision": 0}
	if not FileAccess.file_exists(path):
		return invalid

	var data := ConfigFile.new()
	if data.load(path) != OK or data.get_value("checkpoint", "version", 0) != VERSION:
		return invalid
	var revision: Variant = data.get_value("checkpoint", "revision", 0)
	var stage: Variant = data.get_value("checkpoint", "stage", "")
	if not revision is int or revision < 1 or revision == 9223372036854775807 or not stage is String:
		return invalid
	if StringName(stage) not in STAGES:
		return invalid
	var attitude: Variant = data.get_value("story", "ernie_first_call_attitude", "")
	var saved_stage := StringName(stage)
	var completed := saved_stage != APARTMENT
	var default_sanity: int = DEFAULT_SANITY.get(saved_stage, 70)
	var sanity: Variant = data.get_value("story", "sanity", default_sanity)
	return {
		"stage": saved_stage, "revision": revision,
		"sanity": clampi(sanity, 0, 100) if sanity is int else default_sanity,
		"flask_drank": data.get_value("story", "flask_drank", false) == true,
		"investigation": data.get_value("story", "investigation", {}),
		"manual": _dictionary(data.get_value("story", "manual", {})),
		"vessel": vessel_progress(saved_stage, data.get_value("story", "vessel", {})) if saved_stage in VESSEL_STAGES else (
			_dictionary(data.get_value("story", "vessel", {})) if saved_stage == TEETH else {}),
		"ernie_first_call_attitude": attitude if completed and attitude in ATTITUDES else "",
		"ernie_first_call_completed": completed,
		"current_objective": _objective(saved_stage) if completed else "",
	}


static func _dictionary(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}
