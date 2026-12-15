extends RefCounted

const Body = preload("res://story/vessel/tainted.gd")
const WAVES = {
	1:[["Осквернённый"]], 2:[["Матрос","Багор","Матрос"],["Дана"]],
	5:[["Пациент","Матрос"],["Громила"]], 8:[["Матрос","Багор"],["Матрос","Матрос","Багор"]],
	9:[["Матрос","Матрос"],["Багор","Матрос","Рыбак"],["Матрос","Матрос","Матрос"],["Громила","Матрос","Матрос"]]
}
const PLEAS = {"Дана":"Посмотри мне в лицо. Я ещё здесь.","Элли":"Дана в порядке? Она выбралась?",
	"Пациент":"Сестра? Уже пора в ванну? Я хорошо себя вёл.","Рыбак":"У меня был траулер. «Глубокая милость». Он сам прыгнул. Даже не боялся."}
const WORDS = ["Мама?..","Как холодно…","Не хочу вниз.","Где берег?","Пожалуйста…","Я дома?","Это я…","Посмотри…"]
var w
var foes := []
var charge := -1.0
var cooldown := 0.0
var shove := 0.0
var roll := 0.0
var dodge := Vector2.ZERO
var heal := 0.0
var reload_time := 0.0
var age := 0.0
var aid := 4.0
var rest := 0.0
var hit := 0.0
var lightning := 12.0
var bolt := 0.0
var rock := Vector2.ZERO
var fall := 0.0
var tremor := 8.0
var swing := 0.0
var aim := Vector2.RIGHT
var words := WORDS.duplicate()

func active() -> bool:
	return not foes.is_empty()

func spawn():
	var s: Dictionary = w.state
	if not WAVES.has(w.room) or s.wave >= WAVES[w.room].size() or active():
		return
	if w.room == 1 and not s.has("Лодка") or w.room == 2 and s.wave == 1 and not s.has("Фриз") or w.room == 8 and s.wave == 1 and not s.has("Обрыв"):
		return
	age = 0
	aid = 4
	words.shuffle()
	var wave: Array = WAVES[w.room][s.wave]
	for i in wave.size():
		var id := str(s.wave)+"."+str(i)
		if s.dead.has(id):
			continue
		var role: String = wave[i]
		if role == "Дана" and s.get("freed",false):
			role = "Элли"
		var body := Body.new()
		w.add_child(body)
		body.position = Vector2(670+74*i,[283,409,186][i])
		if body.position.distance_to(w.feet()) < 175:
			body.position.x = 344
		if w.room == 8 and s.wave == 0:
			body.position = Vector2(401,218+160*i)
		var brute := role == "Громила"
		body.scale = Vector2.ONE*(1.45 if brute else 1.0)
		var hp := 160 if brute else (70 if role == "Багор" else 60)
		foes.append({"id":id,"body":body,"role":role,"hp":hp,"total":hp,"wind":0.0,"stun":1.0,
			"beam":0.0,"plea":0.0,"asked":false,"rage":0.0,"brace":0.0,"jab":false})
	if not active():
		advance()

func input(event):
	if not w.state.has("Лодка") or w.room >= 10 or heal > 0 or reload_time > 0:
		return
	var key = event.physical_keycode if event is InputEventKey else 0
	var mouse = event.button_index if event is InputEventMouseButton else 0
	if key == KEY_U or mouse == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			if mouse and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and w.state.has("Эрни"):
				attack("shot")
			else:
				charge = 0
		elif charge >= 0:
			attack("heavy" if charge >= 0.6 else "light")
			charge = -1
	elif event.is_pressed():
		if key == KEY_K or mouse == MOUSE_BUTTON_RIGHT and not w.state.has("Эрни"):
			attack("push")
		if key == KEY_SPACE and roll <= 0:
			roll = 0.8
			dodge = Input.get_vector("move_left","move_right","move_up","move_down")
			if dodge == Vector2.ZERO:
				dodge = direction()
		if key == KEY_H and w.state.med > 0 and w.state.hp < 100:
			heal = 2
			charge = -1
		if key == KEY_L and w.state.has("Эрни"):
			attack("shot")
		if key == KEY_R and w.state.ammo < 6 and w.state.spare > 0:
			reload_time = 2
			charge = -1

func direction() -> Vector2:
	return Vector2.RIGHT.rotated(w.player.BEAM_ROTATION[w.player.facing])

