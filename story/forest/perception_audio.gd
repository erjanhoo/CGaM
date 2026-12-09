extends Node

const AIR = preload("res://assets/audio/low_sanity_breath.wav")
const ROOM_LEVELS := [0.0, 0.10, 0.04, 0.0]
const CUTOFFS := [18000.0, 920.0, 3300.0, 18000.0]
const SILENT := -72.0

var hearing: AudioEffectLowPassFilter
var distance: AudioEffectReverb
var breath := AudioStreamPlayer.new()
var transition: Tween
var level := 3
var underwater := false
var active := false


func attach(meter: Control) -> void:
	var index := AudioServer.get_bus_index(&"World")
	if index < 0 or AudioServer.get_bus_effect_count(index) < 2:
		return
	hearing = AudioServer.get_bus_effect(index, 0) as AudioEffectLowPassFilter
	distance = AudioServer.get_bus_effect(index, 1) as AudioEffectReverb
	if hearing == null or distance == null:
		return
	breath.stream = AIR
	breath.bus = &"World"
	breath.volume_db = SILENT
	add_child(breath)
	level = meter.get("level")
	active = true
	meter.connect("level_changed", _set_level)
	_update_mix(0.2)


func set_underwater(value: bool) -> void:
	underwater = value
	if active:
		_update_mix(0.48)


func _set_level(value: int) -> void:
	level = value
	_update_mix(0.7)


func _update_mix(seconds: float) -> void:
	if transition and transition.is_running():
		transition.kill()
	var cutoff: float = 540.0 if underwater else CUTOFFS[level]
	var wet: float = 0.34 if underwater else ROOM_LEVELS[level]
	var breathing := level == 1 and not underwater
	var breath_target := -24.0 if breathing else SILENT
	if breathing and not breath.playing:
		breath.play()
	transition = create_tween().set_parallel()
	transition.set_trans(Tween.TRANS_SINE)
	transition.tween_property(hearing, "cutoff_hz", cutoff, seconds)
	transition.tween_property(distance, "wet", wet, seconds)
	transition.tween_property(breath, "volume_db", breath_target, seconds)
	if not breathing:
		transition.chain().tween_callback(breath.stop)


func _exit_tree() -> void:
	if active:
		if transition:
			transition.kill()
		hearing.cutoff_hz = CUTOFFS[3]
		distance.wet = ROOM_LEVELS[3]
