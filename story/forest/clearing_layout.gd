extends RefCounted

const SIZE := Vector2i(1248, 720)
const SPAWN := Vector2(-390, 184)
const SEDAN := Vector2(-500, 196)
const CRUISER := Vector2(-354, -146)
const ERNIE := Vector2(-248, -114)
const OAK := Vector2(130, -160)
const GATE := Vector2(522, 31)
const GATE_BLOCK := Rect2(515, -10, 20, 79)
const GATE_EXIT := Rect2(548, -2, 69, 71)
const TARGETS := {
	&"ernie": Rect2(-275, -158, 54, 86),
	&"knot": Rect2(9, -16, 84, 38),
	&"scales": Rect2(204, -61, 79, 36),
	&"sigil": Rect2(114, -187, 32, 35),
	&"map": Rect2(252, 97, 34, 29),
	&"tracks": Rect2(304, -4, 102, 44),
	&"gate": Rect2(509, -10, 28, 79),
	&"tape": Rect2(-79, -186, 37, 93),
	&"sedan": Rect2(-573, 161, 144, 64),
	&"cruiser": Rect2(-427, -179, 144, 64),
}
const BLOCKS := [
	Rect2(-644, -380, 1288, 132), Rect2(-644, 244, 1288, 136),
	Rect2(-644, -290, 82, 572), Rect2(542, -290, 102, 278), Rect2(542, 71, 102, 217),
	Rect2(-572, 163, 142, 61), Rect2(-426, -178, 142, 61),
	Rect2(99, -249, 62, 116),
	Rect2(12, -13, 77, 32), Rect2(207, -59, 72, 31),
	Rect2(254, 100, 28, 23),
]
