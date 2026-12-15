extends Node2D

const GOLD = Color("e4bb78")
const INK = Color("0d111a")
const TEAL = Color("67aaa6")
const RED = Color("db403e")
var w
var t := 0.0
var basalt: ShaderMaterial
var floor_art := Node2D.new()
var obstacles := []
const GUARDS := [Vector2(277,201),Vector2(743,209),Vector2(793,371),Vector2(288,390)]
const CAST = preload("res://assets/teeth/cast.png")
const SHORE = preload("res://assets/teeth/altar.png")
const REGIONS = [Rect2(148,54,315,628),Rect2(640,16,355,666),Rect2(1196,39,324,643),Rect2(1790,167,188,516)]
var surf: ShaderMaterial

func column_base(i:int) -> Vector2:
	return (Vector2(520,284)+Vector2(331,184)*Vector2.from_angle(TAU*(i+0.22)/13)).round()

const Shared = preload("res://story/vessel/vessel_art.gd")
const Layout = preload("res://story/vessel/vessel_layout.gd")

func revisit():
	var locations := {6:w.Save.VESSEL_HYDRO,7:w.Save.VESSEL_PARK}
	if w.room in locations:
		var shared := Shared.new()
		shared.stage = locations[w.room]
		shared.map = Layout.MAPS[shared.stage]
		shared.local = {&"lamp":true}
		shared.scale = Vector2(980,510)/Vector2(shared.map.size)
		shared.position = Vector2(30,15)
		shared.z_index = -1
		add_child(shared)
		for block:Rect2 in shared.map.blocks:
			obstacles.append(Rect2(shared.position+block.position*shared.scale,block.size*shared.scale))
	elif w.room==12:
		var home := preload("res://joshua_room.gd").new()
		home.scale = Vector2.ONE*0.81
		home.position = Vector2(520,270)
		add_child(home)
		w.player.position = Vector2(505,313)
	elif w.room==4:
		obstacles = [Rect2(230,122,190,52),Rect2(424,350,164,46),Rect2(719,130,98,52)]
	elif w.room==1:
		obstacles = [Rect2(269,253,96,46)]
	elif w.room==11:
		for i in 13:
			obstacles.append(Rect2(column_base(i)-Vector2(14,7),Vector2(28,14)))
		obstacles.append(Rect2(480,253,79,41))
		for person in GUARDS+[Vector2(380,225)]:
			obstacles.append(Rect2(person-Vector2(12,7),Vector2(24,14)))

func _ready():
	z_index = -5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(floor_art)
	floor_art.z_index = -1
	floor_art.draw.connect(ground)
	if w.room in [1,2,3,5,8,9,10,11]:
		var back := ColorRect.new()
		back.position = Vector2(-2500,-1400)
		back.size = Vector2(6000,3400)
		back.color = Color("060a10")
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.z_index = -2
		floor_art.add_child(back)
		if w.room==11:
			var shore := Sprite2D.new()
			shore.texture = SHORE
			shore.centered = false
			shore.scale = Vector2(1040,540)/SHORE.get_size()
			shore.z_index = -1
			surf = ShaderMaterial.new()
			surf.shader = preload("res://story/teeth/surf.gdshader")
			shore.material = surf
			floor_art.add_child(shore)
	if w.room in [1,2,3,5,8,9,10]:
		var surface := ColorRect.new()
		basalt = ShaderMaterial.new()
		basalt.shader = preload("res://story/teeth/basalt.gdshader")
		basalt.set_shader_parameter("room",w.room)
		surface.material = basalt
		surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
		surface.size = Vector2(1040,540)
		surface.z_index = -1
		floor_art.add_child(surface)
	var effects := Node2D.new()
	effects.z_index = 4
	effects.draw.connect(foreground.bind(effects))
	add_child(effects)
	effects.z_as_relative = false
	effects.add_to_group("teeth_fx")

var tide_time := 0.0

func _process(dt):
	t += dt
	if basalt or surf:
		tide_time += dt * get_node("/root/Presentation").motion
		(surf if surf else basalt).set_shader_parameter("clock",floorf(tide_time*12)/12.0)
	queue_redraw()
	get_child(1).queue_redraw()

