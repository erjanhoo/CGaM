extends Node2D

const Coast = preload("res://story/coast_art.gd")
const Detail = preload("res://story/surface_detail.gd")

const SAVE = preload("res://story/checkpoint_store.gd")
const FONT = preload("res://assets/fonts/LanaPixel.ttf")
const LAYOUT = preload("res://story/vessel/vessel_layout.gd")
const EMPTY_PEG = preload("res://assets/replacements/props/joshua_coat_peg.png")
const HANGING_COAT = preload("res://assets/replacements/props/joshua_coat_hanging.png")
const COAT_KEYS = preload("res://assets/replacements/props/joshua_coat_keys.png")
const INK := Color("#101820")
const TEAL := Color("#1a3636")
const PAPER := Color("#d3c7a5")
const RUST := Color("#825849")
const RED := Color("#a73341")
const BRICK := Color("#435457")

var stage: StringName
var map: Dictionary
var flags: Dictionary
var local: Dictionary
var reveal := false


const ROOMS := {
	SAVE.VESSEL_ASYLUM: [Coast.WARD, 159],
	SAVE.VESSEL_HELEN: [Coast.WARD, 140],
	SAVE.VESSEL_HYDRO: [Coast.WORKS, 112],
	SAVE.VESSEL_PARK: [Coast.PARK, 142],
	SAVE.VESSEL_STREET: [Coast.STREET, 166],
	SAVE.VESSEL_CANNERY: [Coast.WORKS, 131],
	SAVE.VESSEL_DRY: [Coast.WARD, 123],
	SAVE.VESSEL_BRINE: [Coast.WORKS, 115],
	SAVE.VESSEL_PIER: [Coast.PIER, 154],
	SAVE.VESSEL_EBB: [Coast.EBB, 95],
}


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _draw() -> void:
	if ROOMS.has(stage):
		var plate: Array = ROOMS[stage]
		draw_rect(Rect2(-800,-800,3200,2400),Color("080e15"))
		Coast.ground(self,plate[0],map.size,plate[1],Color(1.23,1.23,1.23))
	match stage:
		SAVE.VESSEL_APARTMENT: _apartment()
		SAVE.VESSEL_ASYLUM: _asylum()
		SAVE.VESSEL_HYDRO: _hydro()
		SAVE.VESSEL_HELEN: _helen()
		SAVE.VESSEL_PARK: _park()
		SAVE.VESSEL_STREET: _street()
		SAVE.VESSEL_CANNERY: _cannery()
		SAVE.VESSEL_DRY: _dry()
		SAVE.VESSEL_BRINE: _brine()
		SAVE.VESSEL_PIER: _pier()
		SAVE.VESSEL_EBB: _ebb()


func _apartment() -> void:
	var outside := Color("#181820")
	draw_rect(Rect2(-600, -600, 2160, 600), outside)
	draw_rect(Rect2(-600, 640, 2160, 600), outside)
	draw_rect(Rect2(-600, 0, 600, 640), outside)
	draw_rect(Rect2(960, 0, 600, 640), outside)
	for i in 8:
		draw_colored_polygon(PackedVector2Array([Vector2(570 + i * 16, 31), Vector2(579 + i * 16, 31),
			Vector2(502 + i * 16, 290), Vector2(462 + i * 16, 290)]), Color("#b5c4d018"))
	if not local.has(&"whale"):
		_whale(Vector2(268, 148))
	_paper(Vector2(147, 152), Vector2(37, 19))
	_prop(Rect2(379, 118, 26, 21), Color("#746757"))
	draw_rect(Rect2(384, 122, 15, 12), Color("#717776"))
	draw_line(Vector2(393, 121), Vector2(389, 135), Color("#bcaa91"), 1.0)
	_prop(Rect2(785, 43, 56, 43), Color("#524441"))
	draw_rect(Rect2(828, 67, 6, 3), Color("#c39c65"))
	draw_rect(Rect2(156, 153, 4, 16), RUST)
	_prop(Rect2(443, 604, 82, 37), Color("#545050"))
	draw_line(Vector2(454, 607), Vector2(510, 607), Color("#9e856d"), 2)
	var foot := LAYOUT.COAT_STAND_FOOT
	draw_rect(Rect2(foot.position + Vector2(3, 3), foot.size), INK)
	draw_rect(foot, Color("#514239"))
	draw_rect(Rect2(LAYOUT.COAT_PEG + Vector2(-3, -3), Vector2(6, 65)), Color("#514239"))
	draw_rect(Rect2(LAYOUT.COAT_PEG + Vector2(-2, 0), Vector2(1, 62)), Color("#81705a"))
	var zoom := 0.82
	var coat_bounds := Rect2(LAYOUT.COAT_PEG - Vector2(40, 11) * zoom, HANGING_COAT.get_size() * zoom)
	draw_texture_rect(EMPTY_PEG, coat_bounds, false)
	if not local.has(&"coat"):
		draw_texture_rect(HANGING_COAT, coat_bounds, false)
		draw_texture_rect(COAT_KEYS, coat_bounds, false)


