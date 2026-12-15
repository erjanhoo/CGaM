extends Control
const UI = preload("res://menu/interface_style.gd")
var w

func _ready():
	position = UI.HUD_ORIGIN+Vector2(0,UI.SANITY_HEIGHT+UI.LANTERN_HEIGHT+UI.HUD_GAP*2)
	size = Vector2(UI.HUD_WIDTH,49)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw():
	UI.draw_hud_frame(self)
	for i in 5:
		var p := Vector2(11+37*i,9)
		draw_rect(Rect2(p,Vector2(33,9)),Color("39262b"))
		draw_rect(Rect2(p,Vector2(33*clampf((w.state.hp-20*i)/20.0,0,1),9)),Color("bd6561"))
	var text := "H  Бинт ×%d" % w.state.med
	if w.state.has("Эрни"):
		text += "    L  %d / %d" % [w.state.ammo,w.state.spare]
	draw_string(UI.FONT,Vector2(12,38),text,0,-1,15,UI.HUD_INK)
	var c = w.combat
	var fraction: float = 1-c.heal/2 if c.heal>0 else 1-c.reload_time/2 if c.reload_time>0 else clampf(c.charge/0.6,0,1)
	draw_rect(Rect2(1,46,202*fraction,2),UI.GOLD)
