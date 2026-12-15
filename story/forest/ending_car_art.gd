extends Node2D

const CABIN = preload("res://assets/replacements/car/sedan_cabin.png")
const RAIN = preload("res://assets/replacements/car/sedan_windshield_rain.png")
const HAND = preload("res://assets/replacements/car/sedan_raised_hand.png")
const WHALE = preload("res://assets/replacements/car/sedan_wooden_whale.png")


func _draw() -> void:
	draw_texture(CABIN, Vector2.ZERO)
	draw_texture(RAIN, Vector2.ZERO)
	draw_texture(HAND, Vector2.ZERO)
	draw_texture(WHALE, Vector2.ZERO)
