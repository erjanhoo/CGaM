extends Node2D

const Layout = preload("res://story/forest/clearing_layout.gd")
const Cue = preload("res://story/interaction_cue.gd")
const GROUND = preload("res://story/forest/hollow_oak_floor.png")
const STREET = preload("res://story/street/home_overhead.png")
const PACK_CLOSED = preload("res://assets/replacements/props/backpack_closed.png")
const PACK_OPEN = preload("res://assets/replacements/props/backpack_open.png")
const INK := Color("#101622")
const SHADOW := Color("#080d19a1")
const GOLD := Color("#f7c359")
# Body under a folded canvas, drawn on a 23 by 10 grid.
const CANVAS := [
	"    ########           ",
	"  ##==++====#########  ",
	" #=++***+++==+++=====# ",
	"#=+++=+**+++++++++===# ",
	"#=++=+==+++++=++===+-# ",
	"#====+-==++=++===-=+-# ",
	"#-==+=--===++==----=-# ",
	"#--=---#--==----####-# ",
	" ##---#####---##    #  ",
	"   ###     ###         ",
]
var gate_open := false:
	set(value):
		gate_open = value
		queue_redraw()
var pack_open := false:
	set(value):
		pack_open = value
		queue_redraw()
var camera: Camera2D


static func place_prompt(cue: Cue, bounds: Rect2, feet: Vector2) -> void:
	cue.configure(bounds, 6.0)
	cue.clear_player(feet, -316.0)


func _ready() -> void:
	preload("res://story/forest/woodland_motion.gd").apply_wind(self, GROUND, false)
	z_index = -3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	camera = get_parent().get_node("Joshua/Camera2D")
	camera.limit_left = -624
	camera.limit_top = -360
	camera.limit_right = 624
	camera.limit_bottom = 360
	get_viewport().size_changed.connect(_resize)
	_resize()
	for actor_name in ["Joshua", "Ernie"]:
		var actor := get_parent().get_node(actor_name)
		var shadow := Polygon2D.new()
		shadow.polygon = PackedVector2Array([Vector2(-27, 0), Vector2(-16, -6),
			Vector2(16, -6), Vector2(27, 0), Vector2(17, 6), Vector2(-17, 6)])
		shadow.position.y = 47 if actor_name == "Joshua" else 43
		shadow.color = SHADOW
		shadow.show_behind_parent = true
		actor.add_child(shadow)


func _resize() -> void:
	var ratio := get_viewport_rect().size / Vector2(Layout.SIZE)
	camera.zoom = Vector2.ONE * maxf(ratio.x, ratio.y)


func _draw() -> void:
	var size := Vector2(Layout.SIZE)
	draw_texture_rect(GROUND, Rect2(-size / 2, size), false)
	_car(Layout.SEDAN, false)
	_car(Layout.CRUISER, true)
	_tarp(Layout.TARGETS[&"knot"], Color("#9a989a"), false)
	_tarp(Layout.TARGETS[&"scales"], Color("#788991"), true)
	_sigil()
	_pack()
	_tracks()
	_gate(Layout.GATE)
	_tape(Vector2(-75, -93), Vector2(-44, -186))
	_marker(Vector2(-11, 20), 1)
	_marker(Vector2(192, -28), 2)
	_marker(Vector2(139, -146), 3)
	_marker(Vector2(293, 114), 4)
	_marker(Vector2(313, 58), 5)


func _car(at: Vector2, police: bool) -> void:
	# Use the roof, hood and trunk from the same sedan parked outside Joshua's home.
	draw_set_transform(at, PI / 2 if police else 0.0)
	var shape := PackedVector2Array([Vector2(-26,-98), Vector2(26,-98), Vector2(38,-81),
		Vector2(38,91), Vector2(32,98), Vector2(-32,98), Vector2(-38,91), Vector2(-38,-81)])
	var uv := PackedVector2Array()
	for point in shape:
		uv.append((Vector2(928,577) + point * Vector2(1.78,1.78)) / STREET.get_size())
	draw_rect(Rect2(-41,-90,83,191), SHADOW)
	draw_colored_polygon(shape, Color.WHITE, uv, STREET)
	if police:
		var ivory := Color("#c0c9d0")
		draw_rect(Rect2(-27,-93,54,38), ivory)
		draw_rect(Rect2(-32,-86,64,29), ivory.darkened(.14))
		draw_rect(Rect2(-26,-23,52,55), ivory)
		draw_rect(Rect2(-35,-23,5,60), ivory)
		draw_rect(Rect2(30,-23,5,60), ivory)
		draw_rect(Rect2(-31,65,62,13), ivory.darkened(.21))
		draw_rect(Rect2(-34,-9,68,19), INK)
		draw_rect(Rect2(-30,-6,26,11), Color("#fb4446"))
		draw_rect(Rect2(4,-6,26,11), Color("#4e8bff"))
		for x in [-28,16]:
			draw_rect(Rect2(x,-98,12,6), Color("#fff3c1"))
	draw_set_transform(Vector2.ZERO)


