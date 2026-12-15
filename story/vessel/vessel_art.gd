extends Node2D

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


func _draw() -> void:
	var size: Vector2 = map.size
	if stage != SAVE.VESSEL_APARTMENT:
		draw_rect(Rect2(-800, -800, size.x + 1600, size.y + 1600), Color("#101921"))
		_floor(size)
		if stage in [SAVE.VESSEL_PARK,SAVE.VESSEL_STREET,SAVE.VESSEL_EBB]:
			Detail.scatter(self,Rect2(Vector2(60,146),size-Vector2(120,202)),"wet",28)
			Detail.scatter(self,Rect2(Vector2(60,146),size-Vector2(120,202)),"forest",16)
		elif stage != SAVE.VESSEL_PIER:
			Detail.scatter(self,Rect2(Vector2(30,50),size-Vector2(60,84)),"room",610)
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


func _floor(size: Vector2) -> void:
	var tile := Color("#273937")
	if stage == SAVE.VESSEL_PIER:
		_deck()
		return
	if stage in [SAVE.VESSEL_PARK, SAVE.VESSEL_STREET, SAVE.VESSEL_EBB]:
		_ground(size)
		return
	if stage in [SAVE.VESSEL_ASYLUM, SAVE.VESSEL_HELEN]:
		tile = Color("#414c53")
	elif stage in [SAVE.VESSEL_HYDRO, SAVE.VESSEL_BRINE]:
		tile = Color("#223d43")
	elif stage == SAVE.VESSEL_DRY:
		tile = Color("#92998f")
	# Surface wear is added below the props after drawing tiles.
	var tile_size := Vector2(36, 36)
	draw_rect(Rect2(Vector2.ZERO, size), tile.darkened(0.28))
	for y in range(15, int(size.y) - 25, int(tile_size.y)):
		for x in range(14, int(size.x) - 25, int(tile_size.x)):
			var stamp := posmod(x * 813 ^ y * 173, 227)
			var grain := tile.lightened(float(stamp % 11) * 0.008).darkened(float(stamp % 4) * 0.024)
			draw_rect(Rect2(Vector2(x, y), tile_size - Vector2(2, 2)), grain)
			draw_rect(Rect2(x + 2 + stamp % 17, y + 5 + stamp % 11, 3 + stamp % 17, 2), grain.lightened(0.08))
			if stamp % 7 == 0:
				draw_rect(Rect2(x + 5, y + 12, 7, 2), grain.darkened(0.15))


func _ground(size: Vector2) -> void:
	var shore := stage == SAVE.VESSEL_EBB
	var ground := Color("#3d4a43") if shore else Color("#344149")
	draw_rect(Rect2(Vector2.ZERO, size), ground.darkened(0.28))
	for i in 470:
		var key := posmod(i * 313 ^ i * 837, 92821)
		var x := 19 + key % (int(size.x) - 39)
		var y := 19 + (i * 149 + key / 5) % (int(size.y) - 39)
		var width := 4 + key % (37 if shore else 15)
		var tint := ground.lightened((key % 5) * 0.022) if i % 4 != 0 else ground.darkened(0.31)
		draw_rect(Rect2(x, y, width, 2 + (i % 3)), tint)
		if shore and i % 17 == 0:
			draw_polyline(PackedVector2Array([Vector2(x, y), Vector2(x + 7, y + 6),
				Vector2(x + 4, y + 9), Vector2(x + 15, y + 12)]), Color("#576052"), 2)


