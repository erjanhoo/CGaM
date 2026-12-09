extends ColorRect

const PROLOGUE := "res://world.tscn"
const MENU := "res://menu/MainMenu.tscn"


func _ready() -> void:
	_open_starting_scene.call_deferred()


func _open_starting_scene() -> void:
	# F5 previews the narrative in the editor; the shipped game opens the menu.
	var scene := PROLOGUE if OS.has_feature("editor") else MENU
	var error := get_tree().change_scene_to_file(scene)
	if error != OK:
		push_error("Could not open %s: %s" % [scene, error_string(error)])
