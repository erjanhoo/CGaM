extends CharacterBody2D

const EDGE := Color("#131d24")
const SKIN := Color("#788984")
const COAT := Color("#425a55")
var frozen := false
var awake := false
var rise := 0.0
var dazzled := 0.0
var step := 0.0
var facing := Vector2.DOWN


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 2
	var outline := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 12.0
	outline.shape = shape
	add_child(outline)


func advance(delta: float, target: Vector2, lit: bool, player_at: Vector2) -> bool:
	if not awake:
		return false
	var changed := frozen != lit
	frozen = lit
	if frozen:
		dazzled = 0.42
		if changed:
			queue_redraw()
		return false
	if dazzled > 0.0:
		dazzled = maxf(0.0, dazzled - delta)
		if changed or dazzled == 0.0:
			queue_redraw()
		return false
	if rise > 0.0:
		rise = maxf(0.0, rise - delta)
		queue_redraw()
		return false
	var offset := target - global_position
	if offset.length_squared() > 335.0 * 335.0:
		return false
	if offset.length_squared() < 5.0 * 5.0:
		return false
	facing = offset.normalized()
	velocity = facing * 79.0
	move_and_slide()
	step += delta * 10.0
	queue_redraw()
	return global_position.distance_squared_to(player_at) < 25.0 * 25.0


func _draw() -> void:
	if rise > 0.0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, lerpf(1.0, 0.25, rise / 1.45)))
	var gait := 3.0 * roundf(sin(step))
	var tone := SKIN.lightened(0.21) if frozen or dazzled > 0.0 else SKIN
	draw_rect(Rect2(-18, -5, 36, 9), Color("#111c2369"))
	draw_rect(Rect2(-11, -23 + gait, 8, 24), EDGE)
	draw_rect(Rect2(5, -24 - gait, 9, 24), EDGE)
	draw_colored_polygon(PackedVector2Array([Vector2(-17, -43), Vector2(-10, -56), Vector2(12, -54),
		Vector2(19, -38), Vector2(15, -18), Vector2(-13, -17)]), EDGE)
	draw_rect(Rect2(-11, -49, 24, 26), COAT)
	draw_rect(Rect2(-14, -42, 5, 19), tone.darkened(0.23))
	draw_rect(Rect2(12, -41, 5, 21), tone.darkened(0.27))
	draw_rect(Rect2(-10, -66, 22, 17), tone)
	draw_rect(Rect2(-7, -70, 17, 6), tone.darkened(0.48))
	draw_rect(Rect2(-1 + 4 * signf(facing.x), -61, 4, 4), Color("#dbdbc0") if frozen else Color("#b1a788"))
	for i in 4:
		draw_rect(Rect2(-11 + i * 6, -49 + i % 2 * 4, 4, 2), COAT.lightened(0.36))