func _deck() -> void:
	draw_rect(Rect2(0, 150, 1512, 297), Color("#252a2d"))
	for y in range(154, 442, 14):
		for x in range(-90 - 48 * (y % 3), 1512, 140):
			var stamp := posmod(y * 1147 ^ x * 373, 209)
			var board := Color("#515451").darkened(0.012 * (stamp % 17))
			draw_rect(Rect2(x, y, 138, 12), board)
			draw_rect(Rect2(x + 6, y + 2, 123, 1), board.lightened(0.12))
			draw_rect(Rect2(x + 28 + stamp % 37, y + 7, 33, 2), board.darkened(0.23))
			draw_rect(Rect2(x + 3, y + 5, 2, 2), Color("#72736a"))
			draw_rect(Rect2(x + 132, y + 8, 2, 2), Color("#272629"))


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
	_brickwork(Rect2(229, 26, 1156, 154), BRICK)
	_brickwork(Rect2(232, 181, 26, 396), BRICK)
	_brickwork(Rect2(527, 26, 25, 250), BRICK)
	_brickwork(Rect2(527, 378, 25, 178), BRICK)
	_brickwork(Rect2(1044, 36, 28, 241), BRICK)
	_brickwork(Rect2(1044, 380, 28, 175), BRICK)
	if not local.has(&"wing"):
		_prop(Rect2(527, 279, 26, 98), Color("#3a4c53"))
	if not local.has(&"ward"):
		_prop(Rect2(1044, 278, 28, 101), Color("#465351"))
	for i in 13:
		var x := 277 + i * 83
		_window(Rect2(x, 70, 46, 53), false)
	for i in 6:
		var x := 572 + i * 74
		_prop(Rect2(x, 175, 42, 52), Color("#273640"))
		draw_rect(Rect2(x + 11, 185, 18, 12), Color("#576063"))
	_prop(Rect2(286, 198, 140, 42), Color("#53626a"))
	_paper(Vector2(288, 218), Vector2(22, 14))
	_prop(Rect2(431, 143, 35, 39), Color("#746650"))
	draw_colored_polygon(PackedVector2Array([Vector2(437, 176), Vector2(446, 159),
		Vector2(452, 159), Vector2(461, 176)]), Color("#384044"))
	draw_rect(Rect2(450, 149, 8, 10), Color("#a08f75"))
	_label(Vector2(290, 187), "РЕГИСТРАТУРА", PAPER)
	_label(Vector2(929, 161), "ПАЛАТА 07", PAPER)
	_label(Vector2(896, 472), "ГИДРОТЕРАПИЯ", PAPER.darkened(0.20))
	_prop(Rect2(1220, 166, 112, 76), Color("#666f72"))
	_prop(LAYOUT.HELEN_TRACING_BOARD, Color("#5a6e69"))
	_sigil(LAYOUT.HELEN_TRACING_BOARD.position + Vector2(11, 7), 0.7, PAPER.darkened(0.14))
	_sigil(Vector2(605, 211), 1.0, PAPER)
	for i in 3:
		var p: Vector2 = [Vector2(704, 436), Vector2(805, 211), Vector2(900, 429)][i]
		_chalk(p, i)


func _hydro() -> void:
	_water(Rect2(24, 104, 1060, 444), Color("#253d42"))
	_brickwork(Rect2(24, 21, 1070, 90), Color("#3d5158"))
	_pipes(199, 910, 86)
	for x in [66, 101, 136]:
		_window(Rect2(x, 37, 23, 38), false)
	_steps(Rect2(66, 235, 103, 68))
	for i in 26:
		var x := 238 + (i * 389) % 814
		var y := 198 + (i * 113) % 327
		_draw_shine(Vector2(x, y), 14 + i % 31, Color("#50657270"))
	for index in map.blocks.size():
		var rect: Rect2 = map.blocks[index]
		_tub(rect)
		for ring in 3:
			var close := rect.position + Vector2(16 + ring * 9, 7 + ring % 2 * 3)
			draw_rect(Rect2(close, Vector2(5, 3)), Color("#87877b"))
		var tap := rect.end - Vector2(24, 41)
		draw_rect(Rect2(tap, Vector2(16, 12)), Color("#969897"))
		draw_rect(Rect2(tap + Vector2(5, 3), Vector2(11, 6)), Color("#434f55"))
		draw_rect(Rect2(rect.position - Vector2(8, 11), Vector2(6, 24)), Color("#57443f"))
		_label(rect.position + Vector2(4, 60), "%02d" % (index + 1), PAPER.darkened(0.32))
	_label(Vector2(79, 264), "ЛЕСТНИЦА", PAPER)
	_prop(Rect2(823, 145, 37, 24), Color("#5e6151"))
	draw_rect(Rect2(835, 149, 10, 12), Color("#d6aa67") if local.has(&"lamp") else RED)
	_prop(Rect2(509, 243, 46, 40), Color("#4c5756"))
	for x in range(517, 552, 6):
		draw_rect(Rect2(x, 248, 2, 30), INK)
	if local.has(&"amulet"):
		_sigil(Vector2(531, 262), 0.58, PAPER)
	draw_colored_polygon(PackedVector2Array([Vector2(1092, 112), Vector2(1005, 267),
		Vector2(1024, 292), Vector2(990, 476), Vector2(1118, 491)]), INK)


