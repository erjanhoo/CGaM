extends Node2D

const SHAPE = preload("res://assets/characters/shrouded_figure_frames.tres")
const CANOPY = preload("res://story/forest/canopy.gdshader")
const EDGES := {
	"HollowOak": [Vector2(-231,-216), Vector2(320,-225), Vector2(-502,-200)],
	"Dawn": [Vector2(-231,-216), Vector2(320,-225), Vector2(-502,-200)],
	"GullyTrail": [Vector2(330,209), Vector2(839,105), Vector2(1262,119), Vector2(1557,181), Vector2(2027,166)],
	"GullyBank": [Vector2(-884,-164), Vector2(-300,-164), Vector2(159,-164), Vector2(731,-164)],
}
var points: Array
var elapsed := 0.0
var cooldown := 14.0
var shadow := Sprite2D.new()
var fog: Tween


static func apply_wind(art: Node2D, texture: Texture2D, single_tree: bool) -> void:
	var wind := ShaderMaterial.new()
	wind.shader = CANOPY
	wind.set_shader_parameter("foliage_pixels", texture.get_size())
	wind.set_shader_parameter("single_tree", single_tree)
	art.material = wind
	var motion := func(): wind.set_shader_parameter("motion", Presentation.motion)
	motion.call()
	Presentation.updated.connect(motion)
	art.tree_exiting.connect(func(): Presentation.updated.disconnect(motion))


func _ready() -> void:
	points = EDGES.get(String(get_parent().name), [])
	z_index = -2
	shadow.texture = SHAPE.get_frame_texture(&"idle_down", 0)
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow.scale = Vector2.ONE * .76
	shadow.modulate = Color("#06081300")
	add_child(shadow)


func _process(delta: float) -> void:
	elapsed += delta * Presentation.motion
	queue_redraw()
	var scene = get_parent()
	if scene.busy or scene.sanity > 33 or Presentation.motion <= 0.0:
		if fog and fog.is_running():
			fog.kill()
			shadow.modulate.a = 0
		return
	cooldown -= delta
	if cooldown > 0:
		return
	var center := get_viewport().get_camera_2d().get_screen_center_position()
	var choices := points.filter(func(p: Vector2): return absf(p.x - center.x) < 470.0)
	if choices.is_empty():
		return
	cooldown = randf_range(26, 46)
	shadow.position = choices.pick_random()
	fog = create_tween().set_trans(Tween.TRANS_SINE)
	fog.tween_property(shadow, "modulate:a", .66, .65)
	fog.tween_interval(.6)
	fog.tween_property(shadow, "modulate:a", 0.0, .85)


func _draw() -> void:
	if Presentation.motion <= 0:
		return
	for p: Vector2 in points:
		for i in 8:
			var offset := Vector2(sin(p.x + i * 7.5) * 115.0, cos(i * 2.5) * 29.0)
			var sway := sin(elapsed * 1.65 + i + p.x) * 4
			var leaf := (p + offset + Vector2(sway, sway * .47)).snapped(Vector2(3, 3))
			draw_rect(Rect2(leaf, Vector2(8, 4)), Color("#51829450"))
			draw_rect(Rect2(leaf + Vector2(6, -3), Vector2(5, 3)), Color("#749d9940"))