func ground():
	var f = floor_art
	var r: int = w.room
	if r in [6,7,12]:
		f.draw_rect(Rect2(-2500,-1400,6000,3400),INK)
		return
	var rand := RandomNumberGenerator.new()
	rand.seed = r*732
	if not basalt and not surf:
		var inside := r in [4,6,7,12]
		var dry := r in [4,12]
		var base := Color("43363a") if dry else Color("293240") if inside else Color("27363d") if r<8 else Color("31313d")
		f.draw_rect(Rect2(-2400,-1200,5840,2960),INK)
		for y in 133:
			var tide := Color("2d4956") if r>=8 else Color("16333e")
			f.draw_rect(Rect2(0,4*y,1040,4),tide.lerp(INK,absf(70-y)/72.0))
		for i in 1300:
			f.draw_rect(Rect2(rand.randi_range(0,1030),rand.randi_range(0,540),rand.randi_range(3,38),2),Color("74aaaa17"))
		for col in 47:
			var x := 50+col*20
			var top := 118+rand.randi_range(-6,6)*3 if not inside else 118
			var bottom := 454+rand.randi_range(0,6)*4 if not inside else 462
			if r == 8 and x in range(510,590):
				top = 251
				bottom = 294
			f.draw_rect(Rect2(x,top-8,20,bottom-top+20),Color("779998"))
			f.draw_rect(Rect2(x,top-4,20,bottom-top+27),INK)
			f.draw_rect(Rect2(x,top,20,bottom-top),base)
			if r<=5 or inside:
				var h := rand.randi_range(32,108) if not inside else 86
				f.draw_rect(Rect2(x,top-h,20,h),Color("141b24").lightened(rand.randf_range(0,0.08)))
				f.draw_rect(Rect2(x,top-h,17,4),Color("4c6062"))
				for k in 6:
					f.draw_rect(Rect2(x+rand.randi_range(0,14),top-h+3,3,rand.randi_range(8,h)),Color("0a111b66"))
		for i in 3400:
			var p := Vector2(rand.randi_range(52,960),rand.randi_range(137,455))
			if r == 8 and absf(p.x-550) < 42:
				continue
			f.draw_rect(Rect2(p,Vector2(rand.randi_range(2,24),rand.randi_range(1,4))),Color("83969922") if i%3 else Color("07121952"))
		if inside:
			for i in 12:
				f.draw_line(Vector2(51,129+i*28),Vector2(989,129+i*28),Color("110e1c85"),2)
				for j in 8:
					var a := Vector2(81+j*114+i%2*48,129+i*28)
					f.draw_line(a,a+Vector2(0,28),Color("110e1c85"),2)
			for x in [161,441,811]:
				f.draw_rect(Rect2(x,47,105,63),INK)
				for n in 3:
					f.draw_rect(Rect2(x+5+n*33,52,29,51),Color("415361") if r!=6 else Color("75483b"))
	if r==8:
		for i in 12:
			f.draw_rect(Rect2(114+i*30,142,4,308),Color("10182785"))
		for y in [256,272,288]:
			f.draw_rect(Rect2(482,y,133,11),Color("81644d"))
			f.draw_rect(Rect2(482,y,133,2),Color("b59a6e"))
			for i in 11:
				f.draw_rect(Rect2(rand.randi_range(488,586),y+rand.randi_range(2,9),rand.randi_range(4,21),1),Color("372225a8"))
			for x in [492,604]:
				f.draw_rect(Rect2(x,y+4,4,4),INK)
	if r==3:
		for i in 71:
			var p := Vector2(421,187)+Vector2(182,107)*Vector2.from_angle(PI+i*PI/70)
			f.draw_rect(Rect2(p,Vector2(12,22)),Color("15212a"))
			var q := p+Vector2(0,rand.randi_range(14,54))
			f.draw_line(p,q,Color("7b7466"),1)
			f.draw_arc(q,4,0,TAU,9,GOLD.darkened(rand.randf()*0.6),2)
	if r==9:
		for x in [266,523,800]:
			for y in [151,483]:
				pillar(Vector2(x,y))
	if r==10:
		for key in w.story.SOCKETS:
			pillar(w.points[key])
	if r==11:
		for i in 13:
			pillar(column_base(i))

func box(x,y,a,b,c):
	draw_rect(Rect2(roundf(x),roundf(y),a,b),c)

