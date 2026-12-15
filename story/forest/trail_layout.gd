extends RefCounted

const SIZE := Vector2i(2304, 768)
const ENTRY := Vector2(100, 416)
const EDGE_CHECKPOINT := Vector2(1730, 409)
const WRECK := Rect2(1925, 437, 340, 179)
const DOOR_RECT := Rect2(1975, 554, 47, 37)
const WRECK_FOOTPRINTS := [Rect2(1946, 488, 242, 105), Rect2(2188, 460, 47, 143)]
const PATROL_START := 619.0
const FIRST_VOICE := 481.0
const SECOND_VOICE := 1442.0
const EDGE_START := 1701.0
const EDGE_BARRIER := 1688.0
const PATROL := [
	Vector2(982, 314), Vector2(1290, 311),
	Vector2(1347, 458), Vector2(1080, 520),
]
# Waypoints are at torso height. Approach the hatch around the broken end of the hull.
const APPROACH := [
	Vector2(2110, 215), Vector2(2070, 390), Vector2(1912, 440),
	Vector2(1910, 587), Vector2(1998, 593),
]
const WRECK_SEARCH := [
	Vector2(1998, 593), Vector2(1900, 584), Vector2(1875, 448),
	Vector2(1976, 370), Vector2(1900, 420), Vector2(1900, 573),
]
const SIGN := Rect2(235, 335, 68, 45)
const LOG := Rect2(401, 486, 106, 37)
const STUMP := Rect2(864, 294, 30, 32)
const STUMP_ORIGIN := STUMP.position - Vector2(17, 18)
# Trace the wicks and roots without changing the inspection radius.
const STUMP_OUTLINE := [
	Vector2(24, -2), Vector2(33, -2), Vector2(36, 8), Vector2(42, 3),
	Vector2(50, 5), Vector2(51, 15), Vector2(58, 22), Vector2(59, 35),
	Vector2(66, 45), Vector2(64, 50), Vector2(48, 49), Vector2(43, 54),
	Vector2(34, 52), Vector2(26, 55), Vector2(19, 51), Vector2(7, 55),
	Vector2(6, 50), Vector2(-2, 49), Vector2(-2, 44), Vector2(5, 34),
	Vector2(6, 21), Vector2(12, 17), Vector2(15, 9), Vector2(21, 8), Vector2(24, -2)
]
const SIGIL := Rect2(1280, 222, 38, 50)
const PROPS := [Rect2(404, 489, 100, 31), Rect2(249, 363, 40, 16), Rect2(864, 303, 30, 22)]
const TREE_BLOCKS := [
	Rect2(730, 245, 76, 84), Rect2(954, 202, 77, 71), Rect2(1169, 351, 63, 76),
	Rect2(945, 446, 58, 77), Rect2(1281, 232, 36, 46), Rect2(1360, 289, 49, 58),
	Rect2(1511, 453, 46, 69), Rect2(1793, 314, 45, 63),
]
const BOUNDARIES := [
	Rect2(-48, 0, 72, 768), Rect2(2280, 0, 72, 768),
	Rect2(0, -48, 2304, 72), Rect2(0, 744, 2304, 72),
	Rect2(0, 0, 568, 288), Rect2(0, 557, 606, 211),
	Rect2(568, 0, 824, 170), Rect2(606, 595, 841, 173),
	Rect2(1392, 0, 280, 247), Rect2(1447, 545, 240, 223),
	Rect2(1672, 0, 300, 297), Rect2(1687, 640, 281, 128),
	Rect2(1972, 0, 332, 238),
]
const PATH := [
	Vector2(4, 438), Vector2(123, 450), Vector2(274, 414), Vector2(454, 364),
	Vector2(615, 380), Vector2(754, 428), Vector2(855, 452), Vector2(963, 418),
	Vector2(1060, 424), Vector2(1190, 456), Vector2(1340, 398), Vector2(1470, 385),
	Vector2(1648, 421), Vector2(1750, 475), Vector2(1840, 534), Vector2(1930, 596),
]
