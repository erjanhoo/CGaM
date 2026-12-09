extends Node

signal updated

const PATH := "user://presentation.cfg"
var instant_text := false
var motion := 1.0


func _ready() -> void:
	load_preferences()


func load_preferences() -> void:
	var config := ConfigFile.new()
	if config.load(PATH) == OK:
		instant_text = config.get_value("presentation", "instant_text", false) == true
		var stored: Variant = config.get_value("presentation", "motion", 1.0)
		motion = clampf(float(stored), 0.0, 1.0) if (stored is float or stored is int) and is_finite(float(stored)) else 1.0
	updated.emit()


func set_preferences(text: bool, distortion: float) -> void:
	instant_text = text
	motion = clampf(distortion, 0.0, 1.0)
	updated.emit()


func save_preferences() -> Error:
	var config := ConfigFile.new()
	config.set_value("presentation", "instant_text", instant_text)
	config.set_value("presentation", "motion", motion)
	return config.save(PATH)
