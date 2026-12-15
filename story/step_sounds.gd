extends RefCounted

const Save = preload("res://story/checkpoint_store.gd")
const Ground = preload("res://story/forest/forest_floor.gd")
const CLIPS := {
	&"wood": [
		preload("res://assets/audio/steps/wood1.wav"),
		preload("res://assets/audio/steps/wood2.wav"),
		preload("res://assets/audio/steps/wood3.wav"),
		preload("res://assets/audio/steps/wood4.wav"),
		preload("res://assets/audio/steps/wood5.wav"),
		preload("res://assets/audio/steps/wood6.wav"),
	],
	&"sand": [
		preload("res://assets/audio/steps/sand1.wav"),
		preload("res://assets/audio/steps/sand2.wav"),
		preload("res://assets/audio/steps/sand3.wav"),
		preload("res://assets/audio/steps/sand4.wav"),
		preload("res://assets/audio/steps/sand5.wav"),
		preload("res://assets/audio/steps/sand6.wav"),
	],
	&"earth": [
		preload("res://assets/audio/steps/earth1.wav"),
		preload("res://assets/audio/steps/earth2.wav"),
		preload("res://assets/audio/steps/earth3.wav"),
		preload("res://assets/audio/steps/earth4.wav"),
		preload("res://assets/audio/steps/earth5.wav"),
		preload("res://assets/audio/steps/earth6.wav"),
	],
	&"water": [
		preload("res://assets/audio/steps/water1.wav"),
		preload("res://assets/audio/steps/water2.wav"),
		preload("res://assets/audio/steps/water3.wav"),
		preload("res://assets/audio/steps/water4.wav"),
		preload("res://assets/audio/steps/water5.wav"),
		preload("res://assets/audio/steps/water6.wav"),
	],
	&"tile": [
		preload("res://assets/audio/steps/tile1.wav"),
		preload("res://assets/audio/steps/tile2.wav"),
		preload("res://assets/audio/steps/tile3.wav"),
		preload("res://assets/audio/steps/tile4.wav"),
		preload("res://assets/audio/steps/tile5.wav"),
		preload("res://assets/audio/steps/tile6.wav"),
	],
	&"stone": [
		preload("res://assets/audio/steps/stone1.wav"),
		preload("res://assets/audio/steps/stone2.wav"),
		preload("res://assets/audio/steps/stone3.wav"),
		preload("res://assets/audio/steps/stone4.wav"),
		preload("res://assets/audio/steps/stone5.wav"),
		preload("res://assets/audio/steps/stone6.wav"),
	],
	&"metal": [
		preload("res://assets/audio/steps/metal1.wav"),
		preload("res://assets/audio/steps/metal2.wav"),
		preload("res://assets/audio/steps/metal3.wav"),
		preload("res://assets/audio/steps/metal4.wav"),
		preload("res://assets/audio/steps/metal5.wav"),
		preload("res://assets/audio/steps/metal6.wav"),
	],
	&"gravel": [
		preload("res://assets/audio/steps/gravel1.wav"),
		preload("res://assets/audio/steps/gravel2.wav"),
		preload("res://assets/audio/steps/gravel3.wav"),
		preload("res://assets/audio/steps/gravel4.wav"),
		preload("res://assets/audio/steps/gravel5.wav"),
		preload("res://assets/audio/steps/gravel6.wav"),
	],
}

# Stage and room change within the same scene in the later chapters.
static func surface(scene: Node, foot: Vector2) -> StringName:
	match scene.scene_file_path:
		"res://world.tscn":
			return &"wood"
		"res://story/hospital/hospital.tscn", "res://story/police_station.tscn":
			return &"tile"
		"res://story/street/apartment_street.tscn":
			return &"stone" if foot.x < -42 else &"gravel"
		"res://story/street/station_street.tscn":
			return &"gravel" if foot.y >= -53 and foot.y <= 166 else &"stone"
		"res://story/forest/wreck.tscn":
			return &"metal"
		"res://story/forest/hollow_oak.tscn", "res://story/forest/dawn.tscn":
			return &"earth"
		"res://story/forest/gully_trail.tscn":
			return &"water" if Ground.in_pool(foot, Ground.TRAIL_POOLS) else &"earth"
		"res://story/forest/gully_bank.tscn":
			if Ground.in_pool(foot, Ground.BANK_POOLS):
				return &"water"
			return &"sand" if foot.y >= 0 else &"earth"
		Save.VESSEL_SCENE:
			match scene.get("stage"):
				Save.VESSEL_APARTMENT, Save.VESSEL_PIER: return &"wood"
				Save.VESSEL_ASYLUM, Save.VESSEL_HELEN, Save.VESSEL_DRY: return &"tile"
				Save.VESSEL_HYDRO: return &"stone" if foot.x < 170 else &"water"
				Save.VESSEL_STREET, Save.VESSEL_PARK: return &"gravel"
				Save.VESSEL_EBB: return &"sand"
				Save.VESSEL_CANNERY, Save.VESSEL_BRINE: return &"stone"
		Save.TEETH_SCENE:
			match scene.get("room"):
				4, 12: return &"wood"
				6: return &"water"
				7: return &"gravel"
				8: return &"wood" if foot.x >= 510 and foot.x <= 590 else &"stone"
				_: return &"stone"
	return &""


# The odd/even recordings are different feet. Keep a separate history per foot.
var rng := RandomNumberGenerator.new()
var previous := {}
var left := false


func next_clip(material: StringName) -> AudioStream:
	left = not left
	var foot := 0 if left else 1
	var history: Vector2i = previous.get(material, Vector2i(-1, -1))
	var take := rng.randi_range(0, 2)
	if take == history[foot]:
		take = (take + rng.randi_range(1, 2)) % 3
	history[foot] = take
	previous[material] = history
	return CLIPS[material][take * 2 + foot]
