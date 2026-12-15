extends RefCounted

const LULLABY = preload("res://assets/audio/vessel/lullaby.wav")
const CHOIR = preload("res://assets/audio/vessel/choir.wav")
const CAVE_SONG = preload("res://assets/audio/vessel/cave_lullaby.wav")
const HUM = preload("res://assets/audio/vessel/amulet_hum.wav")
const GILLS = preload("res://assets/audio/vessel/gill_clicks.wav")
const CUT = preload("res://assets/audio/vessel/power_cut.wav")
const TIDE = preload("res://assets/audio/vessel/tide.wav")
const OARS = preload("res://assets/audio/vessel/oars.wav")
const CAVE = preload("res://assets/audio/vessel/cave_drips.wav")
const SLUICE = preload("res://assets/audio/vessel/sluice.wav")
const SIRENS = preload("res://assets/audio/vessel/sirens.wav")
const BREATH = preload("res://assets/audio/vessel/close_breath.wav")
const STATIC = preload("res://assets/audio/phone_line_static.wav")
const FOOTSTEP = preload("res://assets/audio/gully_mud_step.wav")
const DETECTED = preload("res://assets/audio/gully_detection.wav")


static func play(parent: Node, clip: AudioStream, volume: float, bus := &"World") -> AudioStreamPlayer:
	var audio := AudioStreamPlayer.new()
	audio.stream = clip
	audio.volume_db = volume
	audio.bus = bus
	parent.add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.play()
	return audio


static func positioned(parent: Node2D, clip: AudioStream, volume: float, distance: float) -> AudioStreamPlayer2D:
	var audio := AudioStreamPlayer2D.new()
	audio.stream = clip
	audio.volume_db = volume
	audio.bus = &"World"
	audio.max_distance = distance
	parent.add_child(audio)
	return audio
