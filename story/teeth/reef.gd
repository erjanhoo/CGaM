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
const Coast = preload("res://story/coast_art.gd")
const SHORE = preload("res://assets/teeth/altar.png")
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
	if w.room in [8,9,10]:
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
	tide_time += dt * Presentation.motion
	if basalt or surf:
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
	if r <= 5:
		f.draw_rect(Rect2(-2200,-1200,5400,3200),Color("070c15"))
		if r == 4:
			Coast.ground(f,Coast.STUDY,Vector2(1040,540),119,Color(1.19,1.08,1.0))
			Coast.item(f,Coast.BOOK,Rect2(427,279,158,123))
		else:
			var tones := [Color.WHITE, Color("d9efff"),Color("bae0ee"),Color("e5dbff"),Color.WHITE,Color("a9c5ca")]
			Coast.ground(f,Coast.GROTTO,Vector2(1040,540),127,tones[r])
			for i in 8:
				var x := 32+posmod(149*i+61*r,941)
				var width := 59+posmod(37*i+43*r,60)
				var y := 147 if i%2==0 else 505
				Coast.item(f,Coast.ROCKS,Rect2(x-width/2,y-width*.58,width,width*.58),Color("8299ad"))
			if r == 1:
				Coast.item(f,Coast.BOAT,Rect2(244,224,143,82))
				Coast.item(f,Coast.NET,Rect2(235,267,48,35))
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

func pillar(p:Vector2):
	var variation := posmod(int(p.x*3+p.y),3)
	var id: int = [Coast.STONE, Coast.VEIN, Coast.SPIRAL][variation]
	var height := 81+variation*8
	var width := roundi(height*.57)
	var dst := Rect2(roundf(p.x-width*.5),p.y-height,width,height)
	Coast.item(floor_art,id,Rect2(dst.position.x,p.y-3,width,-height*.36),Color("7b99bc40"),false)
	Coast.item(floor_art,id,dst)
	if w.room==10:
		floor_art.draw_arc(p-Vector2(0,51),8,0,TAU,12,GOLD,2)


func glow(p:Vector2,color:Color,radius:float):
	for j in 9:
		draw_circle(p,radius*(1-j/10.0),Color(color,0.042))

func _draw():
	var r = w.room
	if r in [1,2,3,5]:
		# Stagger drips between ledges. Use the presentation motion setting.
		for i in 7:
			var x := 67+posmod(i*247+89*r,906)
			var span := 1.9+0.31*i
			var phase := fposmod(tide_time+3.71*i,span)
			var drop := Vector2(x,178+posmod(241*i+17*r,244))
			if phase < .48:
				var y := lerpf(84,drop.y,pow(phase/.48,2))
				box(x,y,2,5,Color("a3d9e38a"))
			elif phase < 1.08:
				draw_set_transform(drop,0,Vector2(1,.34))
				draw_arc(Vector2.ZERO,2+(phase-.48)*26,0,TAU,16,Color(TEAL,(1.08-phase)*.75),1.5)
				draw_set_transform(Vector2.ZERO)
	if r==1:
		if not w.state.has("Лодка"):
			draw_line(Vector2(276,271),Vector2(353,247),GOLD,4)
	if r==2:
		for i in 5:
			var x := 294+i*98
			Coast.item(self,Coast.TABLET+i,Rect2(x,71,94,94))
			draw_circle(Vector2(x+47,63),7,GOLD)
			if i:
				draw_circle(Vector2(x+47+(i-5)*2,63),7,Color("14212b"))
	if r==4:
		Coast.item(self,Coast.BOARD,Rect2(255,52,140,126))
		Coast.item(self,Coast.PHOTOS,Rect2(713,80,113,104))
		glow(Vector2(456,308),GOLD,67+sin(tide_time*3)*3)
	if r==7:
		for y in [186,213]:
			glow(Vector2(502,y),GOLD,90)
	if r==5:
		for i in 24:
			var x := 470+roundf(sin(i*.72)*22)
			box(x-5,126+14*i,63,19,Color("111923"))
			box(x+2,129+14*i,47,15,Color("060c15"))
			box(x+2,131+14*i,18+i%4*4,2,Color("1e343e"))
			if i%4==1:
				Coast.item(self,Coast.ROCKS,Rect2(x-29,106+14*i,42,28))
		for y in [267,281,295,309]:
			box(425,y,149,12,Color("624331"))
			box(425,y,149,2,Color("ac8056"))
			for j in 8:
				box(433+(j*41+y)%109,y+3+j%7,18,2,Color("34221c"))
			for x in [434,561]:
				box(x,y+4,4,4,INK)
	if r==10:
		basalt.set_shader_parameter("gate_closed", not w.state.has("gate"))
		for y in [142,455]:
			Coast.item(self,Coast.ROCKS,Rect2(764,y-38,95,53),Color("95b5d1"))
	if r==11:
		if w.story.available("Вода"):
			var pool:Vector2 = w.points["Вода"]
			for i in 3:
				var radius := fposmod(tide_time*11+i*9,27.0)
				draw_set_transform(pool,0,Vector2(1,0.36))
				draw_arc(Vector2.ZERO,radius,0,TAU,22,Color(TEAL,(27-radius)/36),1.5)
			draw_set_transform(Vector2.ZERO)
		for i in 13:
			var stone := column_base(i)
			var phase := tide_time*.83+i*2.7
			var shimmer := .15+.09*sin(phase)
			for j in 3:
				var wisp := 9+int(sin(phase+j)*5)
				box(stone.x-wisp,stone.y+5+j*6,wisp*2,2,Color(TEAL,shimmer))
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
		if key=="Перевязка":
			Coast.item(self,Coast.MEDKIT,Rect2(p-Vector2(19,32),Vector2(38,33)))
		elif key=="Патроны":
			Coast.item(self,Coast.CRATE,Rect2(p-Vector2(18,28),Vector2(36,30)))
			box(p.x-7,p.y-17,14,4,GOLD)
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
			var y := fposmod(i*123.7+tide_time*(480+i%61*6),540)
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
