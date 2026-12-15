extends RefCounted

const BASES := [
	preload("res://assets/replacements/forest/tree_lean_base.png"),
	preload("res://assets/replacements/forest/tree_fork_base.png"),
	preload("res://assets/replacements/forest/tree_pine_base.png"),
]
const CANOPIES := [
	preload("res://assets/replacements/forest/tree_lean_canopy.png"),
	preload("res://assets/replacements/forest/tree_fork_canopy.png"),
	preload("res://assets/replacements/forest/tree_pine_canopy.png"),
]
const OAK = preload("res://assets/replacements/forest/oak_base.png")
const OAK_CANOPY = preload("res://assets/replacements/forest/oak_canopy.png")
const OAK_SIGIL = preload("res://assets/replacements/forest/oak_sigil.png")
const TREE_ANCHOR := Vector2(96, 246)
const OAK_ANCHOR := Vector2(160, 374)


static func draw_tree(canvas: Node2D, foot: Vector2, zoom: Vector2, variant: int,
		draw_base: bool, draw_canopy: bool, tone: Color) -> void:
	var bounds := Rect2(foot - TREE_ANCHOR * zoom, BASES[variant].get_size() * zoom)
	if draw_base:
		canvas.draw_texture_rect(BASES[variant], bounds, false, tone)
	if draw_canopy:
		canvas.draw_texture_rect(CANOPIES[variant], bounds, false, tone)


static func draw_oak(canvas: Node2D, foot: Vector2, zoom: float, foreground: bool) -> void:
	var bounds := Rect2(foot - OAK_ANCHOR * zoom, OAK.get_size() * zoom)
	canvas.draw_texture_rect(OAK_CANOPY if foreground else OAK, bounds, false)
	if not foreground:
		canvas.draw_texture_rect(OAK_SIGIL, bounds, false)
