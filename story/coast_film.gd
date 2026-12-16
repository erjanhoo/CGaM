extends Control

const UI = preload("res://menu/interface_style.gd")
const GOLD := Color("f4c487")
const INK := Color("080e15")
const FLOOD = preload("res://assets/coast/flood.png")
const SEAL = preload("res://assets/coast/seal.png")
const MEMORY = preload("res://assets/coast/memory.png")
const CROSSING = preload("res://assets/coast/crossing.png")
const SHOTS := {
	"toys":[FLOOD,0], "surge":[FLOOD,1], "tentacle":[FLOOD,2],
	"escape":[FLOOD,3], "awake":[FLOOD,4], "radio":[FLOOD,5],
	"paperA":[FLOOD,6], "three":[FLOOD,7], "reflection":[FLOOD,8],
	"choose":[SEAL,0], "seal":[SEAL,1], "dawn":[SEAL,2],
	"visitor":[SEAL,3], "newspaper":[SEAL,4], "courtroom":[SEAL,5],
	"quiet_ward":[SEAL,6], "calendar":[SEAL,7], "paperB":[SEAL,8],
	"oak":[MEMORY,0], "pier":[MEMORY,1], "cave":[MEMORY,2],
	"vista":[MEMORY,3], "water":[MEMORY,4], "fair":[MEMORY,5],
	"whale":[MEMORY,6], "trees":[MEMORY,7], "plane":[MEMORY,8],
	"salt":[CROSSING,3], "mother":[SEAL,6], "cameo":[FLOOD,4],
}
const LIGHTS := {
	"radio": Vector2(403,234), "newspaper": Vector2(81,63), "salt": Vector2(221,305),
	"trees": Vector2(897,244), "whale": Vector2(731,80), "pier": Vector2(731,53),
	"oak": Vector2(95,297), "reflection": Vector2(505,306)
}
var scene := ""
var age := 0.0
var clock := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_scene(id: String) -> void:
	scene = id
	age = 0
	clock = 0
	show()
	queue_redraw()


func _process(delta: float) -> void:
	if visible:
		age += delta
		clock += delta * Presentation.motion
		queue_redraw()


static func frame(atlas: Texture2D, cell: int) -> Rect2:
	var count := 2 if atlas == CROSSING else 3
	var unit := atlas.get_size() / count
	return Rect2(Vector2(cell % count,cell / count)*unit,unit).grow(-5)


func caption(text: String, y: float, font_size := 24, color := GOLD) -> void:
	draw_string(UI.FONT,Vector2(0,y),text,HORIZONTAL_ALIGNMENT_CENTER,960,font_size,color)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size), INK)
	var factor := minf(size.x/960,size.y/540)
	draw_set_transform(((size-Vector2(960,540)*factor)*.5).round(),0,Vector2.ONE*factor)
	if scene in ["title","end"]:
		caption("ГЛАВА   III" if scene=="title" else "КОНЕЦ",216)
		caption("З У Б Ы" if scene=="title" else "THE MADNESS",288,48)
		caption("Team ASTRA",351,19,UI.MUTED)
		return
	if not SHOTS.has(scene):
		return
	var atlas: Texture2D = SHOTS[scene][0]
	var source := frame(atlas, SHOTS[scene][1])
	var h := 350 if scene == "choose" else 540
	if h < 540:
		source.position.y += source.size.y*.165
		source.size.y *= h/540.0
	if scene=="cameo":
		source.size *= .56
		source.position.x += 122
	draw_texture_rect_region(atlas,Rect2(0,0,960,h),source)
	var t := floorf(clock*18)/18
	if scene in ["oak","pier","water","vista","surge","escape","choose","awake","tentacle","three"]:
		_rain(t,h)
	if scene in ["surge","tentacle","vista","escape","awake","cameo"]:
		_spray(t)
	if scene in ["dawn","three","visitor","pier","cave"]:
		_reflections(t)
	if scene=="seal":
		_seal(t)
		draw_set_transform(((size-Vector2(960,540)*factor)*.5).round(),0,Vector2.ONE*factor)
	if LIGHTS.has(scene):
		var pulse := .65+.2*sin(t*8)+.15*sin(t*15)
		if scene=="reflection":
			pulse = 1.0-smoothstep(.7,1.8,t)
		var glow := Color("b13628") if scene=="oak" else GOLD
		for i in 14:
			draw_circle(LIGHTS[scene],(14-i)*8,Color(glow,.018*pulse))
	if scene=="calendar":
		caption("1 НОЯБРЯ",132,31,INK)
		caption("03:40",236,43,Color("753632"))
		draw_arc(Vector2(480,221),75,0,TAU,56,Color("983b30"),3)
		caption("Навестить её",325,26,INK)
	if scene in ["paperA","paperB"]:
		draw_rect(Rect2(314,14,332,39),Color("0c1019df"))
		caption("Рисунок Хелен    ·    "+("I" if scene=="paperA" else "II"),41,22)
	if scene=="choose":
		_choice()
	if age < .24:
		draw_rect(Rect2(0,0,960,540),Color(INK,.65*(1.0-smoothstep(0,.24,age))))


func _choice() -> void:
	pass


func _rain(t: float, height: int) -> void:
	for i in 130:
		var y := fposmod(i*77.13+t*(380+i*47%650),height-22)
		var x := fposmod(i*351.93-y*.27+t*9,960)
		var p := Vector2(x,y).floor()
		draw_line(p,p+Vector2(-3,8+i%11),Color("b7d6e132"),1+i%2)


func _spray(t: float) -> void:
	# Each droplet follows a short ballistic arc from the surf line.
	for i in 134:
		var u := fposmod(t+7.57*i,1.3+.12*(i%5))
		var x := fposmod(138.43*i+u*(i%9-4)*23,960)
		var y := 391+sin(i*3.45)*42-u*(90+i%16*23)+290*u*u
		if y<435 and u<1.24:
			draw_rect(Rect2(floorf(x),floorf(y),2+i%3,2),Color(.77,.92,1,.41*(1-u/1.24)))


func _reflections(t: float) -> void:
	var tint := GOLD if scene in ["dawn","pier"] else Color("90c8d7")
	for i in 62:
		var x := fposmod(63.27*i+6*sin(t+i),960)
		var y := 335+i*37%145
		if scene=="visitor" and x<444 or scene=="pier" and absf(x-480)<215:
			continue
		draw_rect(Rect2(floorf(x),y,4+i%17,2),Color(tint,.10+.09*sin(t*3+i)))


func _seal(t: float) -> void:
	for i in 62:
		var p := Vector2(229+fposmod(93.5*i+sin(i+t)*9,467),fposmod(i*73.1-t*(12+i%31),311))
		draw_rect(Rect2(p.round(),Vector2(2,3)),Color("ccfff97a"))
	for i in 3:
		var pulse := fposmod(t*.68+i*.33,1)
		draw_set_transform(Vector2(455,310),0,Vector2(1,.13))
		draw_arc(Vector2.ZERO,205+pulse*119,0,TAU,80,Color(.7,1,.9,.44*(1-pulse)),3)
	draw_set_transform(Vector2.ZERO)