func _asylum() -> void:
	_brickwork(Rect2(527, 26, 25, 250), BRICK)
	_brickwork(Rect2(527, 378, 25, 178), BRICK)
	_brickwork(Rect2(1044, 36, 28, 241), BRICK)
	_brickwork(Rect2(1044, 380, 28, 175), BRICK)
	if not local.has(&"wing"):
		_prop(Rect2(527, 279, 26, 98), Color("#3a4c53"))
	if not local.has(&"ward"):
		_prop(Rect2(1044, 278, 28, 101), Color("#465351"))
	for x in [577, 754, 960]:
		Coast.item(self, Coast.CABINET, Rect2(x, 106, 43, 90))
	Coast.item(self, Coast.DESK, Rect2(283, 150, 146, 97))
	_paper(Vector2(288, 218), Vector2(22, 14))
	Coast.item(self,Coast.PORTRAIT,Rect2(428,121,41,65))
	_label(Vector2(290, 127), "РЕГИСТРАТУРА", PAPER)
	_label(Vector2(915, 97), "ПАЛАТА 07", PAPER)
	_label(Vector2(896, 472), "ГИДРОТЕРАПИЯ", PAPER.darkened(0.20))
	Coast.item(self, Coast.BED, Rect2(1217, 158, 118, 88))
	_prop(LAYOUT.HELEN_TRACING_BOARD, Color("#5a6e69"))
	_sigil(LAYOUT.HELEN_TRACING_BOARD.position + Vector2(11, 7), 0.7, PAPER.darkened(0.14))
	_sigil(Vector2(605, 211), 1.0, PAPER)
	for i in 3:
		var p: Vector2 = [Vector2(704, 436), Vector2(805, 211), Vector2(900, 429)][i]
		_chalk(p, i)


func _hydro() -> void:
	draw_rect(Rect2(24,111,1060,437), Color("17536376"))
	_steps(Rect2(66, 235, 103, 68))
	for i in 26:
		var x := 238 + (i * 389) % 814
		var y := 198 + (i * 113) % 327
		_draw_shine(Vector2(x, y), 14 + i % 31, Color("#50657270"))
	for index in map.blocks.size():
		var rect: Rect2 = map.blocks[index]
		Coast.item(self, Coast.BATH, Rect2(rect.position-Vector2(1,21),rect.size+Vector2(2,24)))
		_label(rect.position + Vector2(4, 60), "%02d" % (index + 1), PAPER.darkened(0.32))
	_label(Vector2(79, 264), "ЛЕСТНИЦА", PAPER)
	Coast.item(self, Coast.SWITCH, Rect2(817,116,49,54))
	draw_rect(Rect2(835, 149, 10, 12), Color("#d6aa67") if local.has(&"lamp") else RED)
	_prop(Rect2(509, 243, 46, 40), Color("#4c5756"))
	for x in range(517, 552, 6):
		draw_rect(Rect2(x, 248, 2, 30), INK)
	if local.has(&"amulet"):
		_sigil(Vector2(531, 262), 0.58, PAPER)
	for i in 6:
		Coast.item(self,Coast.ROCKS,Rect2(985+posmod(33*i,74),114+55*i,76,48))
	draw_colored_polygon(PackedVector2Array([Vector2(1092, 112), Vector2(1005, 267),
		Vector2(1024, 292), Vector2(990, 476), Vector2(1118, 491)]), INK)


