extends RefCounted

const TREES := [
	preload("res://story/forest/woodland/tree_oak.png"),
	preload("res://story/forest/woodland/tree_lean.png"),
	preload("res://story/forest/woodland/tree_fir.png"),
	preload("res://story/forest/woodland/tree_bare.png"),
	preload("res://story/forest/woodland/tree_split.png"),
]
const BRUSH := [
	preload("res://story/forest/woodland/thicket.png"),
	preload("res://story/forest/woodland/fern.png"),
	preload("res://story/forest/woodland/caps.png"),
	preload("res://story/forest/woodland/twig.png"),
	preload("res://story/forest/woodland/grass.png"),
	preload("res://story/forest/woodland/rush.png"),
]
const LEAVES := [Color("#a1573b"), Color("#bb7846"), Color("#6c473b"), Color("#4e6961")]
# Centre and horizontal radius in map coordinates. Match the painted water.
const TRAIL_POOLS := [Vector3(242,300,53), Vector3(661,198,59), Vector3(462,551,56),
	Vector3(1136,238,67), Vector3(1287,609,43), Vector3(912,365,58), Vector3(1550,335,51),
	Vector3(2015,275,40), Vector3(2112,442,57), Vector3(687,503,34)]
const BANK_POOLS := [Vector3(-695,4,77), Vector3(196,87,48), Vector3(802,-22,64),
	Vector3(577,118,53), Vector3(-466,99,62), Vector3(-90,-52,38)]


static func in_pool(foot: Vector2, pools: Array) -> bool:
	for pool: Vector3 in pools:
		var uv := (foot - Vector2(pool.x, pool.y)) / Vector2(pool.z * .85, 15)
		if uv.length_squared() < 1:
			return true
	return false


static func tree(art: Node2D, base: Vector2, width: float, variant: int, flip: bool, tint: Color) -> void:
	var height := width * (1.22 if variant == 2 else 1.02)
	var origin := (base - Vector2(width * .5, height * .96)).round()
	art.draw_texture_rect(TREES[variant], Rect2(origin, Vector2(-width if flip else width, height)), false, tint)


static func tuft(art: Node2D, foot: Vector2, variant: int, scale: float, flip: bool) -> void:
	var sz := (Vector2(32, 20) * scale).round()
	art.draw_rect(Rect2(foot - sz * Vector2(.35,.1), Vector2(sz.x * .7, 4)), Color("#080d1c60"))
	art.draw_texture_rect(BRUSH[variant], Rect2((foot - sz * Vector2(.5,.92)).round(),
		Vector2(-sz.x if flip else sz.x, sz.y)), false)


static func scatter(art: Node2D, rng: RandomNumberGenerator, area: Rect2, bank := false) -> void:
	# Debris groups leave stretches of bare mud between them.
	for i in 46:
		var origin := area.position + area.size * Vector2(rng.randf(),rng.randf())
		if bank and origin.y > 164:
			continue
		for j in rng.randi_range(2, 7):
			var p := (origin + Vector2(rng.randf_range(-46,46),rng.randf_range(-17,17))).round()
			if j == 0:
				tuft(art, p, 3 if i % 4 == 0 else 4, rng.randf_range(.75,1.24), i % 2 == 0)
				continue
			var c: Color = LEAVES[rng.randi_range(0,3)]
			art.draw_rect(Rect2(p + Vector2(-1,1), Vector2(7,4)),Color("#120f1a99"))
			art.draw_rect(Rect2(p,Vector2(6,3)),c)
			art.draw_rect(Rect2(p + Vector2(3,-2),Vector2(4,3)),c.lightened(.08))
	for water: Vector3 in (BANK_POOLS if bank else TRAIL_POOLS):
		var center := Vector2(water.x,water.y)
		for j in range(-5,6):
			var w := floorf(water.z * sqrt(1.0-j*j*.038) * rng.randf_range(.69,1.08))
			var p := center + Vector2(-w + rng.randi_range(-5,5),j*3)
			art.draw_rect(Rect2(p - Vector2(3,0),Vector2(w*2+6,3)), Color("#1919289c"))
			art.draw_rect(Rect2(p,Vector2(w*2,3)), Color("#325070c1") if j<2 else Color("#456586aa"))
			if rng.randf() < .63:
				art.draw_rect(Rect2(p + Vector2(w*rng.randf_range(.3,1.4),0),Vector2(w*rng.randf_range(.1,.62),2)), Color("#91bac750"))
