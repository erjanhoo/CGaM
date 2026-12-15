extends Node2D

const SHEETS = {
	"idle": [preload("res://assets/cast_c/order/idle.png"), 4, 4],
	"plant": [preload("res://assets/cast_c/order/plant.png"), 3, 10],
	"bow": [preload("res://assets/cast_c/order/bow.png"), 3, 8],
	"walk": [preload("res://assets/cast_c/order/walk.png"), 6, 8],
	"kneel": [preload("res://assets/cast_c/order/kneel.png"), 3, 8]
}
const DIRECTIONS = ["down","left","right","up"]
static var library: SpriteFrames
var figure := AnimatedSprite2D.new()
var pole := Node2D.new()
var world
var key := ""
var released := false
var kneeling := false

static func frames() -> SpriteFrames:
	if library:
		return library
	library = SpriteFrames.new()
	library.remove_animation("default")
	for action in SHEETS:
		var sheet: Array = SHEETS[action]
		for row in 4:
			var clip := StringName(action+"_"+DIRECTIONS[row])
			library.add_animation(clip)
			library.set_animation_speed(clip,sheet[2])
			library.set_animation_loop(clip,action in ["idle","walk"])
			for column in sheet[1]:
				var tile := AtlasTexture.new()
				tile.atlas = sheet[0]
				tile.region = Rect2(column*128,row*128,128,128)
				tile.filter_clip = true
				library.add_frame(clip,tile)
	return library

func setup(scene, foot:Vector2, lamp_key:String):
	world = scene
	key = lamp_key
	position = foot
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(pole)
	pole.draw.connect(_draw_lamp)
	pole.hide()
	add_child(figure)
	figure.sprite_frames = frames()
	figure.offset = Vector2(0,-48)
	figure.scale = Vector2.ONE*0.86
	figure.play("idle_down")
	figure.frame = int(foot.x/7)%4
	if key.is_empty():
		set_process(false)
		return
	figure.position.x = -14
	if world.state.has(key) or world.state.has("placed_"+key):
		released = true
		figure.hide()
		pole.visible = not world.state.has(key)
		set_process(false)

func _draw_lamp():
	# Reuse the exposed top of the pole from the last planting frame.
	pole.draw_rect(Rect2(-2,-62,4,63),Color("160f10"))
	pole.draw_rect(Rect2(-1,-62,1,61),Color("9a6541"))
	pole.draw_texture_rect_region(SHEETS.plant[0],Rect2(-4,-80,16,20),Rect2(332,19,19,24))

func _process(_delta):
	if not released and not world.busy and position.distance_to(world.feet()) < 149:
		plant()

func plant():
	if released:
		return
	released = true
	set_process(false)
	world.state["placed_"+key] = true
	figure.play("plant_down")
	await figure.animation_finished
	pole.visible = not world.state.has(key)
	figure.position.x = -20
	figure.play("bow_down")
	await figure.animation_finished
	var north := position.y < 290
	figure.play("walk_up" if north else "walk_down")
	var retreat := create_tween().set_parallel()
	retreat.tween_property(figure,"position:y",-75.0 if north else 75.0,0.95)
	retreat.tween_property(figure,"modulate:a",0.0,0.35).set_delay(0.60)
	await retreat.finished
	figure.hide()

func extinguish():
	pole.hide()

func kneel():
	if not kneeling:
		kneeling = true
		figure.play("kneel_down")