func attack(kind:String):
	if kind == "push":
		if shove > 0:
			return
		shove = 2
	elif cooldown > 0:
		return
	else:
		cooldown = 0.45
	aim = direction()
	if kind == "shot":
		if w.state.ammo <= 0:
			w.flash("R  ·  Перезарядить",1)
			return
		w.state.ammo -= 1
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			aim = (w.get_global_mouse_position()-w.feet()+Vector2(0,36)).normalized()
		w.Sound.play(w,preload("res://assets/audio/gully_gate_snap.wav"),-7)
	else:
		w.Sound.play(w,w.Sound.OARS,-19)
	swing = 0.18
	var best := 900.0 if kind == "shot" else 89.0
	var victim = null
	for enemy in foes:
		var v: Vector2 = enemy.body.position-w.feet()
		if v.length() < best and (v.length() <= 42 or aim.dot(v.normalized()) >= (0.90 if kind == "shot" else -0.12)):
			best = v.length()
			victim = enemy
	if victim == null:
		return
	if kind == "push":
		if victim.brace <= 0:
			victim.wind = 0
			victim.jab = false
			victim.body.recoil()
			victim.stun = 0.8
			victim.body.position += w.feet().direction_to(victim.body.position)*32
			if victim.role == "Громила":
				victim.brace = 6
		return
	if kind == "heavy" and victim.role != "Громила":
		victim.stun = 0.65
		victim.wind = 0
		victim.jab = false
	hurt(victim,20 if kind == "light" else 45)

func hurt(e:Dictionary,damage:int):
	if e.plea > 0:
		finish(e,false)
		return
	e.hp -= damage
	e.body.recoil()
	if e.hp <= e.total*0.5 and not e.asked:
		var scripted := PLEAS.has(e.role)
		if scripted or (e.rage <= 0 and randf()<0.35 and not words.is_empty() and foes.filter(func(other): return other.body.position.distance_to(w.feet()) < 96).size() < 2):
			w.hum.volume_db = -64
			e.body.begin_plea(w.feet())
			e.plea = 2.5
			e.asked = true
			e.wind = 0
			e.hp = maxi(1,e.hp)
			w.flash(e.role+"   ·   "+(PLEAS[e.role] if scripted else words.pop_back()),2.5)
			return
		e.asked = true
	if e.hp <= 0:
		finish(e,false)

func finish(e:Dictionary,spared:bool):
	if spared or e.plea > 0:
		w.adjust((5 if spared else -5)*(2 if e.role=="Дана" else 1))
		w.flash("Человек ещё там…" if spared else "Голос оборвался.",1.8)
		if e.role == "Рыбак":
			w.flash("Он видел, как отец вошёл в воду." if spared else "«Глубокая милость». Он был с отцом на траулере.",3.5)
	if PLEAS.has(e.role):
		w.state[e.role] = "spared" if spared else "killed"
	w.state.dead[e.id] = true
	foes.erase(e)
	e.body.play_exit(spared or w.room == 9)
	if not active():
		advance()
	else:
		w.save()

func advance():
	w.lock(true)
	var s: Dictionary = w.state
	s.wave += 1
	match w.room:
		1: await w.story.say("-Сапоги сгнили насквозь. На пальце обручальное кольцо.|-Чей-то муж. Был.")
		2:
			if s.wave == 2:
				await w.story.say("-Она вошла в воду, как будто шла домой. Она ещё там." if s.get("Дана",s.get("Элли")) == "spared" else "-Она ещё что-то говорила. Прости.")
		5:
			if s.wave == 1:
				await w.story.still("shadow","-Под водой что-то двинулось. Я так и не увидел, где оно кончается.|-Не кит, малышка. Я тебе соврал.")
			else:
				s.collapse = true
				w.adjust(-10)
				w.flash("Обвал! К лестнице!",3)
		9:
			if s.wave == 2:
				w.adjust(-15)
				w.ambience.stop()
				w.hum.stop()
				w.film.show_scene("cameo")
				await w.get_tree().create_timer(1,false).timeout
				w.film.hide()
				await w.story.say("ЭСкажи, что тоже это видел.|ДНет.|ЭХорошо. Я тоже нет.|-Он ещё спит. Просто повернулся во сне.")
				w.ambience.play()
				w.hum.play()
			if s.wave == 4:
				await w.story.say("ЭИди! Этих я удержу.|ДЭрни…|ЭТогда я вызвал тебя на дело. Дай мне закончить это. Иди за дочкой.")
	w.save()
	w.lock(false)
	spawn()

func wound(amount:int):
	if roll > 0.45 or hit > 0:
		return
	w.state.hp -= amount
	hit = 0.48
	heal = 0
	rest = 0
	w.Sound.play(w,w.Sound.DETECTED,-12)

