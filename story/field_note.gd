extends PanelContainer

const UI = preload("res://menu/interface_style.gd")
const PEN = preload("res://assets/fonts/Caveat.ttf")
const PAPER := Color("#dfcda9")
const INK := Color("#2b2931")
const RUST := Color("#853f32")
const PHOTOS := {
	&"whale": ["res://assets/replacements/car/sedan_wooden_whale.png", Rect2(228, 126, 84, 54)],
	&"wreck_wall": ["res://assets/replacements/wreck/wreck_spiral.png", Rect2()],
	&"wreck_prints": ["res://assets/replacements/wreck/wreck_prints.png", Rect2()],
	&"map": ["res://assets/replacements/props/backpack_map.png", Rect2()],
	&"briefing": ["res://story/forest/hollow_oak_floor.png", Rect2()],
	&"reconstruction": ["res://story/forest/trail_tail.png", Rect2()],
	&"dawn": ["res://story/forest/hollow_oak_floor.png", Rect2()],
}
const PERSONAL := [&"home", &"memory", &"marina"]
var number: int
var note_id: StringName


func setup(id: StringName, note: Array, index: int) -> VBoxContainer:
	note_id = id
	number = index
	var paper := UI.frame(PAPER, Color("#aa8753"), 15, 1)
	paper.content_margin_left = 48
	paper.content_margin_right = 22
	add_theme_stylebox_override("panel", paper)
	draw.connect(_ruling)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 23)
	add_child(row)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 5)
	row.add_child(column)
	var category := "ЗАПИСЬ"
	if id in PERSONAL:
		category = "ВОСПОМИНАНИЕ" if id != &"marina" else "ВИДЕНИЕ"
	elif id in [&"whale", &"map", &"scales", &"knot", &"wreck_wall", &"wreck_prints", &"sigil", &"tracks"]:
		category = "УЛИКА"
	var meta := UI.label("%02d   /   %s" % [index, category], 14, RUST)
	column.add_child(meta)
	var heading := UI.label(note[0], 21, INK)
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	var body := UI.label(note[1], 26, Color("#23334a"))
	body.add_theme_font_override("font", PEN)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(body)
	if PHOTOS.has(id):
		var print_area := Control.new()
		print_area.custom_minimum_size = Vector2(156, 115)
		print_area.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		print_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var photo: Texture2D = load(PHOTOS[id][0])
		print_area.draw.connect(_photo.bind(print_area, photo))
		row.add_child(print_area)
	return column


func _ruling() -> void:
	for y in range(88, int(size.y), 33):
		draw_line(Vector2(30, y), Vector2(size.x - 12, y), Color("#35567826"), 1)
	draw_line(Vector2(33, 0), Vector2(33, size.y), Color("#983b3855"), 1)
	for y in range(24, int(size.y) - 6, 46):
		draw_circle(Vector2(15, y), 5, Color("#594534"))
		draw_rect(Rect2(0, y - 2, 16, 5), Color("#382e2b"))
		draw_rect(Rect2(0, y - 2, 16, 2), Color("#ac9777"))


func _photo(area: Control, photo: Texture2D) -> void:
	area.draw_set_transform(Vector2(78, 57), .045 if number % 2 else -.042)
	area.draw_rect(Rect2(-69, -48, 148, 109), Color("#3e2a2259"))
	area.draw_rect(Rect2(-74, -54, 148, 109), Color("#f9efd7"))
	area.draw_rect(Rect2(-68, -48, 136, 90), Color("#20202c"))
	var region: Rect2 = PHOTOS[note_id][1]
	if not region.has_area():
		region = Rect2(Vector2.ZERO, photo.get_size())
	var ratio := 136.0 / 90.0
	var dims := Vector2(136, 90)
	if note_id in [&"briefing", &"dawn"]:
		region.position.x = (region.size.x - region.size.y * ratio) * .5
		region.size.x = region.size.y * ratio
	else:
		dims = region.size * minf(132.0 / region.size.x, 84.0 / region.size.y)
	var dest := Rect2(Vector2(0,-3) - dims / 2, dims)
	area.draw_texture_rect_region(photo, dest, region, Color("#ffe9ca"))
	area.draw_rect(Rect2(-28, -60, 56, 14), Color("#c3a572ac"))