func _tarp(bounds: Rect2, cloth: Color, reverse: bool) -> void:
	draw_rect(Rect2(bounds.position + Vector2(5,11), bounds.size - Vector2(10,16)), SHADOW)
	var shades := {"#": INK, "-": cloth.darkened(.41), "=": cloth.darkened(.17),
			"+": cloth, "*": cloth.lightened(.22)}
	for row in CANVAS.size():
		var pixels: String = CANVAS[row]
		for col in pixels.length():
			if pixels[col] == " ":
				continue
			var x := 22 - col if reverse else col
			draw_rect(Rect2(bounds.position + Vector2(x, row)*4, Vector2(4,4)), shades[pixels[col]])


func _sigil() -> void:
	# A pale spiral leading into a five-pointed star on the oak's left root.
	draw_set_transform(Layout.OAK)
	var cut := PackedVector2Array([Vector2(0,1),Vector2(0,-4),Vector2(-6,-4),
		Vector2(-6,5),Vector2(5,5),Vector2(5,-9),Vector2(-11,-9),
		Vector2(-11,10),Vector2(11,10),Vector2(11,-4)])
	var star := PackedVector2Array([Vector2(11,-17),Vector2(15,-4),Vector2(4,-12),
		Vector2(18,-12),Vector2(7,-4),Vector2(11,-17)])
	for line in [cut,star]:
		draw_polyline(line, Color("#23151b"), 4.0)
		draw_polyline(line, Color("#aa7452"), 2.0)
	draw_set_transform(Vector2.ZERO)


func _pack() -> void:
	var texture := PACK_OPEN if pack_open else PACK_CLOSED
	var scale_factor := 0.85
	var center: Vector2 = Layout.TARGETS[&"map"].get_center()
	draw_rect(Rect2(center + Vector2(-19,10),Vector2(38,8)),SHADOW)
	draw_texture_rect(texture, Rect2(center - Vector2(34,34)*scale_factor,
			texture.get_size()*scale_factor),false)


func _tracks() -> void:
	for i in 27:
		var p := Vector2(305+i*8, 13+roundf(sin(i*.31)*3)*3 + i)
		for shift in [0,17]:
			var start := p + Vector2(0,shift)
			draw_rect(Rect2(start,Vector2(9,5)), Color("#1c1b28"))
			if i % 4 != 1:
				draw_rect(Rect2(start+Vector2(1,5),Vector2(7,2)), Color("#645655"))
		if i % 5 == 0:
			draw_rect(Rect2(p-Vector2(2,11),Vector2(8,5)),Color("#201e2a"))


func _marker(at: Vector2, number: int) -> void:
	draw_rect(Rect2(at+Vector2(-3,3),Vector2(24,17)),SHADOW)
	draw_rect(Rect2(at,Vector2(18,16)),GOLD)
	draw_rect(Rect2(at+Vector2(-2,14),Vector2(22,4)),Color("#b57a38"))
	const DIGITS := [[2,6,2,2,7], [7,1,7,4,7], [7,1,7,1,7], [5,5,7,1,1], [7,4,7,1,7]]
	for y in 5:
		for x in 3:
			if DIGITS[number-1][y] & (1 << (2-x)):
				draw_rect(Rect2(at+Vector2(6+x*2,2+y*2),Vector2(2,2)),INK)


func _tape(a: Vector2, b: Vector2) -> void:
	for post in [a,b]:
		draw_rect(Rect2(post-Vector2(6,8),Vector2(12,23)),INK)
		draw_rect(Rect2(post-Vector2(4,6),Vector2(8,18)),Color("#80533a"))
		draw_rect(Rect2(post-Vector2(4,6),Vector2(8,5)),Color("#c19967"))
	draw_line(a,b,INK,11)
	draw_line(a,b,GOLD,7)
	var count := maxi(1,roundi(a.distance_to(b)/15.0))
	for i in count:
		draw_line(a.lerp(b,float(i)/count),a.lerp(b,(i+.37)/count),INK,7)


func _gate(at: Vector2) -> void:
	draw_set_transform(at)
	for side in [-1,1]:
		for i in 3:
			var y: int = side*(43+i*35)
			draw_rect(Rect2(-6,mini(y,y+side*35),12,35),INK)
			draw_rect(Rect2(-3,mini(y,y+side*35),7,35),Color("#70513d"))
			draw_rect(Rect2(-10,y-9,20,19),INK)
			draw_rect(Rect2(-7,y-7,14,13),Color("#ac8053"))
			draw_rect(Rect2(-5,y-5,8,7),Color("#77543a"))
	if gate_open:
		draw_line(Vector2(-70,67), Vector2(5,57),Color("#765340"),11)
		_tape(Vector2(0,-41),Vector2(-25,-69))
		_tape(Vector2(0,41),Vector2(-43,65))
	else:
		draw_line(Vector2(-6,-41),Vector2(6,41),Color("#856843"),16)
		_tape(Vector2(-5,-40),Vector2(6,41))
	draw_set_transform(Vector2.ZERO)
