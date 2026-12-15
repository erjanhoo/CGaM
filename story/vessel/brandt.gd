extends "res://characters/story_npc.gd"


func _ready() -> void:
	super._ready()
	sprite.animation_finished.connect(clear_story_pose)


func speak_to(listener: Vector2) -> void:
	face_toward(listener)
	var clip := StringName("talk_%s" % DIRECTIONS[facing])
	sprite.stop()
	play_story_pose(clip)