func _helen() -> void:
	_brickwork(Rect2(25, 20, 719, 134), BRICK)
	_window(Rect2(364, 46, 176, 89), false)
	draw_rect(Rect2(482, 79, 5, 4), RED)
	_prop(Rect2(150, 140, 103, 83), Color("#687778"))
	_prop(Rect2(263, 181, 50, 41), Color("#5e6661"))
	_prop(Rect2(275, 191, 17, 15), Color("#aaa891"))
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
	_brickwork(Rect2(12, 10, 871, 130), BRICK.darkened(0.14))
	for x in range(65, 830, 91):
		_window(Rect2(x, 48, 46, 62), false)
	for i in 7:
		draw_rect(Rect2(49 + i * 115, 439, 3, 71), Color("#65614e"))
	_car(Rect2(252, 171, 183, 52), true)
	_car(Rect2(691, 434, 160, 48), false)
	if local.has(&"envelope"):
		for id: StringName in [&"photo", &"transcript", &"report"]:
			if not local.has(id):
				var bounds: Rect2 = map.cue_bounds[id]
				_paper(bounds.position, bounds.size)


func _street() -> void:
	draw_rect(Rect2(0, 278, 1424, 204), Color("#222d3652"))
	for x in range(67, 1390, 87):
		draw_rect(Rect2(x, 320 + x % 5, 43, 2), Color("#77746b"))
		draw_rect(Rect2(x + 5, 481, 68, 5), Color("#626364"))
	for i in 8:
		var x := 28 + i * 168
		var roof_y := 34 + (i * 11) % 38
		var paint := BRICK.darkened(float(i % 3) * 0.12)
		_brickwork(Rect2(x, roof_y + 39, 151, 137), paint)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 6, roof_y + 45), Vector2(x + 27, roof_y),
			Vector2(x + 116, roof_y - 7), Vector2(x + 159, roof_y + 45)]), Color("#24313b"))
		_window(Rect2(x + 23, roof_y + 74, 28, 28), i % 3 == 2)
		_window(Rect2(x + 103, roof_y + 73, 27, 28), false)
	for rect in [Rect2(748, 306, 95, 45), Rect2(1040, 446, 98, 53), Rect2(306, 384, 67, 23)]:
		_water(rect, Color("#263c45"))
	_prop(Rect2(509, 243, 102, 45), Color("#64594c"))
	_label(Vector2(518, 237), "РЫБНЫЙ РЫНОК", PAPER)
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
	_brickwork(Rect2(24, 20, 1252, 146), BRICK.darkened(0.23))
	_pipes(36, 1060, 125)
	draw_rect(Rect2(27, 369, 1209, 55), Color("#4c655f4f"))
	for i in 14:
		var start := Vector2(78 + i * 81, 371)
		draw_rect(Rect2(start, Vector2(47, 2)), Color("#8d886577"))
		draw_rect(Rect2(start + Vector2(12, 50), Vector2(32, 2)), Color("#574d3d92"))
	for rect in map.blocks:
		_tank(rect)
	for x in [107, 552, 855, 1104]:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 8, 134), Vector2(x + 8, 134),
			Vector2(x + 68, 344), Vector2(x - 52, 344)]), Color("#a0b19110"))
		_prop(Rect2(x - 16, 122, 32, 14), Color("#666b59"))
	for i in 17:
		var p := Vector2(60 + (i * 117) % 1160, 587 + (i * 19) % 13)
		draw_rect(Rect2(p, Vector2(47, 9)), Color("#656759"))
		draw_rect(Rect2(p + Vector2(0, 6), Vector2(47, 3)), INK)
		draw_rect(Rect2(p + Vector2(4, 1), Vector2(5, 2)), RUST)
	_label(Vector2(310, 508), "03", PAPER.darkened(0.35))
	_prop(Rect2(505, 175, 86, 27), Color("#534a3f"))
	_paper(Vector2(525, 177), Vector2(32, 21))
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
	_brickwork(Rect2(22, 22, 720, 109), Color("#a1a999"))
	draw_rect(Rect2(23, 124, 719, 13), Color("#696f66"))
	draw_rect(Rect2(23, 134, 719, 4), Color("#b7baab"))
	_window(Rect2(325, 34, 129, 70), true)
	for i in 6:
		var x := 330 + i * 22
		draw_rect(Rect2(x, 43, 2, 50), Color("#3c4643"))
	draw_colored_polygon(PackedVector2Array([Vector2(347, 101), Vector2(438, 101),
		Vector2(534, 405), Vector2(237, 443)]), Color("#e2dbc222"))
	_prop(Rect2(213, 327, 313, 123), Color("#6d7065"))
	draw_rect(Rect2(218, 332, 303, 113), Color("#86877a"), false, 2)
	for i in 17:
		var px := 226 + i * 17
		draw_rect(Rect2(px, 338, 10, 2), Color("#a39c84"))
		draw_rect(Rect2(px, 436, 10, 2), Color("#a39c84"))
	var cot := Rect2(165, 141, 103, 62)
	_prop(cot, Color("#b0b2a4"))
	draw_rect(Rect2(174, 152, 45, 37), Color("#c8c7b7"))
	draw_rect(Rect2(191, 150, 29, 43), Color("#727d7b"))
	draw_rect(Rect2(197, 152, 3, 39), Color("#9da59c"))
	draw_rect(Rect2(170, 146, 9, 53), Color("#595651"))
	draw_rect(Rect2(255, 145, 9, 55), Color("#595651"))
	_prop(Rect2(567, 127, 120, 64), Color("#827c68"))
	draw_rect(Rect2(573, 161, 108, 5), Color("#a0977c"))
	for i in 3:
		var jar := Rect2(581 + i * 22, 140 + i % 2 * 4, 12, 19 - i % 2 * 4)
		_prop(jar, Color("#a38e6c"))
		draw_rect(Rect2(jar.position - Vector2(1, 2), Vector2(14, 4)), Color("#c1b89c"))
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
	_prop(Rect2(727, 104, 110, 65), BRICK.darkened(0.28))
	_label(Vector2(744, 136), "ШЛЮЗ", PAPER)
	draw_line(Vector2(745, 169), Vector2(777, 148), RUST, 5)
	draw_rect(Rect2(677, 361, 7, 5), Color("#88847c"), false, 1.0)


