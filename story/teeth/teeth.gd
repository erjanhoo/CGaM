extends Node2D

const Save = preload("res://story/checkpoint_store.gd")
const Manual = preload("res://story/manual_save.gd")
const UI = preload("res://menu/interface_style.gd")
const Sound = preload("res://story/vessel/vessel_sound.gd")
const Glow = preload("res://assets/lighting/lantern_light.png")
const ACTORS = {
	"Эрни": preload("res://story/characters/ernie.tscn"),
	"Хелен": preload("res://story/characters/helen.tscn"),
	"Марина": preload("res://story/characters/marina.tscn"),
	"Лили": preload("res://story/characters/lilith.tscn")
}
const ROOMS = ["", "Устье", "Галерея Песни", "Грот невест", "Келья хранителя", "Разлом",
	"Амброуз • Водолечебница", "Стоянка", "Лестница паломников", "Риф", "Четыре столпа", "Зубы", "Дом"]
const POINTS = [
	{}, {"Лодка":Vector2(316,305)},
	{"Фриз":Vector2(528,192)},
	{"Кольцо":Vector2(389,362),"Печать":Vector2(795,197)},
	{"Доска":Vector2(321,184),"Песенник":Vector2(505,389),"Снимки":Vector2(763,188)},
	{"Лестница":Vector2(798,225)},
	{"Хелен":Vector2(555,280)}, {"Эрни":Vector2(557,288)},
	{"Обрыв":Vector2(490,275)},
	{"Фонарь":Vector2(382,202),"Фонарь II":Vector2(450,384),"Фонарь III":Vector2(644,202),"Фонарь IV":Vector2(736,384)},
	{"Волны":Vector2(342,192),"Киль":Vector2(684,192),"Спираль":Vector2(342,398),"Семь зарубок":Vector2(684,398)},
	{"Сайлас":Vector2(607,305),"Вода":Vector2(405,339),"Лили":Vector2(508,340)},
	{"Дверь":Vector2(631,152)}
]
const NEXT = Vector2(922,295)
const HOME = Vector2(132,295)
var stage := Save.TEETH
var state := {}
var attitude := ""
var flask_drank := false
var sanity := 60
var room := 1
var busy := true
var target := ""
var points := {}
var actors := {}
var cultists := {}
var elapsed := 0.0
var dark := 0.0
var notice_time := 0.0
var hold := 0.0
var side := 0
var choosing := false
var scene_time := 0.0
var overlay := preload("res://story/street/travel_overlay.gd").new()
var cue := preload("res://story/interaction_cue.gd").new()
var meter := preload("res://story/forest/sanity_meter.gd").new()
var vitality := preload("vitals.gd").new()
var art := preload("reef.gd").new()
var story := preload("script.gd").new()
var combat := preload("combat.gd").new()
var distortion := ShaderMaterial.new()
var film := preload("visions.gd").new()
var notice := UI.label("",22)
var ambience := AudioStreamPlayer.new()
var hum := AudioStreamPlayer.new()
@onready var player = $Joshua
@onready var dialogue = $Dialogue/DialogueUI

