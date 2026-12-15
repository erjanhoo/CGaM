extends Node2D

signal answered

@export var painted_phone := false
@export var interaction_radius: float = 104.0

@onready var ring_player: AudioStreamPlayer2D = $Ring

var ringing: bool = false
var pulse: float = 0.0


func _ready() -> void:
	ring_player.finished.connect(_repeat_ring)
	set_process(false)


func start_ringing() -> void:
	ringing = true
	pulse = 0.0
	ring_player.play()
	set_process(true)


func can_answer(listener_position: Vector2) -> bool:
	return ringing and global_position.distance_squared_to(listener_position) <= interaction_radius * interaction_radius


func try_answer(listener_position: Vector2) -> bool:
	if not can_answer(listener_position):
		return false
	ringing = false
	ring_player.stop()
	set_process(false)
	queue_redraw()
	answered.emit()
	return true


func _repeat_ring() -> void:
	if ringing:
		pulse = 0.0
		ring_player.play()


func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()


func _draw() -> void:
	if not painted_phone:
		draw_rect(Rect2(-24, -10, 50, 30), Color("#211b21"))
		draw_rect(Rect2(-22, -12, 44, 28), Color("#2f323b"))
		draw_rect(Rect2(-28, -16, 56, 8), Color("#3e444d"))
		draw_rect(Rect2(-26, -18, 52, 4), Color("#555963"))
		draw_rect(Rect2(-10, -4, 20, 12), Color("#9c896b"))
		draw_rect(Rect2(-6, -8, 12, 20), Color("#9c896b"))
		draw_rect(Rect2(-4, -2, 8, 8), Color("#525150"))
		draw_rect(Rect2(-18, 12, 36, 4), Color("#24262d"))

	if ringing and (pulse < 0.30 or (pulse >= 0.43 and pulse < 0.73)):
		var progress := fmod(pulse, 0.43) / 0.30
		var radius := (21.0 if painted_phone else 32.0) + progress * 12.0
		var color := Color(0.88, 0.80, 0.65, 0.75 * (1.0 - progress))
		draw_arc(Vector2.ZERO, radius, -0.72, 0.72, 14, color, 1.8, true)
		draw_arc(Vector2.ZERO, radius, PI - 0.72, PI + 0.72, 14, color, 1.8, true)
