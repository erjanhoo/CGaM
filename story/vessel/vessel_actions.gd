extends RefCounted

const Save = preload("res://story/checkpoint_store.gd")
const Layout = preload("res://story/vessel/vessel_layout.gd")
const Lines = preload("res://story/vessel/vessel_lines.gd")
const Sound = preload("res://story/vessel/vessel_sound.gd")
const OPTIONAL_PROPS := [&"family_photo", &"lily_door", &"visitor_log", &"founder",
	&"sea_crack", &"church_bell", &"gilman", &"ring_pull", &"ebb_car", &"ebb_ribs", &"ebb_pew"]

var world


func start() -> void:
	refresh()
	match world.stage:
		Save.VESSEL_APARTMENT:
			await world.say("C2-01")
		Save.VESSEL_HYDRO:
			await world.say("C2-05")
		Save.VESSEL_ASYLUM:
			await world.think("Раньше я приезжал к ней в первое воскресенье месяца. Потом вообще перестал куда-либо ездить.")
			if world.state.get(&"apartment_bottle", -1) == 0 or (not world.state.has(&"apartment_bottle") and world.flask_drank):
				await world.think("Я сам чувствую запах. Она тоже почувствует.")
			else:
				await world.think("Трезвый. Это она тоже заметит.")
		Save.VESSEL_STREET:
			await world.say("C2-09")
		Save.VESSEL_CANNERY:
			await world.say("C2-10")
		Save.VESSEL_DRY:
			await world.say("C2-11")
		Save.VESSEL_BRINE:
			world.change_sanity(0, 25)
			world.threats._update_distortion()
			world.hearing.set_underwater(true)
			Sound.play(world, Sound.TIDE, -21.0)
			await world.cinematics.marina_rises()
			await world.say("C2-12")
			var response: int = await world.branch("C2-12-12")
			world.state[&"marina_choice"] = response
			if response == 1:
				await world.speak([["Марина", "Я рада, что тебя там не было. Ты бы пошёл в воду за меня. Тогда кто пришёл бы за ней?"]])
			await world.say("C2-12-end")
			world.hearing.set_underwater(false)
			var retreat: Tween = world.create_tween().set_parallel(true)
			retreat.tween_property(world.actors[&"marina"], "position:y", 309.0, 1.2)
			retreat.tween_property(world.actors[&"marina"], "modulate:a", 0.0, 1.2)
		Save.VESSEL_PIER:
			await world.say("C2-13")
		Save.VESSEL_EBB:
			await world.say("C2-14")
			if world.state.has(&"dana_freed"):
				await world.speak([["Радио", "Нашли женщину на берегу. Дана Уитлок. Говорит, кто-то ещё на отмели."]])


func available(id: StringName) -> bool:
	if id == &"phone":
		return not world.local.has(&"call") and (not world.local.has(&"voicemail") or world.local.has(&"ringing"))
	if id == &"whale":
		return world.local.has(&"call") and not world.local.has(id)
	if id in Layout.ENVELOPE:
		return world.local.has(&"envelope") and not world.local.has(id)
	if id == &"sailboat":
		return world.local.has(&"procession_done") and not world.local.has(id)
	if id == &"map":
		return world.local.has(&"helen_bone") and world.sanity <= 33 and not world.local.has(id)
	if id == &"seal":
		return hold_allowed(id)
	if id == &"dana":
		return not world.local.has(id) or (world.local.has(&"cutters") and not world.state.has(&"dana_freed"))
	return not world.local.has(id)


func hold_allowed(id: StringName) -> bool:
	match id:
		&"drain":
			return world.local.has(&"lamp") and world.local.has(&"tub")
		&"seal":
			return _all(Layout.VAT_LEADS) and world.state.has(&"amulet") and world.sanity <= 33
	return false