func _helen() -> void:
	Coast.item(self, Coast.BED, Rect2(146,142,112,84))
	Coast.item(self, Coast.STAND, Rect2(264,158,50,67))
	draw_rect(Rect2(482,79,5,4), RED)
	for i in 23:
		var at := Vector2(263 + (i * 57) % 381, 166 + (i * 57) % 75)
		_sigil(at, 0.25 + float(i % 5) * 0.08, Color("#293739"))
	if reveal:
		var marks := PackedVector2Array([Vector2(363, 188), Vector2(408, 201), Vector2(470, 170),
			Vector2(511, 190), Vector2(555, 176), Vector2(616, 196)])
		draw_polyline(marks, PAPER, 3.0)
		for i in marks.size():
			draw_rect(Rect2(marks[i], Vector2(4, 4)), RED)
		_label(Vector2(476, 243), "ИННСМУТ", PAPER)


func _park() -> void:
	_car(Rect2(252, 171, 183, 52), true)
	_car(Rect2(691, 434, 160, 48), false)
	if local.has(&"envelope"):
		for id: StringName in [&"photo", &"transcript", &"report"]:
			if not local.has(id):
				var bounds: Rect2 = map.cue_bounds[id]
				_paper(bounds.position, bounds.size)


func _street() -> void:
	for rect: Rect2 in map.blocks.slice(3):
		Coast.item(self, Coast.CRATE, Rect2(rect.position-Vector2(0,20),rect.size+Vector2(0,21)))
	Coast.item(self,Coast.FISH,Rect2(507,206,106,83))
	_label(Vector2(502,196), "РЫБНЫЙ РЫНОК", PAPER)
	_prop(Rect2(275, 195, 77, 29), Color("#4d5145"))
	_paper(Vector2(290, 201), Vector2(24, 13))
	_label(Vector2(1221, 206), "ХАЛЛОРАН И СЫНОВЬЯ", PAPER)
	_label(Vector2(385, 180), "ГИЛМАН", PAPER.darkened(0.18))
	draw_colored_polygon(PackedVector2Array([Vector2(1097, 174), Vector2(1106, 168),
		Vector2(1114, 168), Vector2(1122, 174), Vector2(1124, 188), Vector2(1094, 188)]), Color("#796b56"))
	for i in 11:
		# Real tracks stop short of the pools and follow the dry side of the alley.
		var p := Vector2(672 + i * 55.0, 386 + 22.0 * sin(i * 0.8))
		draw_rect(Rect2(p, Vector2(8, 4)), Color("#a66a65") if reveal else Color("#817755"))
		draw_rect(Rect2(p + Vector2(-7, 8), Vector2(4, 3)), Color("#8f5c57") if reveal else Color("#716b55"))
	for i in 6:
		var x := 929 + i * 12
		draw_rect(Rect2(x, 218, 4, 37), Color("#6d6650"))
	draw_line(Vector2(929, 238), Vector2(998, 235), Color("#a49374"), 3)


func _cannery() -> void:
	draw_rect(Rect2(27, 369, 1209, 55), Color("#4c655f4f"))
	for i in 14:
		var start := Vector2(78 + i * 81, 371)
		draw_rect(Rect2(start, Vector2(47, 2)), Color("#8d886577"))
		draw_rect(Rect2(start + Vector2(12, 50), Vector2(32, 2)), Color("#574d3d92"))
	for rect in map.blocks:
		Coast.item(self, Coast.VAT, Rect2(rect.position-Vector2(0,rect.size.y*.55),rect.size*Vector2(1,1.6)))
	for x in [107, 552, 855, 1104]:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 8, 134), Vector2(x + 8, 134),
			Vector2(x + 68, 344), Vector2(x - 52, 344)]), Color("#a0b19110"))
		Coast.item(self,Coast.BULB,Rect2(x-14,77,28,60),Color(1.55,1.38,1.25),false)
	for i in 17:
		var p := Vector2(60 + (i * 117) % 1160, 587 + (i * 19) % 13)
		draw_rect(Rect2(p, Vector2(47, 9)), Color("#656759"))
		draw_rect(Rect2(p + Vector2(0, 6), Vector2(47, 3)), INK)
		draw_rect(Rect2(p + Vector2(4, 1), Vector2(5, 2)), RUST)
	_label(Vector2(310, 508), "03", PAPER.darkened(0.35))
	Coast.item(self,Coast.LEDGER,Rect2(501,143,94,69))
	_prop(Rect2(894, 183, 50, 22), RUST.darkened(0.32))
	if not local.has(&"cutters"):
		draw_line(Vector2(904, 191), Vector2(932, 201), Color("#ac9d81"), 3)
	_brickwork(Rect2(1084, 120, 91, 65), BRICK.darkened(0.25))
	if not flags.has(&"dana_freed"):
		_dana(Vector2(758, 437))
	if reveal:
		_sigil(Vector2(1129, 146), 1.45, RED.lightened(0.14))
		draw_rect(Rect2(1091, 129, 73, 50), RED.darkened(0.2), false, 2)