func _pier() -> void:
	_water(Rect2(0, 0, 1512, 154), Color("#182f3c"))
	_water(Rect2(0, 439, 1512, 101), Color("#182f3c"))
	for x in range(20, 1512, 78):
		draw_rect(Rect2(x + 3, 159, 14, 48), Color("#313739"))
		draw_rect(Rect2(x + 4, 434, 15, 13), Color("#23262a"))
		_prop(Rect2(x, 148, 14, 24), Color("#847265"))
		_prop(Rect2(x, 420, 14, 25), Color("#766357"))
	draw_line(Vector2(0, 157), Vector2(1512, 157), RUST.darkened(0.46), 3)
	draw_line(Vector2(0, 438), Vector2(1512, 438), RUST.darkened(0.46), 3)
	for rect in map.blocks.slice(2):
		_crate(rect)
	for x in [207, 494, 889, 1227]:
		draw_arc(Vector2(x, 172), 13.0, 0, TAU, 12, Color("#6a6459"), 2.0)
		draw_arc(Vector2(x + 1, 171), 9.0, 0, TAU, 12, Color("#93836c"), 1.5)
	_steps(Rect2(1420, 360, 45, 81))
	if (local.has(&"boat_dropped") or local.has(&"procession_done")) and not local.has(&"sailboat"):
		_boat(Vector2(1354, 290))