func refresh() -> void:
	var instructions := ""
	match world.stage:
		Save.VESSEL_APARTMENT:
			if not world.local.has(&"voicemail"):
				instructions = "Прослушайте сообщение Эрни"
			elif not world.local.has(&"call"):
				instructions = "Ответьте на звонок"
			elif not world.local.has(&"whale") or not world.local.has(&"coat"):
				instructions = "Возьмите кита и пальто"
			else:
				instructions = "Поезжайте в больницу Амброуза"
		Save.VESSEL_ASYLUM:
			if not world.local.has(&"nurse"):
				instructions = "Поговорите с медсестрой Брандт"
			elif not world.local.has(&"wing"):
				instructions = "Войдите в восточное крыло"
			elif _count(Layout.DRAWINGS) < 2:
				instructions = "Осмотрите рисунки на стенах"
			elif not world.local.has(&"key"):
				instructions = "Возьмите ключ на посту"
			elif not world.local.has(&"helen"):
				instructions = "Найдите Хелен в палате 7"
			else:
				instructions = "Спуститесь в водолечебницу"
		Save.VESSEL_HYDRO:
			if not world.local.has(&"tub"):
				instructions = "Осмотрите ванны · фонарь F"
			elif not world.local.has(&"lamp"):
				instructions = "Включите свет у слива"
			elif not world.local.has(&"amulet"):
				instructions = "Удерживайте E у слива"
			else:
				instructions = "Отнесите амулет Хелен"
		Save.VESSEL_HELEN:
			if not world.local.has(&"helen_bone"):
				instructions = "Покажите амулет Хелен"
			elif not world.local.has(&"map"):
				instructions = "Рассмотрите карту на стене"
			else:
				instructions = "Выйдите на стоянку"
		Save.VESSEL_PARK:
			if not world.local.has(&"ernie"):
				instructions = "Поговорите с Эрни"
			elif not _all(Layout.ENVELOPE):
				instructions = "Изучите три документа Эрни"
			else:
				instructions = "Езжайте по береговой дороге"
		Save.VESSEL_STREET:
			instructions = "Осмотрите Уотер-стрит (%d/4)" % _count(Layout.GROUNDING)
			if _all(Layout.GROUNDING):
				instructions = "Войдите на завод Халлорана"
		Save.VESSEL_CANNERY:
			if not _all(Layout.VAT_LEADS):
				instructions = "Обыщите цех, держитесь света"
			elif world.sanity > 33:
				instructions = "У знака погасите фонарь · F"
			else:
				instructions = "Удерживайте E у знака на стене"
		Save.VESSEL_DRY:
			instructions = "Изучите сухую комнату (%d/4)" % _count(Layout.DRY_CLUES)
			if _all(Layout.DRY_CLUES):
				instructions = "Пройдите в зал рассола"
		Save.VESSEL_BRINE:
			instructions = "Откройте шлюз на причал"
		Save.VESSEL_PIER:
			if not world.local.has(&"procession_done"):
				instructions = "Следуйте за Лили в темноте"
			elif not world.local.has(&"sailboat"):
				instructions = "Поднимите лодочку"
			else:
				instructions = "Спуститесь на отмель"
		Save.VESSEL_EBB:
			instructions = "Дойдите до пещеры под утёсом"
	world.update_objective(instructions)


func perform(id: StringName) -> bool:
	if id in OPTIONAL_PROPS:
		await _lead(id)
		return false
	match world.stage:
		Save.VESSEL_APARTMENT: return await _apartment(id)
		Save.VESSEL_ASYLUM: return await _asylum(id)
		Save.VESSEL_HYDRO: return await _hydro(id)
		Save.VESSEL_HELEN: return await _helen(id)
		Save.VESSEL_PARK: return await _park(id)
		Save.VESSEL_STREET: return await _street(id)
		Save.VESSEL_CANNERY: return await _cannery(id)
		Save.VESSEL_DRY: return await _dry(id)
		Save.VESSEL_BRINE:
			Sound.play(world, Sound.SLUICE, -14.0)
			await world.get_tree().create_timer(0.65, false).timeout
			Sound.play(world, Sound.LULLABY, -20.0)
			return await world.go(Save.VESSEL_PIER)
		Save.VESSEL_PIER: return await _pier(id)
		Save.VESSEL_EBB:
			return await _cave()
	return false


