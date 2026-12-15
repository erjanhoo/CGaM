extends Control

const UI = preload("res://menu/interface_style.gd")
const GOLD = Color("f4c487")
const INK = Color("0d141e")
const RED = Color("dd433a")
const Croft = preload("res://story/characters/croft.gd")
const Keeper = preload("res://story/characters/silas.gd")
const Trees = preload("res://story/forest/tree_art.gd")
const Whale = preload("res://assets/replacements/car/sedan_wooden_whale.png")
const Girl = preload("res://characters/lilith/frames.tres")
const Mom = preload("res://characters/helen/frames.tres")
const Dad = preload("res://assets/characters/joshua_frames.tres")
const Chief = preload("res://assets/characters/ernie_frames.tres")
const Wife = preload("res://characters/marina/frames.tres")
var w
var red_child := Sprite2D.new()

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	red_child.texture = Girl.get_frame_texture("idle_down",0)
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://story/vessel/crimson_coat.gdshader")
	red_child.material = shader
	add_child(red_child)
	red_child.hide()

func cast_member(frames:SpriteFrames,x:float,y:float,zoom:float,facing:="idle_down",tone:=Color.WHITE):
	var tex := frames.get_frame_texture(facing,0)
	var pos := Vector2(x,y-49*zoom)
	draw_texture_rect(tex,Rect2(pos-tex.get_size()*zoom/2,tex.get_size()*zoom),false,tone)

func child(x:float,y:float,zoom:float):
	var factor := minf(size.x/960,size.y/540)
	red_child.position = (size-Vector2(960,540)*factor)*0.5+Vector2(x,y-49*zoom)*factor
	red_child.scale = Vector2.ONE*factor*zoom
	red_child.show()
var scene := ""
var age := 0.0

func show_scene(id:String):
	red_child.hide()
	scene = id
	age = 0
	show()
	queue_redraw()

func _process(dt):
	if visible:
		age += dt
		queue_redraw()

func caption(s:String,y:float,sz:int=24,c:=GOLD):
	draw_string(UI.FONT,Vector2(0,y),s,HORIZONTAL_ALIGNMENT_CENTER,960,sz,c)

func box(x,y,a,b,c):
	draw_rect(Rect2(roundf(x),roundf(y),a,b),c)

func person(x,y,h,color):
	draw_circle(Vector2(x,y-h*0.86),h*0.15,INK)
	box(x-h*0.13,y-h*0.75,h*0.26,h*0.75,INK)
	box(x-h*0.18,y-h*0.73,h*0.36,h*0.55,color)
	box(x-h*0.12,y-h*0.64,h*0.06,h*0.38,color.lightened(0.18))
	box(x-2,y-h*0.13,4,h*0.14,Color("596374"))

func giant():
	for i in 5:
		draw_circle(Vector2(484+sin(i*5+age*0.6)*96,178+sin(age+i)*27),109+cos(i+age)*20,INK)
	for i in 12:
		var p := Vector2(353+i*24,159)
		for j in 13:
			var q := p+Vector2((i-6)*2+sin(age+i+j*0.5)*6,13)
			draw_line(p,q,INK,30-j*2)
			p = q