func _ready():
	var data := Save.arrival_snapshot(get_tree(),stage)
	attitude = data.get("ernie_first_call_attitude","")
	flask_drank = data.get("flask_drank",false)
	state = data.get("vessel",{}).duplicate(true)
	sanity = data.get("sanity",60)
	state.merge({"hp":100,"med":0,"ammo":0,"spare":0,"entry":sanity,"room":1,"wave":0,"dead":{},"lit":true})
	room = clampi(state.room,1,12)
	var manual := Manual.take(self,stage)
	story.w = self
	combat.w = self
	art.w = self
	film.w = self
	vitality.w = self
	add_child(art)
	art.revisit()
	add_child(cue)
	add_child(overlay)
	overlay.layer = 9
	for item in [meter,vitality,notice,film]:
		overlay.add_child(item)
	overlay.move_child(overlay.black,-1)
	if room < 12:
		var hearing := preload("res://story/forest/perception_audio.gd").new()
		add_child(hearing)
		hearing.attach(meter)
		var layer := CanvasLayer.new()
		layer.layer = 5
		add_child(layer)
		var effect := ColorRect.new()
		distortion.shader = preload("res://story/forest/gully_distortion.gdshader")
		effect.material = distortion
		effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(effect)
		effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	notice.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	notice.position = get_viewport_rect().size * Vector2(0.5,1) - Vector2(308,108)
	notice.size = Vector2(616,72)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.add_theme_stylebox_override("normal",UI.frame(UI.HUD_SURFACE,UI.EDGE,6))
	notice.hide()
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	film.hide()
	var camera: Camera2D = $Joshua/Camera2D
	camera.top_level = true
	camera.position_smoothing_enabled = false
	camera.position = Vector2(520,270)
	get_viewport().size_changed.connect(resize)
	resize()
	player.position = HOME - Vector2(0,36)
	player.restore_lantern(state.lit)
	if room == 11:
		player.walk_speed *= 0.6
		player.run_speed *= 0.6
	lock(true)
	points = POINTS[room].duplicate()
	if room < 11:
		points["Дальше"] = NEXT
	if room in [1,2,4,5,8,9]:
		points["Перевязка"] = Vector2(216,391)
	if room in [8,9]:
		points["Патроны"] = Vector2(296,183)
	if room == 5 and state.has("collapse"):
		player.position = Vector2(782,239)
	if room in [6,7,11]:
		var id := str(points.keys()[0])
		if room == 11:
			id = "Лили"
			var keeper := preload("res://story/characters/silas.gd").new()
			keeper.name = "Silas"
			keeper.position = points["Сайлас"]
			add_child(keeper)
			actors["Сайлас"] = keeper
			var croft := preload("res://story/characters/croft.gd").new()
			croft.name = "Croft"
			croft.position = Vector2(380,225)
			add_child(croft)
			croft.opening = not state.has("intro11")
			croft.follow(dialogue)
			actors["Крофт"] = croft
		actor(id,points[id])
	if room == 11:
		for foot in art.GUARDS:
			add_cultist(foot)
	if room == 9:
		for key in points:
			if key.begins_with("Фонарь"):
				add_cultist(points[key],key)
		actor("Эрни",Vector2(149,352))
	if room == 3 and not state.has("Кольцо"):
		actor("Марина",Vector2(512,339))
	if room == 12 and state.ending == "A" and state.has("Дверь"):
		actor("Лили",Vector2(632,204))
	var grade := CanvasModulate.new()
	grade.color = Color("b7c3d3") if room != 12 else Color("ddd3c6")
	add_child(grade)
	for pos in [HOME,Vector2(508,243),NEXT]:
		var lamp := PointLight2D.new()
		lamp.texture = Glow
		lamp.texture_scale = 405.0 / Glow.get_width()
		lamp.position = pos
		lamp.color = Color("ffb269") if pos == HOME else Color("77b4bd")
		lamp.energy = 0.34
		add_child(lamp)
	add_child(hum)
	if room < 11:
		hum.bus = &"World"
		hum.stream = Sound.HUM
		hum.volume_db = -64
		hum.finished.connect(hum.play)
		hum.play()
	add_child(ambience)
	ambience.bus = &"World"
	ambience.stream = Sound.CAVE if room <= 5 else (Sound.TIDE if room < 12 else Sound.BREATH)
	ambience.volume_db = -19 if room < 12 else -34
	ambience.finished.connect(ambience.play)
	ambience.play()
	if not manual.is_empty():
		Manual.place(player,manual)
	if room == 1 and not state.has("intro1"):
		await story.recap()
	else:
		await overlay.fade_to(0,0.55)
	if not state.has("intro"+str(room)):
		await story.intro()
		state["intro"+str(room)] = true
		save()
	if room == 11 and state.has("ending"):
		await story.ending()
		return
	lock(false)
	combat.spawn()