func _dry() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(347, 101), Vector2(438, 101),
		Vector2(534, 405), Vector2(237, 443)]), Color("#e2dbc222"))
	_prop(Rect2(213, 327, 313, 123), Color("#6d7065"))
	draw_rect(Rect2(218, 332, 303, 113), Color("#86877a"), false, 2)
	for i in 17:
		var px := 226 + i * 17
		draw_rect(Rect2(px, 338, 10, 2), Color("#a39c84"))
		draw_rect(Rect2(px, 436, 10, 2), Color("#a39c84"))
	Coast.item(self, Coast.BED, Rect2(160,125,112,83))
	for i in 2:
		Coast.item(self, Coast.STAND, Rect2(566 + 61*i,116,62,80))
	for i in 162:
		var x := 37 + (i * 79) % 690
		var y := 139 + (i * i * 17 + i * 71) % 364
		if (y > 172 and y < 258) or y > 465 or x < 125 or x > 679:
			draw_rect(Rect2(x, y, 3 + i % 5, 2), Color("#d9d2b8b0"))
	_dry_coat(Vector2(222, 173))
	for i in 4:
		var sketch := Vector2(365 + i * 17, 143 + (i % 2) * 11)
		draw_rect(Rect2(sketch - Vector2(4, 6), Vector2(16, 15)), Color("#bcb59d"))
		draw_polyline(PackedVector2Array([sketch, sketch + Vector2(3, -3), sketch + Vector2(7, 1),
			sketch + Vector2(7, 6), sketch + Vector2(0, 6), sketch]), Color("#775a4b"), 1)
	draw_arc(Vector2(352, 386), 29, 0.0, TAU, 28, Color("#ded7bc"), 2)
	_prop(Rect2(342, 373, 20, 17), Color("#99998a"))
	draw_rect(Rect2(361, 377, 5, 8), Color("#666a65"), false, 2)
	_prop(Rect2(685, 352, 58, 36), Color("#4a5c5b"))
	draw_line(Vector2(697, 360), Vector2(728, 360), Color("#7a8580"), 2)


func _dry_coat(at: Vector2) -> void:
	draw_set_transform(at)
	draw_colored_polygon(PackedVector2Array([Vector2(-11, 6), Vector2(-8, -3), Vector2(-3, -8),
		Vector2(7, -8), Vector2(13, -3), Vector2(15, 4), Vector2(24, 12), Vector2(22, 30),
		Vector2(16, 30), Vector2(17, 17), Vector2(16, 38), Vector2(-13, 38), Vector2(-11, 18),
		Vector2(-15, 30), Vector2(-21, 29), Vector2(-19, 12)]), Color("#746041"))
	draw_rect(Rect2(-10, 8, 23, 24), Color("#bb9756"))
	draw_rect(Rect2(-5, -5, 13, 12), Color("#ccb071"))
	draw_rect(Rect2(-3, -1, 12, 8), Color("#796143"))
	draw_rect(Rect2(-1, 9, 2, 25), Color("#957243"))
	for y in [12, 21, 31]:
		draw_rect(Rect2(1, y, 2, 2), Color("#e1c286"))
	draw_set_transform(Vector2.ZERO)


