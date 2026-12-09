extends RefCounted

const SIZE := Vector2i(1280, 760)
const BOUNDS := Rect2(-620, -344, 1240, 700)
const APARTMENT := Rect2(-455, -346, 360, 206)
const STATION := Rect2(-495, -345, 588, 201)
const APARTMENT_DOOR := Vector2(-271, -140)
const STATION_DOOR := Vector2(-176, -144)
const HOME_CAR := Vector2(125, -12)
const STATION_ARRIVAL_CAR := Vector2(-360, 116)
const STATION_CARS := [Vector2(208, -87), Vector2(398, -87), Vector2(492, 233)]
const LAMPS := [
	[Vector2(-484, -79), true], [Vector2(-180, -79), false],
	[Vector2(55, -79), true], [Vector2(537, -79), false],
	[Vector2(-399, 209), false], [Vector2(-60, 209), true], [Vector2(345, 209), true],
]
const POWER := [Vector2(-562, -116), Vector2(-292, -116), Vector2(-20, -116),
	Vector2(258, -115), Vector2(584, -115)]


static func building(station: bool) -> Rect2:
	return STATION if station else APARTMENT


static func entrance(station: bool) -> Vector2:
	return STATION_DOOR if station else APARTMENT_DOOR


static func car(station: bool) -> Vector2:
	return STATION_ARRIVAL_CAR if station else HOME_CAR


static func car_rect(center: Vector2) -> Rect2:
	return Rect2(center - Vector2(68, 27), Vector2(136, 54))