func resize():
	var screen := get_viewport_rect().size
	$Joshua/Camera2D.zoom = Vector2.ONE * minf(screen.x/1040,screen.y/540)
	notice.position = screen * Vector2(0.5,1) - Vector2(308,108)

func add_cultist(foot:Vector2, lamp_key := ""):
	var member := preload("res://story/characters/order.gd").new()
	add_child(member)
	member.setup(self,foot,lamp_key)
	cultists[str(foot) if lamp_key.is_empty() else lamp_key] = member

func actor(id:String,pos:Vector2):
	var npc = ACTORS[id].instantiate()
	npc.position = pos
	npc.scale = Vector2.ONE * 0.76
	add_child(npc)
	if npc is AnimatedSprite2D:
		npc.offset.y = -48
		npc.get_node("Ember").hide()
	else:
		npc.collision_layer = 0
		npc.collision_mask = 0
		if id == "Лили" and room == 11:
			var material := ShaderMaterial.new()
			material.shader = preload("res://story/vessel/crimson_coat.gdshader")
			npc.sprite.material = material
	actors[id] = npc

func feet() -> Vector2:
	return player.position + Vector2(0,36)

func constrain():
	var p := feet().clamp(Vector2(96,132 if room==12 else 163),Vector2(948,438))
	if room==11:
		var margin := maxf(0,absf(p.y-263)-28)*0.95
		p.x = clampf(p.x,91+margin,949-margin)
	if room==12:
		p = p.clamp(Vector2(173,132),Vector2(867,438))
	for obstacle:Rect2 in art.obstacles:
		var bounds := obstacle.grow(9)
		if bounds.has_point(p):
			var candidates := [Vector2(bounds.position.x,p.y),Vector2(bounds.end.x,p.y),
				Vector2(p.x,bounds.position.y),Vector2(p.x,bounds.end.y)]
			var center := p
			candidates.sort_custom(func(a,b): return center.distance_squared_to(a)<center.distance_squared_to(b))
			p = candidates[0]
	if room==10 and not state.has("gate"):
		p.x = minf(p.x,778)
	if room==8 and p.x>490 and p.x<599:
		p.y = clampf(p.y,259,290)
	if room == 8 and p.x > 490 and not state.has("Обрыв"):
		p.x = 490
	for key in points:
		if key in ["Дальше","Вода","Обрыв","Патроны","Перевязка","Кольцо","Лестница"] or key.begins_with("Фонарь") and state.has(key):
			continue
		var offset: Vector2 = p - points[key]
		if offset.length() < 30:
			p = points[key] + (offset.normalized() if offset.length() > 0 else Vector2.DOWN)*30
	player.position = p - Vector2(0,36)

func lock(value:bool):
	if value and hum.is_inside_tree():
		hum.volume_db = -64
	busy = value
	player.set_controls_enabled(not value)
	cue.hide()
	overlay.hint.visible = not value
	meter.visible = not value and room < 12
	vitality.visible = not value and room < 12
	notice.hide()
	combat.charge = -1

func save():
	state.lit = player.lantern_fade > 0.5
	if Save.save_checkpoint(stage,attitude,sanity,flask_drank,state) != OK:
		push_warning("Ошибка записи контрольной точки главы III")

func restart(next:int):
	lock(true)
	await overlay.fade_to(1,0.65)
	if next != room:
		state.room = next
		state.wave = 0
		state.entry = sanity
		if next == 6:
			sanity = 40
		elif next == 10:
			sanity = 25
		state.dead = {}
		state.erase("collapse")
	save()
	get_tree().root.set_meta(Save.CHAPTER_ARRIVAL_META,{"stage":stage,"vessel":state,"sanity":sanity,
		"ernie_first_call_attitude":attitude,"flask_drank":flask_drank})
	get_tree().reload_current_scene()

