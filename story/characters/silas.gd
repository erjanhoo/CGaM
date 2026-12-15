extends AnimatedSprite2D

const SHEETS = {
	"idle": [preload("res://assets/cast_c/silas/idle.png"), 4, 4],
	"walk": [preload("res://assets/cast_c/silas/walk.png"), 6, 8],
	"lift_hand": [preload("res://assets/cast_c/silas/lift_hand.png"), 3, 10],
	"sit_carve": [preload("res://assets/cast_c/silas/sit_carve.png"), 4, 10]
}
const DIRECTIONS = ["down","left","right","up"]
static var library: SpriteFrames

static func frames() -> SpriteFrames:
	if library:
		return library
	library = SpriteFrames.new()
	library.remove_animation("default")
	for action in SHEETS:
		var sheet: Array = SHEETS[action]
		for row in 4:
			var key := StringName(action+"_"+DIRECTIONS[row])
			library.add_animation(key)
			library.set_animation_speed(key,sheet[2])
			library.set_animation_loop(key,action!="lift_hand")
			for column in sheet[1]:
				var frame_texture := AtlasTexture.new()
				frame_texture.atlas = sheet[0]
				# Heads start 8 pixels above the declared row. Keep the sole at y=120.
				var top := maxi(0,row*128-8)
				frame_texture.region = Rect2(column*128,top,128,112 if row==0 else 120)
				if row==0:
					frame_texture.margin = Rect2(0,8,0,8)
				frame_texture.filter_clip = true
				library.add_frame(key,frame_texture)
	return library

func _ready():
	sprite_frames = frames()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = false
	offset = Vector2(-64,-120)
	scale = Vector2.ONE*0.69
	play("idle_left")
	animation_finished.connect(func(): play("idle_left"))

func approach(destination:Vector2, direction:String, duration:float):
	play("walk_"+direction)
	var step := create_tween()
	step.tween_property(self,"position",destination,duration)
	await step.finished
	play("idle_"+direction)
