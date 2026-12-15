extends RefCounted

const Save = preload("res://story/checkpoint_store.gd")
const COAT_PEG := Vector2(576, 514)
const COAT_STAND_FOOT := Rect2(558, 574, 36, 9)
const HELEN_TRACING_BOARD := Rect2(1196, 214, 31, 24)

const MAPS := {
	Save.VESSEL_APARTMENT: {
		"title": "30 октября · 16:10", "size": Vector2i(960, 640), "spawn": Vector2(480, 400),
		"blocks": [COAT_STAND_FOOT, Rect2(785, 46, 56, 40)],
		"spots": {&"phone": Vector2(315, 165), &"whale": Vector2(268, 164), &"coat": Vector2(576, 554),
			&"exit": Vector2(483, 596), &"letters": Vector2(164, 177), &"bottle": Vector2(226, 164),
			&"family_photo": Vector2(391, 143), &"lily_door": Vector2(813, 95)},
		"cue_bounds": {&"phone": Rect2(287, 118, 56, 38), &"whale": Rect2(250, 139, 36, 19),
			&"bottle": Rect2(203, 115, 53, 33), &"letters": Rect2(147, 148, 40, 30),
			&"family_photo": Rect2(379, 118, 26, 21), &"lily_door": Rect2(785, 43, 56, 43),
			&"coat": Rect2(550, 512, 54, 68), &"exit": Rect2(442, 592, 84, 38)},
	},
	Save.VESSEL_ASYLUM: {
		"title": "Психиатрическая больница Амброуза · 19:30", "size": Vector2i(1392, 576), "spawn": Vector2(115, 382),
		"spots": {&"nurse": Vector2(379, 264), &"wing": Vector2(499, 333), &"chalk_1": Vector2(604, 233),
			&"chalk_2": Vector2(704, 410), &"chalk_3": Vector2(805, 232), &"chalk_4": Vector2(900, 400),
			&"key": Vector2(875, 233), &"ward": Vector2(1018, 329), &"helen": Vector2(1170, 272),
			&"basement": Vector2(975, 420), &"visitor_log": Vector2(300, 245), &"founder": Vector2(448, 187)},
		"cue_bounds": {&"visitor_log": Rect2(288, 218, 22, 14), &"founder": Rect2(431, 143, 35, 39)},
		"blocks": [Rect2(286, 198, 140, 42), Rect2(527, 0, 25, 277), Rect2(527, 377, 25, 199),
			Rect2(1044, 0, 28, 277), Rect2(1044, 381, 28, 195), Rect2(1220, 166, 112, 76)],
		"pools": [Vector3(420, 340, 160), Vector3(651, 330, 58), Vector3(966, 341, 55), Vector3(1170, 252, 82)],
	},
	Save.VESSEL_HYDRO: {
		"title": "Гидротерапия", "size": Vector2i(1120, 568), "spawn": Vector2(124, 308), "speed": 0.70, "dark": true,
		"spots": {&"tub": Vector2(669, 371), &"breaker": Vector2(841, 180), &"drain": Vector2(532, 263),
			&"upstairs": Vector2(104, 308), &"sea_crack": Vector2(1021, 216)},
		"blocks": [Rect2(279, 145, 96, 48), Rect2(476, 143, 96, 48), Rect2(661, 141, 96, 48),
			Rect2(277, 409, 96, 48), Rect2(472, 410, 96, 48), Rect2(666, 408, 96, 48)],
		"pools": [Vector3(124, 307, 77)], "tainted": [Vector2(391, 272)],
	},
	Save.VESSEL_HELEN: {
		"title": "Палата 7", "size": Vector2i(768, 532), "spawn": Vector2(174, 357),
		"spots": {&"helen_bone": Vector2(446, 201), &"map": Vector2(560, 203), &"leave": Vector2(109, 361)},
		"pools": [Vector3(446, 201, 116.0)],
		"blocks": [Rect2(150, 140, 103, 83), Rect2(263, 181, 50, 41), Rect2(310, 132, 292, 20)],
	},
	Save.VESSEL_PARK: {
		"title": "Кейп-Холлоу · 22:50", "size": Vector2i(896, 544), "spawn": Vector2(111, 348),
		"spots": {&"ernie": Vector2(364, 258), &"photo": Vector2(276, 238), &"transcript": Vector2(326, 238),
			&"report": Vector2(390, 238), &"sedan": Vector2(777, 404)},
		"cue_bounds": {&"photo": Rect2(262, 197, 28, 18), &"transcript": Rect2(312, 197, 28, 18),
			&"report": Rect2(376, 197, 28, 18), &"sedan": Rect2(691, 434, 160, 48)},
		"blocks": [Rect2(252, 171, 183, 52), Rect2(691, 434, 160, 48)],
	},
	Save.VESSEL_STREET: {
		"title": "Иннсмут · Уотер-стрит · 23:40", "size": Vector2i(1424, 600), "spawn": Vector2(125, 347),
		"spots": {&"notice": Vector2(309, 239), &"market": Vector2(564, 357), &"prints": Vector2(667, 390),
			&"fence": Vector2(970, 254), &"cannery": Vector2(1314, 349),
			&"church_bell": Vector2(1120, 198), &"gilman": Vector2(410, 200)},
		"blocks": [Rect2(0, 0, 1400, 160), Rect2(0, 492, 1400, 100), Rect2(509, 243, 102, 45),
			Rect2(746, 301, 103, 53), Rect2(1013, 436, 112, 69)],
		"patrol": [Vector2(730, 230), Vector2(1053, 218), Vector2(1175, 400), Vector2(814, 422),
			Vector2(692, 379), Vector2(697, 290)],
	},
	Save.VESSEL_CANNERY: {
		"title": "Консервный завод «Халлоран и сыновья»", "size": Vector2i(1300, 608), "spawn": Vector2(123, 348), "dark": true,
		"spots": {&"vat": Vector2(350, 470), &"ledger": Vector2(542, 218), &"dana": Vector2(758, 437),
			&"cutters": Vector2(923, 222), &"seal": Vector2(1132, 179)},
		"cue_bounds": {&"seal": Rect2(1090, 127, 75, 54)},
		"blocks": [Rect2(280, 502, 136, 72), Rect2(530, 449, 121, 80), Rect2(713, 478, 122, 84),
			Rect2(404, 123, 111, 57), Rect2(735, 134, 112, 57), Rect2(996, 317, 136, 76)],
		"pools": [Vector3(130, 325, 96), Vector3(562, 323, 97), Vector3(853, 404, 93), Vector3(1104, 230, 72)],
		"tainted": [Vector2(641, 305), Vector2(972, 443)],
	},
	Save.VESSEL_DRY: {
		"title": "Сухая комната", "size": Vector2i(768, 532), "spawn": Vector2(139, 330),
		"spots": {&"coat_clue": Vector2(211, 241), &"chalk": Vector2(396, 156),
			&"shelf": Vector2(620, 229), &"cup": Vector2(351, 357), &"brine": Vector2(702, 376)},
		"blocks": [Rect2(165, 141, 103, 62), Rect2(567, 127, 120, 64), Rect2(335, 370, 34, 29)],
	},
	Save.VESSEL_BRINE: {
		"title": "31 октября · 00:01", "size": Vector2i(896, 568), "spawn": Vector2(131, 426),
		"spots": {&"sluice": Vector2(762, 182), &"ring_pull": Vector2(679, 365)},
		"blocks": [Rect2(235, 172, 424, 192)],
	},
	Save.VESSEL_PIER: {
		"title": "Утонувший причал", "size": Vector2i(1512, 540), "spawn": Vector2(120, 384), "dark": true,
		"spots": {&"sailboat": Vector2(1354, 298), &"ladder": Vector2(1444, 371)},
		"blocks": [Rect2(0, 0, 1512, 154), Rect2(0, 439, 1512, 101), Rect2(362, 168, 41, 55),
			Rect2(619, 393, 56, 31), Rect2(802, 166, 61, 55), Rect2(1070, 398, 52, 37)],
	},
	Save.VESSEL_EBB: {
		"title": "Великий отлив · 02:10", "size": Vector2i(1472, 634), "spawn": Vector2(120, 395),
		"speed": 0.8, "dark": true, "spots": {&"cave": Vector2(1359, 331),
			&"ebb_car": Vector2(423, 417), &"ebb_ribs": Vector2(899, 268), &"ebb_pew": Vector2(1106, 390)},
		"blocks": [Rect2(250, 115, 155, 156), Rect2(470, 419, 151, 139), Rect2(649, 137, 147, 201),
			Rect2(882, 380, 168, 159), Rect2(1124, 155, 116, 164)],
		"tainted": [Vector2(421, 281), Vector2(715, 378), Vector2(979, 337), Vector2(1249, 396)],
	},
}

const DRAWINGS: Array[StringName] = [&"chalk_1", &"chalk_2", &"chalk_3", &"chalk_4"]
const ENVELOPE: Array[StringName] = [&"photo", &"transcript", &"report"]
const GROUNDING: Array[StringName] = [&"notice", &"market", &"fence", &"prints"]
const VAT_LEADS: Array[StringName] = [&"vat", &"ledger", &"dana"]
const DRY_CLUES: Array[StringName] = [&"coat_clue", &"chalk", &"shelf", &"cup"]
const PIER_STOPS := [665.0, 1009.0, 1345.0]
