extends RefCounted

const LOBBY_SPAWN := Vector2(-382, 151)
const WARD_SPAWN := Vector2(95, 88)
const HELEN_AT := Vector2(221, -108)
const MARK_SPAWN := Vector2(320, -129)
const ARCHIVE_SPAWN := Vector2(434, 4)

const ROOM := Rect2(-520, -283, 1040, 552)
const NORTH_WALL := Rect2(-520, -283, 1040, 101)
const PARTITION_NORTH := Rect2(-77, -182, 34, 218)
const PARTITION_SOUTH := Rect2(-77, 145, 34, 124)
const WARD_GATE := Rect2(-77, 36, 34, 109)
const DESK := Rect2(-439, -155, 217, 60)
const BENCH := Rect2(-478, 89, 46, 78)
const WAITING_SEATS := Rect2(-267, 204, 114, 25)
const RADIATOR := Rect2(-187, -159, 55, 25)
const WARD_BED := Rect2(19, -157, 112, 100)
const WARD_TABLE := Rect2(148, -157, 42, 44)
const WARD_BOARD := Rect2(250, -154, 35, 41)
const FILE_CABINET := Rect2(320, 133, 143, 46)
const MARK := Rect2(292, -242, 76, 58)
const ARCHIVE := Rect2(391, -257, 93, 74)
const EXIT := Rect2(-455, 244, 101, 25)

const TARGETS := {
	&"register": Rect2(-341, -148, 46, 35),
	&"helen": Rect2(192, -204, 58, 97),
	&"mark": MARK,
	&"archive": ARCHIVE,
	&"exit": EXIT,
}
const REACH_FROM := {
	&"register": Vector2(-318, -67), &"helen": HELEN_AT,
	&"mark": Vector2(330, -151), &"archive": Vector2(439, -145), &"exit": Vector2(-404, 226),
}
const SOLID := [
	NORTH_WALL, PARTITION_NORTH, PARTITION_SOUTH, DESK, BENCH, WAITING_SEATS, RADIATOR,
	WARD_BED, WARD_TABLE, WARD_BOARD, FILE_CABINET,
	Rect2(-536, -182, 24, 460), Rect2(512, -182, 24, 460), Rect2(-520, 258, 1040, 20),
]
