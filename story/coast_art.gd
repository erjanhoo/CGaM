extends RefCounted

enum { WARD, WORKS, GROTTO, STUDY, PARK, STREET, PIER, EBB }
enum { BED, DESK, CABINET, STAND, VAT, BATH, CRATE, SWITCH, STONE, SPIRAL, VEIN, ROCKS, BOAT, BOOK, LAMP, NET }
enum { BOARD = 16, PHOTOS, MOONS, MEDKIT, PORTRAIT, LEDGER, VALVE, FISH, BULB, TABLET }
const DANA = preload("res://assets/coast/dana.png")
const DANA_FRAMES = [Rect2i(110,110,324,556), Rect2i(587,98,456,557), Rect2i(1160,90,309,570), Rect2i(1664,94,432,564)]
const OBJECTS = preload("res://assets/coast/objects.png")
const INSCRIPTIONS = preload("res://assets/coast/inscriptions.png")
const WALLS = preload("res://assets/coast/interiors.png")
const OUTSIDE = preload("res://assets/coast/exteriors.png")
const ITEMS = preload("res://assets/coast/props.png")
const CUTS := [
	Rect2i(13,65,295,211), Rect2i(318,49,312,245), Rect2i(712,25,148,282), Rect2i(991,48,206,255),
	Rect2i(12,329,297,288), Rect2i(316,363,312,240), Rect2i(652,361,253,235), Rect2i(966,328,262,294),
	Rect2i(65,650,183,276), Rect2i(368,642,202,282), Rect2i(684,633,194,299), Rect2i(944,712,301,210),
	Rect2i(4,1018,306,163), Rect2i(315,961,313,267), Rect2i(705,970,155,260), Rect2i(939,989,310,233),
	Rect2i(50,58,368,350), Rect2i(445,59,363,343), Rect2i(824,113,393,231),
	Rect2i(60,478,350,308),Rect2i(504,425,243,403),Rect2i(817,464,416,350),
	Rect2i(75,837,308,385), Rect2i(423,889,401,320), Rect2i(906,837,221,379)
]
const SPLITS = [144,148,123,131,156,153,86,66]
static var props := {}
static var plates := {}

# Sample the source atlases once on a coarse logical grid. Retain the original
# layout coordinates for light pools, interactable bounds and actor feet.
static func ground(canvas: Node2D, id: int, size: Vector2, seam: float, tone := Color.WHITE) -> void:
	if not plates.has(id):
		var atlas: Texture2D = WALLS if id < PARK else OUTSIDE
		var image := atlas.get_image().get_region(Rect2i(4 + id % 2 * 887, 4 + (id / 2 % 2) * 444, 879, 435))
		image.resize(480, 240, Image.INTERPOLATE_BILINEAR)
		plates[id] = ImageTexture.create_from_image(image)
	var plate: Texture2D = plates[id]
	var top := roundf((SPLITS[id] - 4) * 240.0 / 435)
	var span := 480.0
	if size.x < 900:
		span = 352
	var x := (480 - span) / 2
	canvas.draw_texture_rect_region(plate, Rect2(0,0,size.x,seam),Rect2(x,0,span,top),tone)
	if id == PIER:
		canvas.draw_texture_rect_region(plate,Rect2(0,seam,size.x,439-seam),Rect2(0,top,480,152),tone)
		canvas.draw_texture_rect_region(plate,Rect2(0,439,size.x,size.y-439),Rect2(0,top+152,480,88-top),tone)
	else:
		canvas.draw_texture_rect_region(plate,Rect2(0,seam,size.x,size.y-seam),Rect2(x,top,span,240-top),tone)


static func item(canvas: Node2D, id: int, rect: Rect2, tint := Color.WHITE, shadow := true) -> void:
	if not props.has(id):
		var source: Texture2D = INSCRIPTIONS if id >= TABLET else OBJECTS if id >= BOARD else ITEMS
		var cell := id - TABLET
		var bounds: Rect2i = Rect2i(14+cell%3*512,16+cell/3*512,488,472) if cell >= 0 else CUTS[id]
		var image := source.get_image().get_region(bounds)
		var scale := 58.0 / maxi(image.get_width(), image.get_height())
		image.resize(roundi(image.get_width()*scale), roundi(image.get_height()*scale), Image.INTERPOLATE_LANCZOS)
		props[id] = ImageTexture.create_from_image(image)
	if shadow:
		var shade := Rect2(rect.position.x + rect.size.x*.08,rect.end.y-rect.size.y*.12,rect.size.x*.88,rect.size.y*.13)
		canvas.draw_rect(shade.grow(3), Color("05091451"))
		canvas.draw_rect(shade, Color("03081091"))
	canvas.draw_texture_rect(props[id], rect, false, tint)


static func dana(canvas: Node2D, feet: Vector2, frame: int) -> void:
	var key := &"dana_%d" % frame
	if not props.has(key):
		var image := DANA.get_image().get_region(DANA_FRAMES[frame])
		var height := 24 if frame == 0 else 31
		image.resize(roundi(height * float(image.get_width()) / image.get_height()), height, Image.INTERPOLATE_LANCZOS)
		props[key] = ImageTexture.create_from_image(image)
	var sprite: Texture2D = props[key]
	var size := sprite.get_size() * 2
	canvas.draw_rect(Rect2(feet - Vector2(14,4),Vector2(28,5)),Color("07081180"))
	canvas.draw_texture_rect(sprite,Rect2(feet - Vector2(size.x * .5,size.y),size),false,Color("d7d1d1"))