func _apartment(id: StringName) -> bool:
	match id:
		&"phone":
			if not world.local.has(&"voicemail"):
				world.mark(&"voicemail")
				await world.say("C2-01-V")
				schedule_callback()
			else:
				world.phone.try_answer(world.feet.global_position)
				world.mark(&"call")
				await world.say("C2-01-A")
				var response: int = await world.branch("C2-01-A5")
				world.state[&"brandt_call_choice"] = response
				await world.say("C2-01-A-end")
				CaseJournal.record(&"vessel_call")
		&"whale":
			await _lead(id)
		&"letters":
			world.mark(id)
			await world.think(Lines.LEADS[id])
			var response: int = await world.choose(["Открыть последнее письмо.", "Закрыть коробку."])
			if response == 0:
				world.change_sanity(-5)
				world.state[&"letter_read"] = true
				await world.think("На листке карандашом, до дыр: «Джоши, его обещали раньше, чем ты родился».")
			else:
				await world.think("Два года не читал. Ещё один день ничего не изменит.")
		&"coat":
			world.mark(id)
			await world.think("Пальто сырое со вчера. В кармане ключи.")
		&"bottle":
			var answer: int = await world.branch("C2-01-B2")
			if answer < 2:
				world.mark(id)
				world.change_sanity(10 if answer == 0 else 5)
				world.state[&"apartment_bottle"] = answer
		&"exit":
			if not world.local.has(&"call"):
				await world.think("Нужно сначала проверить телефон.")
			elif world.local.has(&"whale") and world.local.has(&"coat"):
				return await world.go(Save.VESSEL_ASYLUM)
			else:
				await world.think("Ключи от машины в пальто. И нужно взять кита.")
	return false


func schedule_callback() -> void:
	await world.get_tree().create_timer(2.0, false).timeout
	world.mark(&"ringing")
	world.phone.start_ringing()
	refresh()


func _asylum(id: StringName) -> bool:
	if id in Layout.DRAWINGS:
		if world.local.has(&"wing"):
			world.change_sanity(-5)
			await _lead(id)
		return false
	match id:
		&"nurse":
			var nurse = world.actors[&"nurse"]
			var animate_speaker := func():
				if world.dialogue.lines[world.dialogue.line_index][0] == nurse.speaker_name:
					nurse.speak_to(world.feet.global_position)
				else:
					nurse.clear_story_pose()
			world.dialogue.line_started.connect(animate_speaker)
			await world.say("C2-02-N")
			var response: int = await world.branch("C2-02-N5")
			world.state[&"brandt_desk_choice"] = response
			await world.say("C2-02-N-end")
			world.dialogue.line_started.disconnect(animate_speaker)
			nurse.clear_story_pose()
			world.mark(id)
		&"wing":
			if not world.local.has(&"nurse"):
				await world.think("Сначала зарегистрируюсь у Брандт.")
				return false
			world.open_gate(id)
			await world.cut_asylum_power()
			await world.say("C2-03")
		&"key":
			if _count(Layout.DRAWINGS) < 2:
				await world.think("Как она сказала? Палата семь. Сначала осмотрю рисунки в коридоре.")
				return false
			world.mark(id)
			await world.think("На связке бирка «Водолечебница». Возьму на всякий случай.")
		&"ward":
			if world.local.has(&"key"):
				world.open_gate(id)
			else:
				await world.think("Заперто. Ключи должны быть на посту медсестёр.")
		&"helen":
			if not world.local.has(&"ward"):
				return false
			world.actors[id].clear_story_pose()
			world.actors[id].face_toward(world.feet.global_position)
			await world.say("C2-04")
			var greeting: int = await world.branch("C2-04-05")
			world.state[&"helen_greeting"] = greeting
			await world.say("C2-04-whale")
			var question: int = await world.branch("C2-04-21")
			world.state[&"helen_ward_choice"] = question
			if question == 0:
				Sound.play(world, Sound.LULLABY, -19.0)
			await world.say("C2-04-end")
			world.change_sanity(-5)
			world.mark(id)
		&"basement":
			if world.local.has(&"helen"):
				return await world.go(Save.VESSEL_HYDRO)
			await world.think("Нужно сначала поговорить с мамой.")
	return false


func _hydro(id: StringName) -> bool:
	match id:
		&"tub":
			world.set_vision(true)
			world.change_sanity(-10)
			await world.say("C2-05-L")
			var response: int = await world.branch("C2-05-L6")
			world.state[&"lilith_vision_choice"] = response
			if response == 2:
				await world.think("Пальцы прошли сквозь плечо. Холодно, как в морозильнике.")
			await world.say("C2-05-L-end")
			Sound.play(world, Sound.TIDE, -22.0)
			var vision = world.actors[&"vision"]
			var dissolve: Tween = world.create_tween()
			dissolve.tween_property(vision, "modulate:a", 0.0, 0.6)
			await dissolve.finished
			world.set_vision(false)
			world.mark(id)
		&"breaker":
			world.mark(id)
			world.mark(&"lamp")
			world.light_drain()
		&"drain":
			if not hold_allowed(id):
				await world.think("Воду не разглядеть. Нужно осмотреть ванны и включить свет у слива.")
				return false
			world.mark(&"amulet")
			world.mark(id)
			world.state[&"amulet"] = true
			world.amulet_indicator.show()
			world.threats.dismiss(true)
			await world.say("C2-05-DG")
		&"upstairs":
			if world.local.has(&"amulet"):
				return await world.go(Save.VESSEL_HELEN)
			await world.think("Без амулета Хелен не будет говорить.")
	return false


