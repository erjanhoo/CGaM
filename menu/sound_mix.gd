extends Node

const PATH := "user://audio.cfg"
const CHANNELS: Array[StringName] = [&"Master", &"Music", &"SFX"]
var levels := {&"Master": 100.0, &"Music": 100.0, &"SFX": 100.0}
var save_timer := Timer.new()
var changed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	save_timer.one_shot = true
	save_timer.wait_time = 0.3
	save_timer.timeout.connect(flush)
	add_child(save_timer)
	load_preferences()


func _exit_tree() -> void:
	flush()


func load_preferences() -> void:
	var config := ConfigFile.new()
	config.load(PATH)
	for channel in CHANNELS:
		var value: Variant = config.get_value("volume", String(channel), 100.0)
		levels[channel] = clampf(float(value), 0.0, 100.0) if (value is float or value is int) and is_finite(float(value)) else 100.0
		_apply(channel)


func set_level(channel: StringName, value: float) -> void:
	if not levels.has(channel):
		return
	value = clampf(value, 0.0, 100.0)
	if is_equal_approx(float(levels[channel]), value):
		return
	levels[channel] = value
	_apply(channel)
	changed = true
	save_timer.start()


func flush() -> void:
	if not changed:
		return
	var config := ConfigFile.new()
	for channel in CHANNELS:
		config.set_value("volume", String(channel), levels[channel])
	var error := config.save(PATH)
	if error == OK:
		changed = false
	else:
		push_warning("Audio preferences could not be saved: " + error_string(error))


func _apply(channel: StringName) -> void:
	var index := AudioServer.get_bus_index(channel)
	if index < 0:
		return
	var ratio := float(levels[channel]) / 100.0
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(ratio, 0.0001)))
	AudioServer.set_bus_mute(index, ratio == 0.0)