func respawn():
	combat.hit = 0
	Sound.play(self,Sound.CUT,-11)
	state.hp = 100
	state.med = maxi(1,state.med)
	if room >= 8 and state.ammo+state.spare < 6:
		state.ammo = 6
		state.spare = 0
	sanity = maxi(35,state.entry-10) if room in [2,5] else maxi(30,state.entry-10) if room in [8,9] else maxi(35,state.entry)
	await restart(room)

func flash(s:String,seconds:=3.0):
	notice.text = s
	notice_time = seconds
	notice.show()

func adjust(n:int):
	sanity = clampi(sanity+n,10 if combat.active() else 0,100)
	meter.display_sanity(sanity)

func _physics_process(dt):
	if busy:
		if choosing:
			decide(dt)
		return
	if room < 12:
		distortion.set_shader_parameter("motion_scale",get_node("/root/Presentation").motion)
		distortion.set_shader_parameter("strain",clampf((62.0-sanity)/116.0,0,0.5))
	constrain()
	elapsed += dt
	notice_time -= dt
	notice.visible = notice_time > 0
	if room <= 5 and room != 4 and player.lantern_fade < 0.5 and not (room==3 and state.has("Кольцо") and sanity>33):
		dark += dt
		if dark >= 1.5:
			dark = 0
			adjust(-1)
	if room == 3 and state.has("Кольцо") and not state.has("Печать") and sanity > 33 and feet().distance_to(points["Печать"])<145:
		scene_time += dt
		if scene_time >= 20 or player.lantern_fade < 0.5:
			dark += dt*5
			if dark >= 1.5:
				dark = 0
				adjust(-mini(sanity-33,2))
	if room == 5 and state.has("collapse") and not state.has("Лестница"):
		scene_time += dt
		if scene_time >= 12:
			state.hp = 0
		else:
			flash("Обвал! К лестнице   ·   %d" % ceili(12-scene_time),0.5)
	if state.hp <= 0 or sanity <= 0:
		respawn()
		return
	if room<11:
		var distance := 340.0
		if room==3 and not state.has("Печать"):
			distance = feet().distance_to(points["Печать"])
		for enemy in combat.foes:
			distance = minf(distance,feet().distance_to(enemy.body.position))
		hum.volume_db = lerpf(-21,-64,clampf(distance/340.0,0,1))
	combat.tick(dt)
	if busy:
		return
	target = ""
	var best := 84.0
	for key in points:
		if not story.available(key):
			continue
		var dist := feet().distance_to(points[key])
		if dist < best:
			best = dist
			target = key
	cue.visible = target != ""
	if cue.visible:
		cue.configure(Rect2(points[target]-Vector2(24,49),Vector2(48,55)),4,false,"E  ·  "+target)
	overlay.hint.text = ROOMS[room]+"\n"+story.goal()
	meter.display_sanity(sanity)
	vitality.queue_redraw()

func _unhandled_input(event):
	if busy:
		return
	if event is InputEventKey and event.echo:
		return
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_E and target != "":
		get_viewport().set_input_as_handled()
		interact(target)
	elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_G and state.has("Хелен"):
		lock(true)
		await story.drawing()
		lock(false)
	else:
		combat.input(event)

func interact(id:String):
	lock(true)
	await story.use(id)
	if cultists.has(id):
		cultists[id].extinguish()
	if id != "Дальше" and not choosing and not state.has("finished"):
		save()
		lock(false)
		combat.spawn()

func decide(dt):
	var a := Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	var b := Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	var next_side := 0 if a == b else (-1 if a else 1)
	if side != next_side:
		hold = 0
	side = next_side
	hold = hold + dt if side else 0.0
	film.queue_redraw()
	if hold >= 3:
		choosing = false
		state.ending = "A" if side < 0 else "B"
		story.ending()
