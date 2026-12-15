extends RefCounted

# Static pixel clusters are batched with the floor, below furniture and clues.
static func scatter(canvas:CanvasItem, area:Rect2, kind:String, count:int):
	var rng := RandomNumberGenerator.new()
	rng.seed = count * 173 + int(area.size.x)
	for i in count:
		var p := (area.position+Vector2(rng.randf()*area.size.x,rng.randf()*area.size.y)).snapped(Vector2(2,2))
		if kind=="forest":
			for n in rng.randi_range(4,10):
				var leaf := p+Vector2(rng.randi_range(-8,8)*2,rng.randi_range(-5,5)*2)
				var tone:Color = [Color("764632"),Color("946332"),Color("52512e"),Color("374734")][rng.randi_range(0,3)]
				canvas.draw_rect(Rect2(leaf+Vector2(-2,2),Vector2(8,4)),Color("0a1117ad"))
				canvas.draw_rect(Rect2(leaf,Vector2(6,2)),tone)
				canvas.draw_rect(Rect2(leaf+Vector2(2,-2),Vector2(2,6)),tone.darkened(0.2))
		elif kind=="water":
			for n in 12:
				var v := p+Vector2(rng.randi_range(-16,16),rng.randi_range(-5,5)*2)
				canvas.draw_rect(Rect2(v,Vector2(rng.randi_range(3,26),2)),Color("8eb9cf39") if n%4==0 else Color("04162344"))
		elif kind=="room":
			canvas.draw_rect(Rect2(p,Vector2(rng.randi_range(2,13),2)),Color("11101c40") if i%3 else Color("cdc1a51c"))
			if i%21==0:
				canvas.draw_line(p,p+Vector2(9,5),Color("10121b66"),2)
				canvas.draw_line(p+Vector2(9,5),p+Vector2(6,11),Color("10121b66"),2)
		else:
			var width := rng.randi_range(10,40)
			for row in range(-7,8):
				var half: float = width-absi(row)*1.7+rng.randf_range(-5,9)
				if half<3: continue
				var start := p+Vector2(-half,row*2)
				canvas.draw_rect(Rect2(start,Vector2(half*2,2)),Color("0711206a"))
				if row>2 or rng.randf()<0.26:
					canvas.draw_rect(Rect2(start,Vector2(half*0.7,2)),Color("92aab940"))
				if row%4==0:
					canvas.draw_rect(Rect2(p+Vector2(-4,row*2),Vector2(half,2)),Color("7699b237"))

static func lamp(canvas:CanvasItem,origin:Vector2):
	var rng := RandomNumberGenerator.new()
	rng.seed=int(absf(origin.x)*31)
	for i in 140:
		var y:=rng.randi_range(0,64)
		var offset:=rng.randi_range(-9,9)*2
		var amber:=Color("eead58")
		amber.a = (1.0-y/80.0)*(0.55-absf(offset)*0.022)
		canvas.draw_rect(Rect2(origin+Vector2(offset,y*2),Vector2(rng.randi_range(2,17),2)),amber)
