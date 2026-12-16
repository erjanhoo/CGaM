extends "res://story/coast_film.gd"

var w


func _choice() -> void:
	draw_rect(Rect2(0,350,960,190),INK)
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
