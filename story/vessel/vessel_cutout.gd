extends Node2D

const Coast = preload("res://story/coast_art.gd")

var subject: StringName
var gait := 0.0
var moving := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	if moving:
		gait += delta * 15.0
		queue_redraw()


func _draw() -> void:
	match subject:
		&"dory": _dory()
		&"dana": _dana()


func _dory() -> void:
	Coast.item(self,Coast.BOAT,Rect2(-83,-42,166,66),Color.WHITE,false)
	for at in [-42, 40]:
		var sweep := sin(gait + at) * 13.0
		draw_line(Vector2(at, -8), Vector2(at - 15 + sweep, 35), Color("#816951"), 2.0)
		draw_rect(Rect2(at - 19 + sweep, 31, 9, 4), Color("#ae8c66"))


func _dana() -> void:
	Coast.dana(self, Vector2.ZERO, [1,2,3,2][int(gait * .72) % 4])
