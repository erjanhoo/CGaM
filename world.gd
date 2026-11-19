
extends Node2D

@onready var ground: TileMapLayer = $ground

@export var floor_width: int = 40
@export var floor_height: int = 30

func _ready() -> void:
	generate_floor()

func generate_floor() -> void:
	ground.clear()

	var start_x: int = -floor_width / 2
	var start_y: int = -floor_height / 2

	for x in range(start_x, start_x + floor_width):
		for y in range(start_y, start_y + floor_height):
			ground.set_cell(
				Vector2i(x, y),
				0,
				Vector2i(0, 0)
			)