func _ebb() -> void:
	for index in map.blocks.size():
		_tide_pool(map.blocks[index], index)
	for i in 10:
		var p := Vector2(79 + (i * 281) % 994, 303 + (i * 51) % 90)
		draw_line(p, p + Vector2(26, 13), Color("#545248"), 4)
	draw_set_transform(Vector2(425, 394), -0.20)
	_car(Rect2(-48, -22, 96, 44), false)
	draw_rect(Rect2(-39, -11, 78, 25), Color("#333e3d"))
	draw_rect(Rect2(-35, -7, 70, 11), Color("#777668"))
	draw_set_transform(Vector2.ZERO)
	for i in 5:
		var bone := Vector2(862 + 19 * i, 233 + i % 3 * 4)
		draw_polyline(PackedVector2Array([bone + Vector2(1, 14), bone + Vector2(0, 3),
			bone + Vector2(11, -13), bone + Vector2(25, -18)]), Color("#9a9c86"), 3)
	_prop(Rect2(1079, 356, 57, 17), Color("#544c3f"))
	_sigil(Vector2(1107, 362), 0.46, Color("#82735d"))
	for i in 5:
		var wreck := Vector2(852 + 17 * i, 538 - 6 * i)
		draw_line(wreck, wreck + Vector2(44, -19), Color("#695850"), 7)
	draw_colored_polygon(PackedVector2Array([Vector2(1194, 38), Vector2(1461, 31), Vector2(1454, 337),
		Vector2(1334, 293), Vector2(1295, 243)]), BRICK)
	for i in range(11):
		var x := 1235 + i * 17
		var height := 64 + posmod(i * 47, 151)
		draw_line(Vector2(x - 26, 53), Vector2(x + 27, 53 + height), Color("#29393f"), 4)
	draw_colored_polygon(PackedVector2Array([Vector2(1305, 315), Vector2(1318, 231), Vector2(1345, 192),
		Vector2(1404, 216), Vector2(1440, 308), Vector2(1423, 329)]), INK)
	draw_polyline(PackedVector2Array([Vector2(1305, 315), Vector2(1318, 231), Vector2(1345, 192),
		Vector2(1404, 216), Vector2(1440, 308)]), Color("#8d7e70"), 3)
	draw_rect(Rect2(1394, 277, 5, 4), RED)


func _tide_pool(rect: Rect2, index: int) -> void:
	var a := rect.position
	var b := rect.end
	var edge := PackedVector2Array([Vector2(a.x, a.y + 17), Vector2(a.x + 18, a.y + 4),
		Vector2(b.x - 12, a.y), Vector2(b.x, a.y + 18), Vector2(b.x - 4, b.y - 19),
		Vector2(b.x - 21, b.y), Vector2(a.x + 13, b.y - 4), Vector2(a.x, b.y - 17)])
	draw_colored_polygon(edge, Color("#243741"))
	edge.append(edge[0])
	draw_polyline(edge, Color("#58695f"), 3)
	for i in 23:
		var px := a.x + 20.0 + fposmod(i * 19.0 + index * 12.0, rect.size.x - 44.0)
		var py := a.y + 15.0 + fposmod(i * 34.0, rect.size.y - 30.0)
		_draw_shine(Vector2(px, py), 9.0 + i % 13, Color("#47626a"))
	for i in 8:
		var pebble := Vector2(a.x + 7.0 + i * (rect.size.x - 14.0) / 7.0, b.y + 3.0 + (i % 3) * 4.0)
		draw_rect(Rect2(pebble, Vector2(5, 3)), Color("#58594a"))