# Draw the facets once. Water and light are animated separately.
func stamp(canvas:Node2D,id:int,at:Vector2,height:float,tint:=Color.WHITE):
	var region:Rect2 = REGIONS[id]
	var width := roundf(height*region.size.x/region.size.y)
	var dst := Rect2((at-Vector2(width/2,height)).round(),Vector2(width,height))
	canvas.draw_texture_rect_region(CAST,Rect2(at-Vector2(width/2,1),Vector2(width,-height*0.54)),region,Color("8097b431"))
	canvas.draw_rect(Rect2(at-Vector2(width*0.43,3),Vector2(width*0.86,5)),Color("080d18a0"))
	canvas.draw_texture_rect_region(CAST,dst,region,tint)

func pillar(p:Vector2):
	var height := 79+int(absf(p.x+p.y))%16
	stamp(floor_art,3,p,height)
	if w.room==10:
		floor_art.draw_arc(p-Vector2(0,51),8,0,TAU,9,GOLD,2)

func glow(p:Vector2,color:Color,radius:float):
	for j in 9:
		draw_circle(p,radius*(1-j/10.0),Color(color,0.042))

func _draw():
	var r = w.room
	if r==1:
		for i in 12:
			box(252+i*3,249+i*5,128-i*6,6,Color("6f4939") if i%2 else Color("443533"))
		box(266,253,100,21,INK)
		for x in [278,310,342]:
			box(x,250,8,27,Color("946d4d"))
		if not w.state.has("Лодка"):
			draw_line(Vector2(276,271),Vector2(353,247),GOLD,4)
	if r==2:
		for i in 5:
			var x := 294+i*100
			box(x,61,92,104,INK)
			box(x+4,65,84,95,Color("455056"))
			draw_circle(Vector2(x+43,92),15,GOLD)
			if i:
				draw_circle(Vector2(x+43+i*3-12,92),15,Color("455056"))
			box(x+11,133+i*4,68,2,TEAL)
			if i==4:
				draw_polyline(PackedVector2Array([Vector2(x+34,61),Vector2(x+57,117),Vector2(x+26,165)]),INK,9)
	if r==4:
		box(230,106,190,76,Color("644337"))
		for i in 8:
			box(244,113+i*8,135+i%3*11,2,GOLD)
		box(719,105,98,82,Color("815b41"))
		for i in 4:
			box(724+22*i,116+6*(i%3),19,33,Color("cab594"))
		box(424,350,164,46,Color("52352b"))
		box(483,345,44,31,GOLD)
		box(503,345,3,31,INK)
	if r==7:
		for y in [186,213]:
			glow(Vector2(502,y),GOLD,90)
	if r==5:
		for i in 23:
			var x := 470+sin(i*0.72)*22
			box(x,133+14*i,54,16,INK)
			box(x+5,133+14*i,38,2,TEAL)
		for y in [267,281,295,309]:
			box(425,y,149,11,Color("73503a"))
	if r==10 and not w.state.has("gate"):
		for i in 23:
			box(795+sin(t*3+i)*4,130+i*14,32,15,Color("86c6dca5"))
	if r==11:
		if w.story.available("Вода"):
			var pool:Vector2 = w.points["Вода"]
			for i in 3:
				var radius := fposmod(tide_time*11+i*9,27.0)
				draw_set_transform(pool,0,Vector2(1,0.36))
				draw_arc(Vector2.ZERO,radius,0,TAU,22,Color(TEAL,(27-radius)/36),1.5)
			draw_set_transform(Vector2.ZERO)
		box(590,301,34,5,Color("06091099"))
		box(363,221,34,5,Color("06091099"))
		for p in GUARDS:
			var lowered: bool = w.cultists[str(p)].kneeling
			glow(p+Vector2(20,-57 if lowered else -69),RED,29+sin(t*3+p.x)*2)
		glow(w.points["Лили"]-Vector2(0,29),RED,48)
	if r==12:
		box(603,60,58,88,INK)
		if not w.state.has("Дверь"):
			box(607,64,50,83,Color("6f4936"))
			box(613,71,39,36,Color("523629"))
			box(646,112,6,5,GOLD)
	for key in w.points:
		var p: Vector2 = w.points[key]
		if key in w.story.SOCKETS:
			if w.state.has(key):
				glow(p-Vector2(0,51),RED,45)
				continue
		if not w.story.available(key):
			continue
		if key.begins_with("Фонарь"):
			glow(p-Vector2(0,69),RED,63)
		if key in ["Перевязка","Патроны"]:
			box(p.x-15,p.y-19,30,19,Color("846344"))
			box(p.x-7,p.y-12,14,4,GOLD)
			if key=="Перевязка":
				box(p.x-2,p.y-17,4,14,GOLD)
		if key=="Кольцо":
			draw_arc(p,9,0,TAU,12,GOLD,3)
		if key=="Печать" and w.sanity<=33:
			for i in 48:
				draw_circle(p+Vector2.from_angle(i*0.3)*i*0.6,3,TEAL)
		if key=="Лестница":
			for i in 9:
				box(p.x-18,p.y-i*14,36,5,GOLD)
		if key=="Дальше":
			glow(p,GOLD,38)
			draw_polyline(PackedVector2Array([p-Vector2(10,13),p+Vector2(4,0),p+Vector2(-10,13)]),GOLD,4)
		else:
			var q := p-Vector2(0,89+sin(3*t)*4)
			draw_colored_polygon(PackedVector2Array([q+Vector2(-5,0),q+Vector2(5,0),q+Vector2(0,6)]),GOLD)
	var combat = w.combat
	if combat.fall>0:
		draw_circle(combat.rock,33,Color("0a081bc9"))
		draw_arc(combat.rock,33,0,TAU*combat.fall,32,RED,3)

