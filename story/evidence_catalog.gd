extends RefCounted

const ORDER: Array[StringName] = [&"whale", &"hospital_mark", &"hospital_register",
	&"memory", &"wreck_wall", &"hospital_slip"]

const CHAPTER_ORDER: Array[StringName] = [&"whale", &"wreck_wall", &"vessel_photo",
	&"memory", &"vessel_map", &"vessel_ledger", &"vessel_boat", &"vessel_coat", &"vessel_report"]

const CARDS := {
	&"whale": {"kind": &"object", "title": "Деревянный кит", "detail": "Свежий надрез на брюшке"},
	&"hospital_mark": {"kind": &"trace", "title": "Спираль в палате", "detail": "Спираль и цифры 07"},
	&"hospital_register": {"kind": &"document", "title": "Журнал посещений", "detail": "Запись на 02:17"},
	&"memory": {"kind": &"memory", "title": "Стена кухни", "detail": "Детское воспоминание"},
	&"wreck_wall": {"kind": &"trace", "title": "Знак в фюзеляже", "detail": "Узор под слоем краски"},
	&"hospital_slip": {"kind": &"document", "title": "Пропуск из архива", "detail": "Палата 07 · 02:17"},
	&"vessel_photo": {"kind": &"document", "title": "Снимок N417AR", "detail": "Знак до покраски"},
	&"vessel_map": {"kind": &"memory", "title": "Маршрут со стены", "detail": "Завод, причал, пещера"},
	&"vessel_ledger": {"kind": &"document", "title": "Журнал завода", "detail": "Сухой груз к Устью"},
	&"vessel_boat": {"kind": &"object", "title": "Деревянная лодочка", "detail": "Красная полоса и буква J"},
	&"vessel_coat": {"kind": &"object", "title": "Жёлтый плащ", "detail": "Плащ Лили на подушке"},
	&"vessel_report": {"kind": &"document", "title": "Дело отца", "detail": "Траулер в Иннсмуте"},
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
	&"same_carving": {
		"pair": [&"whale", &"vessel_photo"], "ink": Color("#dbac68"), "route_offset": 0.0,
		"title": "Подпись из прошлого",
		"detail": "Спираль на ките совпадает с узором на снимке N417AR. Кто-то поставил этот знак на игрушке уже после крушения.",
	},
	&"destination": {
		"pair": [&"vessel_ledger", &"vessel_map"], "ink": Color("#a7bdae"), "route_offset": -10.0,
		"title": "Путь к Устью",
		"detail": "На стене был путь от завода к пещере. Журнал подтверждает, что «сухой груз» отправили в ту же сторону.",
	},
	&"two_toys": {
		"pair": [&"whale", &"vessel_boat"], "ink": Color("#d6c09e"), "route_offset": 13.0,
		"title": "Два отца, две игрушки",
		"detail": "Мой отец вырезал для меня лодку, я для Лили — кита. Обе игрушки оказались у Ордена.",
	},
}


static func find_connection(first: StringName, second: StringName) -> StringName:
	for id: StringName in CONNECTIONS:
		var pair: Array = CONNECTIONS[id].pair
		if first in pair and second in pair:
			return id
	return &""
