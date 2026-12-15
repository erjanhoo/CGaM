extends Node2D

const DROP = preload("res://assets/audio/cabin_drop.wav")
const GLOW = preload("res://assets/lighting/lantern_light.png")
const POOLS := [Vector2(-217, 2), Vector2(283, -38), Vector2(310, 140)]
var timer := 0.6
var index := 0
var lamp := PointLight2D.new()
var drip := AudioStreamPlayer2D.new()
var elapsed := 0.0


func _ready() -> void:
	z_index = -2
	lamp.position = Vector2(398, -188)
	lamp.texture = GLOW
	lamp.texture_scale = 1.25
	lamp.color = Color("#f34b37")
	add_child(lamp)
	drip.stream = DROP
	drip.bus = &"World"
	drip.volume_db = -21
	add_child(drip)


func _process(delta: float) -> void:
	elapsed += delta
	timer += delta
	if timer > 2.45:
		timer = 0
		index = (index + 1) % POOLS.size()
	if timer >= 0.36 and timer - delta < 0.36:
		drip.position = POOLS[index]
		drip.pitch_scale = 0.87 + index * 0.12
		drip.play()
	var dim := smoothstep(0.75, 0.97, sin(elapsed * 2.1 + sin(elapsed * 4.4)))
	lamp.energy = 0.84 - dim * 0.62 * Presentation.motion
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(387, -192, 22, 7), Color("#691f22").lerp(Color("#ff9f66"), lamp.energy))
	for point: Vector2 in POOLS:
		draw_rect(Rect2(point - Vector2(23, 3), Vector2(46, 7)), Color("#121c368c"))
		draw_rect(Rect2(point - Vector2(15, 6), Vector2(30, 12)), Color("#2334549a"))
		draw_rect(Rect2(point - Vector2(16, 1), Vector2(11, 2)), Color("#7292a5"))
	var p: Vector2 = POOLS[index]
	if timer < 0.36:
		draw_rect(Rect2(p - Vector2(1, roundf(93 * (1.0 - pow(timer / .36, 2)))), Vector2(3, 6)), Color("#c3dbe8"))
	elif timer < .97:
		var t := (timer - .36) / .61
		for i in 20:
			var offset := Vector2.from_angle(i * TAU / 20.0) * Vector2(20, 6) * t
			draw_rect(Rect2(p + offset.snapped(Vector2(2, 2)), Vector2(3, 2)), Color(.7, .86, 1, 1-t))