func foreground(f:Node2D):
	var c = w.combat
	for e in c.foes:
		var q: Vector2 = e.body.position
		if e.role=="Багор":
			f.draw_line(q+Vector2(14,-6),q+Vector2(26,-70),GOLD,3)
			f.draw_arc(q+Vector2(22,-70),5,PI,TAU,9,Color("bdc1be"),3)
		elif e.role=="Громила":
			for j in 9:
				f.draw_arc(q+Vector2(23+j*2,-51+j*6),5,0,TAU,8,Color("696761"),2)
		elif e.role=="Дана":
			f.draw_line(q-Vector2(10,49),q+Vector2(10,-22),INK,4)
			f.draw_rect(Rect2(q+Vector2(3,-26),Vector2(14,8)),INK)
		if e.plea > 0:
			f.draw_arc(q-Vector2(0,84),10,-PI/2,-PI/2+TAU*e.plea/2.5,32,TEAL,3)
		elif e.wind > 0:
			f.draw_arc(q,99 if e.role=="Багор" else 77 if e.role=="Громила" else 54,0,TAU,40,RED,3)
			f.draw_line(q-Vector2(13,33),q-Vector2(25,85),GOLD,5)
		if e.role in w.combat.PLEAS:
			f.draw_rect(Rect2(q-Vector2(12,40),Vector2(24,5)),GOLD)
	if w.room < 10 and w.state.has("Лодка") and not w.busy:
		var hand: Vector2 = w.feet()+Vector2(15,-30)
		var tip := hand+Vector2(13,-30-16*minf(1,maxf(c.charge,0)*1.7))
		f.draw_line(hand+Vector2(-8,22),tip,Color("8b694b"),3)
		f.draw_arc(tip-Vector2(4,0),5,PI,TAU,9,Color("bbc2c6"),3)
	if c.swing > 0:
		f.draw_arc(w.feet()-Vector2(0,29),63,c.aim.angle()-1,c.aim.angle()+1,12,GOLD,4)
	if w.room in [7,8,9,10,11]:
		for i in 220:
			var y := fposmod(i*123.7+t*(480+i%61*6),540)
			var x := fposmod(i*249.2-y*0.34,1040)
			f.draw_line(Vector2(x,y),Vector2(x-4,y+13),Color("a9cfe835"),1)
	elif w.room==6:
		for i in 90:
			f.draw_rect(Rect2(75+fposmod(i*110.4+t*18,870),178+fposmod(i*78.2,266),24,2),Color("7cb9b86a"))
		for row in 10:
			f.draw_rect(Rect2(534+sin(t*2+row)*3,252+row*3,41,3),Color("285667bb") if row%4 else Color("64929aa3"))
	var intensity: float = get_node("/root/Presentation").motion
	if c.bolt>0:
		f.draw_rect(Rect2(0,0,1040,540),Color(Color.WHITE,c.bolt*intensity))
	if c.hit > 0:
		f.draw_rect(Rect2(0,0,1040,540),Color(RED,c.hit*0.55))
