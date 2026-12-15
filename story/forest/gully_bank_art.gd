extends Node2D

const FLOOR = preload("res://story/forest/bank_floor.png")
const WATER = preload("res://story/forest/bank_water.gdshader")
const Ground = preload("res://story/forest/forest_floor.gd")
const STONES := [
	Rect2(794, -78, 112, 53), Rect2(514, -43, 100, 43), Rect2(366, 75, 77, 27),
	Rect2(108, -99, 80, 67), Rect2(-142, 5, 81, 58), Rect2(-390, -64, 105, 57),
	Rect2(-622, -96, 98, 68), Rect2(-900, 65, 74, 35),
]
const THRESHOLDS := [726.0, 263.0, -397.0]
const SPAWN := Vector2(967, 108)
const END := -1040.0

var surface := ShaderMaterial.new()
var elapsed := 0.0


func _ready() -> void:
	preload("res://story/forest/woodland_motion.gd").apply_wind(self, Ground.TREES[0], true)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = FLOOR
	floor_sprite.scale = Vector2(2384, 700) / FLOOR.get_size()
	surface.shader = WATER
	floor_sprite.material = surface
	floor_sprite.show_behind_parent = true
	add_child(floor_sprite)


func _process(delta: float) -> void:
	elapsed += delta
	surface.set_shader_parameter("seconds", elapsed)
	surface.set_shader_parameter("motion", Presentation.motion)


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 379
	Ground.scatter(self, rng, Rect2(-1080,-108,2070,276), true)
	var x := -1140.0
	while x < 1200:
		Ground.tree(self, Vector2(x, -114), rng.randi_range(115,184), rng.randi_range(0,4), rng.randf()>.5, Color("#98a2ae"))
		Ground.tuft(self, Vector2(x+35,-108), rng.randi_range(0,1), 1.45, false)
		x += rng.randi_range(97,176)
	for shore in [-1002,-917,-716,-451,-314,-116,26,267,491,742,865,970]:
		for i in 3:
			Ground.tuft(self,Vector2(shore+i*18,192+rng.randi_range(-6,6)),5,rng.randf_range(.84,1.8),i==1)
	for stone in STONES:
		_draw_rock(stone)
		Ground.tuft(self,stone.end - Vector2(5,2),1,1.15,true)
	_draw_crawlspace()
	_draw_slope()
	for p in [Vector2(732, 181), Vector2(711, 171), Vector2(-348, 174), Vector2(-760, 172)]:
		_draw_rock(Rect2(p, Vector2(22, 12)))


func _draw_rock(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position + Vector2(1, rect.size.y * .74), Vector2(rect.size.x, rect.size.y * .35)), Color("#0c162277"))
	var palette := [Color.TRANSPARENT, Color("#121624"), Color("#232a3d"), Color("#374159"),
		Color("#55627a"), Color("#8d9aae"), Color("#b9c8cc")]
	var pixels := [
		"     111111     ",
		"   1155664411   ",
		"  154444443331  ",
		" 14444434333331 ",
		" 14443334332221 ",
		"133333332222221 ",
		"1233222222222211",
		"112222222112211 ",
		"  11111111111   ",
	]
	var flip := posmod(int(rect.position.x), 3) == 1
	draw_set_transform(rect.position)
	for y in pixels.size():
		for x in 16:
			var value := int(pixels[y][15 - x if flip else x])
			if value == 0:
				continue
			var a := (rect.size * Vector2(x / 16.0, y / 9.0)).round()
			var b := (rect.size * Vector2((x + 1) / 16.0, (y + 1) / 9.0)).round()
			draw_rect(Rect2(a, b - a), palette[value])
	draw_set_transform(Vector2.ZERO)


func _draw_crawlspace() -> void:
	var p := SPAWN + Vector2(76, 18)
	_draw_rock(Rect2(p + Vector2(-31, -66), Vector2(94, 65)))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-3, 3), p + Vector2(16, -21), p + Vector2(47, -22),
		p + Vector2(58, 14), p + Vector2(8, 17)]), Color("#13121d"))
	draw_polyline(PackedVector2Array([p + Vector2(-7, 3), p + Vector2(14, -22), p + Vector2(43, -24)]), Color("#5b4a55"), 4)


func _draw_slope() -> void:
	for i in range(5):
		var x := END + 105.0 - i * 25.0
		draw_polyline(PackedVector2Array([Vector2(x + 14, 119), Vector2(x - 2, 77), Vector2(x + 9, 42)]), Color("#5d5659"), 4)