func tick(dt:float):
	if w.room >= 10:
		return
	age += dt
	for key in ["cooldown","shove","roll","hit","swing","bolt"]:
		set(key,maxf(0,get(key)-dt))
	if charge >= 0:
		charge += dt
	if roll > 0.45:
		w.player.position += dodge*dt*183
		w.constrain()
	if heal > 0:
		heal -= dt
		if heal <= 0:
			w.state.med -= 1
			w.state.hp = mini(100,w.state.hp+40)
	if reload_time > 0:
		reload_time -= dt
		if reload_time <= 0:
			var n := mini(w.state.spare,6-w.state.ammo)
			w.state.spare -= n
			w.state.ammo += n
	if not active():
		rest += dt
		if rest > 10 and w.state.hp%20 != 0:
			w.state.hp += 1
			rest = 9.75
		return
	rest = 0
	if w.room in [8,9]:
		storm(dt)
	if w.room == 9:
		aid -= dt
		if aid <= 0:
			aid = 4
			for e in foes:
				if e.plea <= 0 and not PLEAS.has(e.role):
					w.Sound.play(w,preload("res://assets/audio/gully_gate_snap.wav"),-15)
					hurt(e,30)
					break
			if w.busy:
				return
	if (w.room == 5 and w.state.wave == 1 and age >= 90) or (w.room == 9 and w.state.wave == 3 and (age >= 60 or foes.size() == 1)):
		for e in foes:
			e.body.play_exit(true)
		foes.clear()
		advance()
		return
	var slow := foes.any(func(e): return e.plea > 0)
	if slow:
		w.hum.volume_db = -64
	for e in foes.duplicate():
		if e.plea > 0:
			e.body.plea_time += dt
			e.plea -= dt
			if e.plea <= 0:
				e.body.pleading = false
				if PLEAS.has(e.role) or randf() < 0.30:
					finish(e,true)
					return
				e.wind = 0.6
			continue
		var elapsed := dt * 0.5 if slow else dt
		e.body.stagger_left = maxf(0.0, e.body.stagger_left - elapsed)
		chase(e, elapsed)
		e.body.sync_attack(e.wind, elapsed)

func storm(dt:float):
	lightning -= dt
	tremor -= dt
	if lightning < 0:
		lightning = randf_range(8,15)
		bolt = 0.3
		for e in foes:
			e.stun = 1
			e.wind = 0
	if tremor < 0:
		tremor = randf_range(6,10)
		rock = w.feet().clamp(Vector2(260,190),Vector2(865,407))
		if w.room == 8 and absf(rock.x-535)<85:
			rock.x = 694
		fall = 1
	if fall > 0:
		fall -= dt
		if fall <= 0:
			if rock.distance_to(w.feet()) < 33:
				wound(30)
			w.Sound.play(w,w.Sound.SLUICE,-16)

func chase(e:Dictionary,dt:float):
	var b = e.body
	var v: Vector2 = w.feet()-b.position
	var dist := v.length()
	var brute: bool = e.role == "Громила"
	var hook: bool = e.role == "Багор"
	var reach := 99 if hook else (77 if brute else 54)
	for key in ["stun","beam","rage","brace"]:
		e[key] = maxf(0,e[key]-dt)
	for key in w.points:
		if key.begins_with("Фонарь") and not w.state.has(key) and b.position.distance_to(w.points[key])<91:
			e.rage = 2
	if w.player.lantern_fade > 0.6 and not brute and e.beam <= 0 and e.rage <= 0 and dist<311 and direction().dot(-v.normalized())>0.77:
		e.stun = 1
		e.beam = 4
		e.wind = 0
		e.jab = false
	b.frozen = e.stun > 0
	b.modulate = Color("ff8977") if e.rage > 0 else Color.WHITE
	b.facing = v.normalized()
	b.queue_redraw()
	if b.frozen:
		return
	if e.wind > 0:
		e.wind -= dt
		if e.wind <= 0:
			b.show_impact()
			if dist <= reach+10:
				wound((40 if brute else (15 if e.jab else 20) if hook else 25)+(10 if e.rage > 0 else 0))
				if hook and not e.jab and roll <= 0.45:
					w.player.position -= v.normalized()*minf(64,dist-26)
					e.jab = true
					e.wind = 0.5
					return
			e.jab = false
			e.stun = 1.3 if brute else 0.85
	elif dist <= reach:
		if w.room == 1 and not w.state.has("taught"):
			w.state.taught = true
			w.flash("Пробел  ·  Перекат",1.5)
			e.wind = 1.4
			return
		e.wind = 1.0 if brute else (0.8 if hook else 0.65)
		w.Sound.play(w,w.Sound.GILLS,-12)
	else:
		var move := v.normalized()
		for other in foes:
			if other != e and b.position.distance_to(other.body.position)<39:
				move += other.body.position.direction_to(b.position)*0.8
		b.position += move*dt*(80 if brute else 100)*(1.32 if e.rage > 0 else 1.0)
		b.position = b.position.clamp(Vector2(96,153),Vector2(946,446))
		if w.room == 8 and b.position.x>488 and b.position.x<603:
			b.position.y = clampf(b.position.y,259,290)
		b.step += dt*10
