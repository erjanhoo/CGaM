extends RefCounted

const ORDER: Array[StringName] = [&"whale", &"hospital_mark", &"hospital_register",
	&"memory", &"wreck_wall", &"hospital_slip"]

const CARDS := {
	&"whale": {"kind": &"object", "title": "Деревянный кит", "detail": "Свежий надрез на брюшке"},
	&"hospital_mark": {"kind": &"trace", "title": "Спираль в палате", "detail": "Спираль и цифры 07"},
	&"hospital_register": {"kind": &"document", "title": "Журнал посещений", "detail": "Запись на 02:17"},
	&"memory": {"kind": &"memory", "title": "Стена кухни", "detail": "Детское воспоминание"},
	&"wreck_wall": {"kind": &"trace", "title": "Знак в фюзеляже", "detail": "Узор под слоем краски"},
	&"hospital_slip": {"kind": &"document", "title": "Пропуск из архива", "detail": "Палата 07 · 02:17"},
}

const TYPES := {
	&"object": ["ПРЕДМЕТ", Color("#e0b47a")],
	&"trace": ["СЛЕД", Color("#a5c3b4")],
	&"document": ["ДОКУМЕНТ", Color("#c9b893")],
	&"memory": ["ВОСПОМИНАНИЕ", Color("#c4abcf")],
}

const CONNECTIONS := {
	&"same_spiral": {
		"pair": [&"whale", &"hospital_mark"],
		"ink": Color("#dbac68"), "route_offset": 0.0,
		"title": "Один и тот же знак",
		"detail": "На ките и стене одинаковый рисунок. Стоит спросить Хелен, кто нанёс знак в палате.",
	},
	&"same_time": {
		"pair": [&"hospital_register", &"hospital_slip"],
		"ink": Color("#d6c09e"), "route_offset": 15.0,
		"title": "Совпадение времени",
		"detail": "В журнале и на пропуске указано 02:17. Возможно, визит и изъятие дела произошли одновременно.",
	},
	&"same_ward": {
		"pair": [&"hospital_mark", &"hospital_slip"],
		"ink": Color("#a7bdae"), "route_offset": -15.0,
		"title": "Палата 07",
		"detail": "Номер палаты есть и на стене, и на пропуске. Хелен может помнить, зачем его записали.",
	},
}


static func find_connection(first: StringName, second: StringName) -> StringName:
	for id: StringName in CONNECTIONS:
		var pair: Array = CONNECTIONS[id].pair
		if first in pair and second in pair:
			return id
	return &""