func _helen(id: StringName) -> bool:
	match id:
		&"helen_bone":
			world.actors[id].face_toward(world.feet.global_position)
			await world.say("C2-06-order")
			await world.say("C2-06-father")
			var question: int = await world.branch("C2-06-15")
			world.state[&"helen_father_choice"] = question
			await _ask_helen()
			await world.say("C2-06-ebb")
			var family: int = await world.branch("C2-06-30")
			world.state[&"helen_family_choice"] = family
			await world.say("C2-06-when")
			var plan: int = await world.branch("C2-06-38")
			world.state[&"helen_plan_choice"] = plan
			await world.speak([["Хелен", "Дай руку."]])
			world.change_sanity(0, 30)
			world.threats._update_distortion()
			await world.cinematics.amulet_memory()
			await world.say("C2-06-hand")
			world.mark(id)
			world.art.reveal = true
			world.art.queue_redraw()
			world.play_chime()
			CaseJournal.record(&"vessel_order")
		&"map":
			await world.say("C2-06-map")
			await world.cinematics.read_evidence(&"vessel_map")
			world.mark(id)
			CaseJournal.record(&"vessel_map")
		&"leave":
			if world.local.has(&"map"):
				return await world.go(Save.VESSEL_PARK)
			await world.think("На стене что-то есть. Хелен хочет, чтобы я это увидел.")
	return false


func _ask_helen() -> void:
	var questions: Array[String] = []
	var evidence: Array[StringName] = []
	if CaseJournal.discovered.has(&"wreck_wall"):
		questions.append("Кто закрасил спираль в самолёте?")
		evidence.append(&"vessel_question_spiral")
	if CaseJournal.discovered.has(&"wreck_prints"):
		questions.append("Ладони в обломках могли быть Лилиными?")
		evidence.append(&"vessel_question_prints")
	if questions.is_empty():
		return
	questions.append("Спросить о Великом отливе")
	var selected: int = await world.choose(questions)
	if selected == evidence.size():
		return
	var id := evidence[selected]
	if id == &"vessel_question_spiral":
		await world.speak([["Джошуа", "Под краской на стене самолёта был тот же знак."],
			["Хелен", "Краска скрывает имя. С дерева имя можно счистить. С человека — нет."]])
	else:
		await world.speak([["Джошуа", "В салоне остались следы маленьких ладоней. Она пыталась выбраться?"],
			["Хелен", "Лили была жива, когда её забрали. Кто оставил следы, я не знаю."]])
	CaseJournal.record_optional(id)


func _park(id: StringName) -> bool:
	if id in Layout.ENVELOPE:
		var entry := StringName("vessel_" + String(id))
		await world.cinematics.read_evidence(entry)
		await _lead(id)
		CaseJournal.record(entry)
		if _all(Layout.ENVELOPE):
			world.change_sanity(10)
			await world.say("C2-07-after-evidence")
			var decision: int = await world.branch("C2-07-22")
			world.state[&"ernie_whale_choice"] = decision
			if decision == 0:
				world.state[&"shown_whale"] = true
			await world.say("C2-07-end")
		return false
	match id:
		&"ernie":
			world.change_sanity(15)
			await world.say("C2-07")
			var answer: int = await world.branch("C2-07-10")
			world.state[&"ernie_envelope_choice"] = answer
			if answer == 1:
				await world.think("Он даже не спросил, про какой фонарь я говорю. Знал с самого начала.")
			await world.say("C2-07-envelope")
			world.mark(id)
			world.mark(&"envelope")
		&"sedan":
			if _all(Layout.ENVELOPE):
				await world.cinematics.coast_road()
				var arrived: bool = await world.go(Save.VESSEL_STREET)
				if not arrived:
					world.overlay.hint.show()
					world.meter.show()
				return arrived
			await world.think("Нужно забрать бумаги Эрни. Он оставил их на капоте.")
	return false