func _brine() -> void:
	_tank(Rect2(235, 172, 424, 192))
	_water(Rect2(245, 181, 405, 172), Color("#13272f"))
	Coast.item(self, Coast.VALVE, Rect2(729,72,72,91))
	_label(Vector2(742,184), "ШЛЮЗ", PAPER)
	draw_rect(Rect2(677, 361, 7, 5), Color("#88847c"), false, 1.0)


func _pier() -> void:
	for x in range(20, 1512, 78):
		draw_rect(Rect2(x + 3, 159, 14, 48), Color("#313739"))
		draw_rect(Rect2(x + 4, 434, 15, 13), Color("#23262a"))
		_prop(Rect2(x, 148, 14, 24), Color("#847265"))
		_prop(Rect2(x, 420, 14, 25), Color("#766357"))
	draw_line(Vector2(0, 157), Vector2(1512, 157), RUST.darkened(0.46), 3)
	draw_line(Vector2(0, 438), Vector2(1512, 438), RUST.darkened(0.46), 3)
	for rect in map.blocks.slice(2):
		Coast.item(self, Coast.CRATE, Rect2(rect.position-Vector2(0,8),rect.size+Vector2(0,9)))
	for x in [207, 494, 889, 1227]:
		Coast.item(self,Coast.NET,Rect2(x-23,143,49,34))
	_steps(Rect2(1420, 360, 45, 81))
	if (local.has(&"boat_dropped") or local.has(&"procession_done")) and not local.has(&"sailboat"):
		_boat(Vector2(1354, 290))


func _ebb() -> void:
	for index in map.blocks.size():
		_tide_pool(map.blocks[index], index)
	for i in 10:
		var p := Vector2(79 + (i * 281) % 994, 303 + (i * 51) % 90)
		draw_line(p, p + Vector2(26, 13), Color("#545248"), 4)
	_car(Rect2(361,365,128,58),false,-0.20)
	draw_set_transform(Vector2(425,394),-0.20)
	for i in 24:
		var pos := Vector2(posmod(i*43,107)-53, posmod(i*17,37)-13)
		draw_rect(Rect2(pos,Vector2(3+i%5,2+i%4)),Color("865638bb"))
	draw_set_transform(Vector2.ZERO)
	Coast.item(self,Coast.NET,Rect2(431,370,57,43),Color("b6b7b9"),false)
	Coast.item(self,Coast.ROCKS,Rect2(342,400,62,32))
	for i in 5:
		var bone := Vector2(862 + 19 * i, 233 + i % 3 * 4)
		draw_polyline(PackedVector2Array([bone + Vector2(1, 14), bone + Vector2(0, 3),
			bone + Vector2(11, -13), bone + Vector2(25, -18)]), Color("#9a9c86"), 3)
	_prop(Rect2(1079, 356, 57, 17), Color("#544c3f"))
	_sigil(Vector2(1107, 362), 0.46, Color("#82735d"))
	for i in 5:
		var wreck := Vector2(852 + 17 * i, 538 - 6 * i)
		draw_line(wreck, wreck + Vector2(44, -19), Color("#695850"), 7)
	# Overlapping ledges leave an arch of negative space around the cave entrance.
	for i in 10:
		var at := Vector2(1190+i%3*86,30+floorf(i/3.0)*53)
		Coast.item(self,Coast.ROCKS,Rect2(at,Vector2(166,110)),Color("abb5c5"))
	draw_colored_polygon(PackedVector2Array([Vector2(1305,315),Vector2(1318,231),Vector2(1345,192),
		Vector2(1404,216),Vector2(1440,308),Vector2(1423,329)]),Color("050814"))
	for i in 11:
		var lip := Vector2(1370,315) + Vector2(83,113)*Vector2.from_angle(PI+i*PI*.1)
		Coast.item(self,Coast.ROCKS,Rect2(lip-Vector2(51,44),Vector2(96,55)),Color("92a0b3"))
	draw_rect(Rect2(1394, 277, 5, 4), RED)


