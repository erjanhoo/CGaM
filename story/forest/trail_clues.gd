extends Node2D

const Layout = preload("res://story/forest/trail_layout.gd")
const STUMP = preload("res://story/forest/trail_stump.png")
const LOG = preload("res://story/forest/woodland/log.png")
const OPEN = preload("res://story/forest/woodland/log_open.png")
const INK := Color("#13141f")
var inspecting: StringName
var time := 0.0
var angle := 0.0
var lift := 0
var opened := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = -2
	set_process(false)


# The second thought is only present if Joshua can see the clue and sanity permits.
func on_line() -> void:
	if inspecting == &"" or get_parent().dialogue.line_index != 1:
		return
	time = 0.0
	set_process(true)


func clear_inspection() -> void:
	inspecting = &""
	set_process(false)
	angle = 0
	lift = 0
	opened = false
	queue_redraw()


func _process(delta: float) -> void:
	time += delta
	var strength: float = Presentation.motion
	if time >= 1.8 or strength <= 0.0:
		clear_inspection()
		return
	match inspecting:
		&"log":
			opened = time > .08 and time < 1.12
		&"stump":
			# Two short, uneven flicks with a still interval between them.
			var kick := sin(PI * clampf(time / .33, 0, 1)) + .68 * sin(PI * clampf((time-.61)/.25, 0, 1))
			lift = roundi(kick * 5 * strength)
		&"sigil":
			angle = TAU * strength * pow(sin(PI*time/1.8), 2) * .48
	queue_redraw()


func _draw() -> void:
	draw_texture_rect(OPEN if opened else LOG, Rect2(394, 473, 120, 48), false)
	_sigil(Layout.SIGIL.get_center())
	draw_texture(STUMP, Layout.STUMP_ORIGIN)
	if lift > 0:
		# The fork of the upper tail occupies these last six pixel columns.
		var tail := Layout.STUMP_ORIGIN + Vector2(38, 23)
		draw_rect(Rect2(tail, Vector2(6, 7)), Color("#9a6643"))
		for i in 6:
			var column := tail + Vector2(i, -roundf(lift * (i + 1) / 6.))
			draw_texture_rect_region(STUMP, Rect2(column, Vector2(1, 7)), Rect2(38+i, 23, 1, 7))


func _sigil(at: Vector2) -> void:
	var spiral := PackedVector2Array()
	for step in range(34):
		var t := step / 33.0
		spiral.append((at + Vector2.from_angle(t * TAU * 2.0 + angle) * t * Vector2(13, 16)).snapped(Vector2(2, 2)))
	draw_polyline(spiral, INK, 5)
	draw_polyline(spiral, Color("#e3a476"), 2)