func _draw():
	box(0,0,size.x,size.y,Color("070910"))
	var scale_factor := minf(size.x/960,size.y/540)
	draw_set_transform((size-Vector2(960,540)*scale_factor)*0.5,0,Vector2.ONE*scale_factor)
	if scene in ["title","end"]:
		caption("ГЛАВА   III" if scene=="title" else "КОНЕЦ",216,24)
		caption("З У Б Ы" if scene=="title" else "THE MADNESS",288,48)
		caption("Team ASTRA",351,19,UI.MUTED)
		return
	var paper := scene.begins_with("paper")
	var warm := scene in ["fair","whale","trees","plane"]
	var sky := Color("dca66d") if warm else Color("678797")
	if paper:
		sky = Color("bdab8b")
	for i in 60:
		box(0,i*5,960,5,INK.lerp(sky,pow(i/60.0,0.75)))
	box(0,300,960,150,sky.darkened(0.55))
	for i in 225:
		box(fposmod(i*337.7+age*(i%6+2),960),300+fposmod(i*i*1.37+i*77,137),14+i%35,2,Color(sky,0.28))
	if scene in ["radio","calendar","courtroom","newspaper","quiet_ward","reflection"]:
		montage()
		return
	if scene=="shadow":
		draw_circle(Vector2(480,555-age*18),285,Color("091722ba"))
		for i in 12:
			draw_arc(Vector2(480,310),75+i*26,0,PI,48,Color("79c6c751"),2)
	if scene in ["paperA","awake","cameo"]:
		giant()
	if scene in ["paperB","seal","dawn","visitor","choose","vista","water","surge","tentacle"]:
		var under := scene in ["paperB","seal","visitor","dawn"]
		if under:
			box(0,0,960,432,Color("173149a1"))
			draw_circle(Vector2(480,252),130,Color("92c7cd46"))
			var pressure := sin(PI*minf(age/3.0,1.0)) if scene=="seal" else 0.0
			draw_circle(Vector2(480,646-57*pressure),275,INK)
			draw_arc(Vector2(480,252),130-pressure*7,0,TAU,80,Color("b9dddb"),3)
		for i in 13:
			var p := Vector2(480,314)+Vector2(221,49)*Vector2.from_angle(TAU*i/13)
			var h := 92+i%3*21
			if scene in ["surge","tentacle"]:
				h = maxi(11,h-int(age*43))
			box(p.x-10,p.y-h,20,h,INK)
			box(p.x-13,p.y-h,26,5,GOLD if under else RED)
		child(480,315,1.48)
		if under:
			var carving := Keeper.frames().get_frame_texture("sit_carve_left",int(age*10)%4)
			draw_texture_rect(carving,Rect2(487,194,128,120),false,Color("bcd5df"))
			if scene=="seal":
				cast_member(Wife,306,324,1.5,"idle_down",Color("93bbcace"))
		if scene in ["seal","tentacle"]:
			# Hold the final pose instead of looping the dropped trumpet.
			var action := "recoil_left" if scene=="seal" else "welcome_left"
			var index := clampi(int((age-0.45)*10),0,2)
			var pose := Croft.frames().get_frame_texture(action,index)
			draw_texture_rect(pose,Rect2(722,222,120,112),false,Color("b2c4d9"))
		if scene=="visitor":
			person(127,322,65,INK)
		if scene=="surge":
			for j in 44:
				box(420+j*3,326-minf(age*198,310)+sin(j+age*14)*21,5,minf(age*198,310),INK)
		if scene=="tentacle":
			for j in 54:
				draw_circle(Vector2(410+sin(j*0.078+age*0.5)*83,350-j*5),56-j,INK)
	if scene in ["paperA","awake","escape","pier","fair","mother","trees","plane","oak","salt","three"]:
		box(0,350,960,100,INK)
		if scene in ["oak","trees"]:
			for i in 8:
				var p := Vector2(i*142+14,360)
				draw_line(p,p+Vector2(22,-386),INK,35)
				draw_line(p-Vector2(0,129),p-Vector2(85,267),INK,17)
			if scene=="oak":
				var rect := Rect2(Vector2(480,373)-Trees.OAK_ANCHOR*1.12,Trees.OAK.get_size()*1.12)
				for tex in [Trees.OAK,Trees.OAK_SIGIL,Trees.OAK_CANOPY]:
					draw_texture_rect(tex,rect,false)
		if scene=="plane":
			draw_polyline(PackedVector2Array([Vector2(521,131),Vector2(736,103),Vector2(659,91),Vector2(630,42),Vector2(625,114),Vector2(560,162)]),INK,10)
		if scene=="mother":
			cast_member(Mom,480,351,2.6)
		elif scene=="three":
			for i in 3:
				person(379+i*83,319,97,INK)
		elif scene!="oak":
			if scene not in ["pier","salt"]:
				cast_member(Dad,419,353,1.55,"idle_up" if scene in ["awake","paperA"] else "idle_right")
			if warm and not (scene=="fair" and age>3):
				cast_member(Girl,499,353,1.55,"idle_left")
			else:
				child(499,353,1.55)
			if scene=="salt":
				box(0,345,960,92,Color("d4d4c4"))
				box(520,331,52,14,Color("9d593d"))
				draw_colored_polygon(PackedVector2Array([Vector2(546,330),Vector2(546,291),Vector2(569,330)]),GOLD)
	if scene=="whale":
		box(0,253,960,178,Color("4c3331"))
		draw_texture_rect_region(Whale,Rect2(346,137,288,152),Rect2(232,134,72,38))
	if scene=="cave":
		for i in 16:
			draw_circle(Vector2(480,300)+Vector2(409,319)*Vector2.from_angle(PI+i*PI/15),113,INK)
	if scene=="awake":
		for i in 32:
			var x := i*36-70+age*4
			draw_texture_rect(Trees.BASES[2],Rect2(x,277,68,89),false,Color("222933"))
			draw_texture_rect(Trees.CANOPIES[2],Rect2(x,277,68,89),false,Color("222933"))
	if scene=="water":
		for i in 130:
			box(395+fposmod(i*49.2,170),100+fposmod(i*93.2+age*234,244),2,11,Color("a1daeb"))
	if paper:
		caption("Рисунок Хелен    ·    "+("I" if scene=="paperA" else "II"),57)
	if scene=="choose":
		box(0,350,960,190,INK)
		caption("Удерживайте выбранную клавишу",393,21)
		for i in [-1,1]:
			var p := Vector2(480+i*218,449)
			draw_arc(p,29,0,TAU,64,UI.EDGE,3)
			if w.side==i:
				draw_arc(p,29,-PI/2,-PI/2+TAU*w.hold/3,64,GOLD,4)
			draw_string(UI.FONT,p+Vector2(-19,9),"A" if i<0 else "D",HORIZONTAL_ALIGNMENT_CENTER,38,26,GOLD)
			draw_string(UI.FONT,p+Vector2(-208,63),"Забрать дочь домой" if i<0 else "Отпустить руку. Оставить замком",HORIZONTAL_ALIGNMENT_CENTER,416,21,UI.IVORY)
		if age>20:
			caption("Лили   ·   Не бойся, пап. Прилив подождёт.",83,21,UI.IVORY)

