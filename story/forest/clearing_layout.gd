extends RefCounted

const SIZE := Vector2i(1248, 720)
const SPAWN := Vector2(-366, 168)
const SEDAN := Vector2(-474, 132)
const CRUISER := Vector2(-392, -129)
const ERNIE := Vector2(-248, -114)
const OAK := Vector2(100, -207)
const GATE := Vector2(522, 51)
const GATE_BLOCK := Rect2(511, 9, 24, 83)
const GATE_EXIT := Rect2(548, 12, 76, 77)
const GATE_APPROACH := Rect2(429, -17, 115, 137)
const RETURN_BARRIER := Rect2(542, 8, 100, 86)
const TRUNK := Rect2(69, -250, 138, 104)
const CAR_SIZE := Vector2(76, 196)
const TARGETS := {
	&"ernie": Rect2(-275, -158, 54, 86),
	&"knot": Rect2(2, -20, 92, 40),
	&"scales": Rect2(203, -68, 92, 40),
	&"sigil": Rect2(OAK - Vector2(18, 18), Vector2(36, 36)),
	&"map": Rect2(251, 94, 41, 35),
	&"tracks": Rect2(310, 4, 101, 48),
	&"gate": Rect2(508, 6, 30, 89),
	&"tape": Rect2(-85, -192, 51, 111),
	&"sedan": Rect2(SEDAN - CAR_SIZE / 2, CAR_SIZE),
	&"cruiser": Rect2(CRUISER - Vector2(98, 38), Vector2(196, 76)),
}
const BLOCKS := [
	Rect2(-644, -380, 1288, 132), Rect2(-644, 244, 1288, 136),
	Rect2(-644, -290, 82, 572), Rect2(542, -290, 102, 301), Rect2(542, 90, 102, 210),
	TARGETS[&"sedan"], TARGETS[&"cruiser"], TRUNK,
	Rect2(5, -17, 86, 34), Rect2(206, -65, 86, 34),
	Rect2(254, 100, 32, 25),
	# Tape and the two fixed sides of the eastern gate.
	Rect2(-55, -189, 16, 36), Rect2(-65, -153, 16, 32), Rect2(-79, -121, 18, 37),
	Rect2(513, -98, 29, 109), Rect2(513, 90, 29, 110),
]


static func closest_point(id: StringName, bounds: Rect2, feet: Vector2) -> Vector2:
	# Stand at the roots to inspect the carving above them. Only outline the mark.
	if id == &"sigil":
		bounds.end.y = TRUNK.end.y
	return feet.clamp(bounds.position, bounds.end)


# The two parking spots and oak footprint changed since the original layout.
static func check_position(player: CharacterBody2D, feet: CollisionShape2D, extra: Rect2, fallback: Vector2) -> void:
	var size := (feet.shape as RectangleShape2D).size * player.scale
	var footprint := Rect2(feet.global_position - size * 0.5, size)
	for block: Rect2 in BLOCKS + [extra]:
		if block.intersects(footprint):
			player.position += fallback - feet.global_position
			return