func _tide_pool(rect: Rect2, index: int) -> void:
	var a := rect.position
	var edge := PackedVector2Array()
	var center := rect.get_center()
	for i in 40:
		var direction := Vector2.from_angle(i * TAU / 40)
		var curve := direction.sign() * Vector2(pow(absf(direction.x), .60), pow(absf(direction.y), .60))
		var rim := curve * (rect.size * .5 + Vector2.ONE * sin(i*7.3+index) * 7)
		edge.append((center + rim).snapped(Vector2(3,3)))
	draw_colored_polygon(edge,Color("0e293ecc"))
	edge.append(edge[0])
	draw_polyline(edge,Color("49626a"),3)
	for i in 11:
		var pos := edge[(i*7 + index*2)%40]
		var span := 25 + posmod(17*i+index,48)
		Coast.item(self,Coast.ROCKS,Rect2(pos-Vector2(span*.5,span*.42),Vector2(span,span*.62)),Color("acb0bb"))
	for i in 33:
		var px := a.x + 29.0 + fposmod(i * 23.0 + index * 12.0, rect.size.x - 73.0)
		var py := a.y + 21.0 + fposmod(i * 37.0, rect.size.y - 42.0)
		_draw_shine(Vector2(px, py), 7.0 + i % 13, Color("47626a") if i%4 else Color("6c8c99"))


func _brickwork(rect: Rect2, tint: Color) -> void:
	_prop(rect, tint)
	for y in range(int(rect.position.y + 12), int(rect.end.y - 6), 12):
		draw_line(Vector2(rect.position.x + 4, y), Vector2(rect.end.x - 4, y), tint.darkened(0.22), 2)
		var row := int((y - rect.position.y) / 12.0)
		for x in range(int(rect.position.x + 13 + 16 * (row % 2)), int(rect.end.x - 8), 33):
			draw_rect(Rect2(x, y, 2, 10), tint.darkened(0.18))


func _prop(rect: Rect2, tint: Color) -> void:
	draw_rect(Rect2(rect.position + Vector2(3, 4), rect.size), INK)
	draw_rect(rect, INK)
	draw_rect(rect.grow(-3), tint)
	draw_rect(Rect2(rect.position + Vector2(4, 3), Vector2(rect.size.x - 8, 3)), tint.lightened(0.17))


func _paper(position_at: Vector2, measure: Vector2) -> void:
	_prop(Rect2(position_at, measure), PAPER.darkened(0.14))
	for y in range(6, int(measure.y - 2), 4):
		draw_rect(Rect2(position_at + Vector2(5, y), Vector2(measure.x - 10, 1)), Color("#81775f"))


func _water(rect: Rect2, tint: Color) -> void:
	draw_rect(rect, tint.darkened(0.28))
	draw_rect(rect.grow(-5), tint)
	if rect.size.x>135 and rect.size.y>60:
		Detail.scatter(self,rect.grow(-28),"water",mini(78,int(rect.get_area()/3500)))
	var field := maxi(8, mini(160, int(rect.get_area() / 680.0)))
	for i in field:
		var at := rect.position + Vector2(7 + fposmod(i * 149, rect.size.x - 14), 4 + fposmod(i * 67, rect.size.y - 8))
		var width := minf(7.0 + (i * 11) % 32, rect.end.x - at.x - 1)
		_draw_shine(at, width, tint.lightened(0.04 + (i % 9) * 0.012))


func _draw_shine(at: Vector2, width: float, tint: Color) -> void:
	draw_rect(Rect2(at, Vector2(width, 1.5)), tint)
	if width > 15.0:
		draw_rect(Rect2(at + Vector2(4, 2), Vector2(width - 10, 1)), tint.darkened(0.15))


func _steps(rect: Rect2) -> void:
	_prop(rect, Color("#374249"))
	for y in range(int(rect.position.y + 8), int(rect.end.y - 4), 9):
		draw_rect(Rect2(rect.position.x + 7, y, rect.size.x - 14, 2), Color("#667477"))


func _dana(p: Vector2) -> void:
	Coast.dana(self, p, 0)
	draw_polyline(PackedVector2Array([p + Vector2(6, -10), p + Vector2(20, 7),
		p + Vector2(37, 18), p + Vector2(35, 33)]), Color("#797e7b"), 2)


func _tank(rect: Rect2) -> void:
	_prop(rect, RUST.darkened(0.16))
	_water(rect.grow(-8), Color("#1f2c30"))