func _brickwork(rect: Rect2, tint: Color) -> void:
	_prop(rect, tint)
	for y in range(int(rect.position.y + 12), int(rect.end.y - 6), 12):
		draw_line(Vector2(rect.position.x + 4, y), Vector2(rect.end.x - 4, y), tint.darkened(0.22), 2)
		var row := int((y - rect.position.y) / 12.0)
		for x in range(int(rect.position.x + 13 + 16 * (row % 2)), int(rect.end.x - 8), 33):
			draw_rect(Rect2(x, y, 2, 10), tint.darkened(0.18))


func _window(rect: Rect2, lit: bool) -> void:
	_prop(rect, Color("#776751") if lit else Color("#26343e"))
	draw_rect(Rect2(rect.get_center().x, rect.position.y, 3, rect.size.y), INK)
	draw_rect(Rect2(rect.position.x, rect.get_center().y, rect.size.x, 3), INK)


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


func _pipes(left: float, right: float, y: float) -> void:
	draw_rect(Rect2(left - 2, y - 7, right - left + 5, 19), INK)
	draw_rect(Rect2(left, y - 4, right - left, 11), RUST.darkened(0.12))
	draw_line(Vector2(left, y - 1), Vector2(right, y - 1), Color("#a47d66"), 2)
	for x in range(int(left + 14), int(right), 153):
		draw_rect(Rect2(x, y - 9, 9, 19), Color("#777369"))
		draw_rect(Rect2(x + 6, y - 7, 4, 16), Color("#535951"))


func _steps(rect: Rect2) -> void:
	_prop(rect, Color("#374249"))
	for y in range(int(rect.position.y + 8), int(rect.end.y - 4), 9):
		draw_rect(Rect2(rect.position.x + 7, y, rect.size.x - 14, 2), Color("#667477"))


func _crate(rect: Rect2) -> void:
	_prop(rect, Color("#69604e"))
	draw_line(rect.position + Vector2(6, 8), rect.end - Vector2(6, 7), Color("#473f37"), 4)
	draw_line(Vector2(rect.end.x - 6, rect.position.y + 8),
		Vector2(rect.position.x + 6, rect.end.y - 7), Color("#51473c"), 4)


func _dana(p: Vector2) -> void:
	draw_rect(Rect2(p + Vector2(-16, -11), Vector2(30, 13)), Color("#1b252a"))
	draw_rect(Rect2(p + Vector2(-8, -24), Vector2(18, 16)), Color("#756e62"))
	draw_rect(Rect2(p + Vector2(-7, -36), Vector2(14, 17)), Color("#474042"))
	draw_rect(Rect2(p + Vector2(-3, -31), Vector2(10, 9)), Color("#967b73"))
	draw_rect(Rect2(p + Vector2(0, -28), Vector2(3, 2)), INK)
	draw_polyline(PackedVector2Array([p + Vector2(6, -10), p + Vector2(20, 7),
		p + Vector2(37, 18), p + Vector2(35, 33)]), Color("#797e7b"), 2)


func _tub(rect: Rect2) -> void:
	_prop(rect, Color("#73818a"))
	_water(rect.grow(-7), Color("#324751"))
	draw_rect(Rect2(rect.get_center().x - 10, rect.position.y + 3, 16, 4), PAPER.darkened(0.3))


func _tank(rect: Rect2) -> void:
	_prop(rect, RUST.darkened(0.16))
	_water(rect.grow(-8), Color("#1f2c30"))


func _car(rect: Rect2, cruiser: bool) -> void:
	_prop(rect, Color("#687275") if cruiser else Color("#414f53"))
	draw_rect(Rect2(rect.get_center() - Vector2(34, 17), Vector2(68, 33)), Color("#283740"))
	if cruiser:
		draw_rect(Rect2(rect.get_center() - Vector2(8, 11), Vector2(5, 22)), Color("#81515f"))
		draw_rect(Rect2(rect.get_center() + Vector2(4, -11), Vector2(5, 22)), Color("#526f90"))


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