func _street(id: StringName) -> bool:
	if id in Layout.GROUNDING:
		if id != &"prints":
			world.change_sanity(5)
		else:
			CaseJournal.record(&"vessel_prints")
		await _lead(id)
	elif _all(Layout.GROUNDING):
		return await world.go(Save.VESSEL_CANNERY)
	else:
		await world.think("Сначала осмотрю следы и саму улицу. Нужно знать, куда они её увели.")
	return false


func _cannery(id: StringName) -> bool:
	match id:
		&"vat", &"ledger":
			await _lead(id)
			if id == &"ledger":
				CaseJournal.record(&"vessel_ledger")
		&"dana":
			if not world.local.has(id):
				await world.say("C2-10-D")
				var question: int = await world.branch("C2-10-D8")
				world.state[&"dana_question"] = question
				world.mark(id)
			await _free_dana()
		&"cutters":
			world.mark(id)
			await world.think("Кусачки. Ими можно освободить Дану.")
		&"seal":
			if not _all(Layout.VAT_LEADS):
				await world.think("Что скрывает это место? Проверю чаны, журнал и поговорю с женщиной.")
			elif world.sanity > 33:
				await world.think("Подержу кость у стены. Хелен говорила: погаси фонарь, иначе ничего не увидишь.")
			elif hold_allowed(id):
				return await world.go(Save.VESSEL_DRY)
	return false


func _free_dana() -> void:
	var answer: int = await world.choose(["Перекусить цепь.", "Пообещать вернуться за ней."])
	if answer == 0 and not world.local.has(&"cutters"):
		await world.think("Цепь приварена. Нужно найти чем её перекусить.")
		return
	if answer == 1:
		world.state[&"dana_waits"] = true
		await world.speak([["Дана", "Тот, кто приковал меня, тоже обещал вернуться."],
			["Джошуа", "Я вернусь. Тихо, не высовывайся."]])
		return
	world.state[&"dana_freed"] = true
	world.state.erase(&"dana_waits")
	await world.speak([["Джошуа", "Держи руки ближе к себе. Я перекушу проволоку."],
		["Дана", "Я доберусь до шоссе и найду кого-нибудь из полиции штата."],
		["Джошуа", "Спроси лейтенанта Харкера. Скажи, что тела с дуба принесли отсюда."],
		["Дана", "А ты?"], ["Джошуа", "Мне в другую сторону."]])
	await world.cinematics.dana_escapes()


func _dry(id: StringName) -> bool:
	if id in Layout.DRY_CLUES:
		await _lead(id)
		if id == &"coat_clue":
			CaseJournal.record(&"vessel_coat")
		if _all(Layout.DRY_CLUES):
			await world.cinematics.reconstruct()
			world.change_sanity(15)
	elif _all(Layout.DRY_CLUES):
		return await world.go(Save.VESSEL_BRINE)
	else:
		await world.think("Всё ещё можно понять, как Лили здесь жила. Я должен осмотреть комнату.")
	return false


func _pier(id: StringName) -> bool:
	if id == &"sailboat":
		await world.say("C2-13-SB")
		world.mark(id)
		world.state[&"boat"] = true
		CaseJournal.record(&"vessel_boat")
	elif world.local.has(&"sailboat"):
		return await world.go(Save.VESSEL_EBB, maxi(world.sanity, 30))
	else:
		await world.think("Нельзя идти дальше. Лили оставила мне что-то на досках.")
	return false


func _cave() -> bool:
	Sound.play(world, Sound.SIRENS, -20.0)
	await world.think("Вот и Устье. Зубы, как на мамином рисунке. Лодка Ордена уже вытащена на гальку. За спиной — сирены. Вода вернётся завтра в 03:12.")
	var answer: int = await world.choose(["Я иду за тобой, жучок", "Оглянуться на Амброуз"])
	world.state[&"final_choice"] = answer
	if answer == 0:
		await world.speak([["Джошуа", "Я иду за тобой, жучок. Потерпи ещё чуть-чуть."]])
	else:
		await world.think("Там мой дом. И её дверь, которую я так и не открыл. Открою, когда она вернётся.")
	world.player.restore_lantern(true)
	await world.play_epilogue()
	return await world.go(Save.VESSEL_COMPLETE)


func _lead(id: StringName) -> void:
	world.mark(id)
	await world.think(Lines.LEADS[id])


func _all(ids: Array[StringName]) -> bool:
	return _count(ids) == ids.size()


func _count(ids: Array[StringName]) -> int:
	var collected := 0
	for id in ids:
		if world.local.has(id):
			collected += 1
	return collected
