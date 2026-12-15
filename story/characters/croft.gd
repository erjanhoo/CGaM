extends AnimatedSprite2D

const SHEETS = {
	"idle": preload("res://assets/cast_c/croft/idle.png"),
	"speak": preload("res://assets/cast_c/croft/speak.png"),
	"welcome": preload("res://assets/cast_c/croft/welcome.png"),
	"recoil": preload("res://assets/cast_c/croft/recoil.png")
}
const DIRECTIONS = ["down", "left", "right", "up"]
static var library: SpriteFrames

static func frames() -> SpriteFrames:
	if library:
		return library
	library = SpriteFrames.new()
	library.remove_animation("default")
	for action in SHEETS:
		var sheet: Texture2D = SHEETS[action]
		var idle: bool = action == "idle"
		for row in DIRECTIONS.size():
			var key := StringName(action + "_" + DIRECTIONS[row])
			library.add_animation(key)
			library.set_animation_speed(key, 4 if idle else 10)
			library.set_animation_loop(key, idle)
			for column in range(sheet.get_width() / 128):
				var tile := AtlasTexture.new()
				tile.atlas = sheet
				# The gesture sheets start 8 px early. Align all soles to y=120.
				var shift := 0 if idle or row == 0 else 8
				tile.region = Rect2(column*128, row*128-shift, 128, 113 if idle else 112+shift)
				tile.margin = Rect2(0, 8-shift, 0, 8-shift)
				tile.filter_clip = true
				library.add_frame(key, tile)
	return library

func _ready():
	sprite_frames = frames()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = false
	offset = Vector2(-64, -120)
	animation_changed.connect(_fit)
	play("idle_left")

func _fit():
	# Match the smaller idle artwork to the gesture sheets at about 79 px.
	scale = Vector2.ONE * (0.82 if animation.begins_with("idle") else 0.66)

func follow(dialogue):
	dialogue.line_started.connect(func():
		var line: Array = dialogue.lines[dialogue.line_index]
		if line[0] != "Крофт":
			rest()
		elif opening:
			opening = false
			play("welcome_left")
		else:
			play("speak_left"))
	dialogue.finished.connect(rest)

var opening := true

func rest():
	if animation != &"idle_left":
		play("idle_left")