func montage():
	box(0,0,960,440,Color("242832"))
	for i in 14:
		box(0,40+i*22,960,2,Color("191f27"))
	box(0,309,960,140,Color("35282a"))
	match scene:
		"radio":
			box(338,166,284,155,INK)
			box(345,173,270,141,Color("765340"))
			for i in 21:
				box(359+i*7,190,4,104,INK)
			box(516,192,81,29,GOLD)
			box(559+sin(age*18),192,2,29,RED)
			for x in [538,580]:
				draw_circle(Vector2(x,271),16,INK)
			draw_line(Vector2(543,167),Vector2(640,59),GOLD,3)
		"courtroom":
			cast_member(Chief,480,352,2.7)
			box(349,243,262,152,Color("674834"))
			box(331,226,298,21,Color("af7857"))
			draw_line(Vector2(415,235),Vector2(443,188),INK,6)
			draw_circle(Vector2(444,185),8,INK)
		"quiet_ward":
			box(214,68,188,194,Color("857e70"))
			for j in 3:
				box(218+j*62,71,58,184,Color("c4cec9"))
			box(335,275,377,75,Color("adb4ac"))
			cast_member(Mom,521,354,2.45)
		"reflection":
			box(290,27,380,331,INK)
			box(302,35,355,255,Color("374654"))
			box(302,229,355,61,Color("101a25"))
			cast_member(Girl,478,339,3.4,"idle_down",Color("a4bccdcc"))
			if age>0.9 and age<1.04:
				for x in [461,495]:
					draw_circle(Vector2(x,186),7,INK)
		_:
			box(285,46,390,319,Color("cfbd97"))
			if scene=="calendar":
				caption("НОЯБРЬ",103,28,INK)
				caption("01    •    03:40",199,36,INK)
				draw_arc(Vector2(480,187),101,0,TAU,48,RED,3)
				caption("Навестить её",329,24,INK)
			else:
				caption("АМБРОУЗ",100,33,INK)
				box(304,118,352,5,INK)
				caption("Дело у дуба закрыто",162,26,INK)
				for i in 13:
					for j in 3:
						box(304+j*121,191+i*12,91+i*j%14,4,Color("796955"))