func _car(rect: Rect2, cruiser: bool, angle := 0.0) -> void:
	draw_set_transform(rect.get_center(),angle,rect.size / Vector2(134,50))
	draw_rect(Rect2(-65, -28, 136, 61), Color("#141824"))
	for x in [-43, 33]:
		draw_rect(Rect2(x, -31, 14, 62), Color("#11121a"))
	var base := Color("#92919b") if cruiser else Color("#566477")
	draw_rect(Rect2(-67, -19, 134, 38), INK)
	draw_rect(Rect2(-59, -25, 117, 50), INK)
	draw_rect(Rect2(-61, -20, 122, 40), base)
	draw_rect(Rect2(-54, -23, 106, 46), base)
	draw_rect(Rect2(-56, -21, 110, 4), base.lightened(0.18))
	draw_rect(Rect2(-57, 16, 109, 6), base.darkened(0.26))
	draw_rect(Rect2(-32, -17, 61, 34), Color("#272d3b"))
	draw_rect(Rect2(-26, -17, 44, 34), base.darkened(0.12))
	draw_rect(Rect2(-19, -14, 31, 4), base.lightened(0.25))
	draw_rect(Rect2(-32, -13, 7, 26), Color("#3d5060"))
	draw_rect(Rect2(18, -13, 10, 26), Color("#465762"))
	draw_rect(Rect2(-62, -14, 4, 7), Color("#c1b285"))
	draw_rect(Rect2(-62, 8, 4, 7), Color("#c1b285"))
	draw_rect(Rect2(57, -15, 5, 7), Color("#703b46"))
	draw_rect(Rect2(57, 8, 5, 7), Color("#703b46"))
	if cruiser:
		draw_rect(Rect2(-57, 15, 108, 7), Color("#354b70"))
		draw_rect(Rect2(-7, -18, 12, 36), Color("#292c40"))
		draw_rect(Rect2(-4, -15, 6, 12), Color("#6578a7"))
		draw_rect(Rect2(-4, 4, 6, 11), Color("#a25662"))
		draw_string(FONT, Vector2(26, 6), "07", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#3b4356"))
	draw_set_transform(Vector2.ZERO)


func _chalk(p: Vector2, index: int) -> void:
	var shapes := [
		PackedVector2Array([p + Vector2(-20, -3), p + Vector2(23, 6), p + Vector2(14, -2), p + Vector2(4, -15), p]),
		PackedVector2Array([p + Vector2(-18, 11), p + Vector2(6, 7), p + Vector2(10, -13), p + Vector2(16, 4), p + Vector2(22, 8)]),
		PackedVector2Array([p + Vector2(-14, 10), p + Vector2(16, 10), p + Vector2(4, -6), p + Vector2(3, -13), p + Vector2(-2, -8)]),
	]
	draw_polyline(shapes[index], PAPER.darkened(0.35), 2.0)


func _sigil(p: Vector2, scale_factor: float, tint: Color) -> void:
	var s := PackedVector2Array([p, p + Vector2(5, 0) * scale_factor, p + Vector2(5, 6) * scale_factor,
		p + Vector2(-7, 6) * scale_factor, p + Vector2(-7, -7) * scale_factor,
		p + Vector2(12, -7) * scale_factor, p + Vector2(12, 12) * scale_factor])
	draw_polyline(s, tint, 2.0)


func _label(p: Vector2, title: String, color: Color) -> void:
	draw_string(FONT, p+Vector2(1,2), title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 17, INK)
	draw_string(FONT, p, title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 17, color)


func _whale(p: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 3), p + Vector2(-1, -5), p + Vector2(12, -3),
		p + Vector2(15, 4), p + Vector2(5, 7), p + Vector2(-9, 7)]), Color("#b18a63"))
	draw_rect(Rect2(p + Vector2(7, 1), Vector2(2, 2)), INK)


func _boat(p: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(-14, 3), p + Vector2(15, 3),
		p + Vector2(8, 11), p + Vector2(-8, 11)]), Color("#9a6c54"))
	draw_line(p + Vector2(0, 3), p + Vector2(0, -14), PAPER, 2)
	draw_line(p + Vector2(-12, 5), p + Vector2(12, 5), RED, 2)
