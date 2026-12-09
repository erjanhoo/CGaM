extends RefCounted

const SIZE := Vector2i(2304, 768)
const ENTRY := Vector2(100, 416)
const EDGE_CHECKPOINT := Vector2(1730, 409)
const DOOR_RECT := Rect2(1972, 554, 59, 56)
const WRECK_BODY := Rect2(1968, 567, 265, 123)
const PATROL_START := 619.0
const FIRST_VOICE := 481.0
const SECOND_VOICE := 1442.0
const EDGE_START := 1701.0
const EDGE_BARRIER := 1688.0
const PATROL := [
	Vector2(982, 314), Vector2(1290, 311),
	Vector2(1347, 458), Vector2(1080, 520),
]
const APPROACH := [Vector2(2110, 215), Vector2(2110, 389), Vector2(2087, 520), Vector2(2004, 540)]
const SIGN := Rect2(235, 335, 68, 45)
const LOG := Rect2(401, 486, 106, 37)
const STUMP := Rect2(864, 294, 30, 32)
const SIGIL := Rect2(1273, 198, 46, 66)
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
	Vector2(9, 389), Vector2(143, 369), Vector2(295, 393), Vector2(476, 411),
	Vector2(650, 396), Vector2(785, 377), Vector2(920, 416), Vector2(1089, 424),
	Vector2(1250, 475), Vector2(1450, 400), Vector2(1590, 373), Vector2(1725, 414),
	Vector2(1817, 463), Vector2(1872, 533), Vector2(2006, 544),
]
