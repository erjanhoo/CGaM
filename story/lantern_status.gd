extends Control

const Joshua = preload("res://joshua_2d.gd")
const UI = preload("res://menu/interface_style.gd")

@onready var player: Joshua = get_parent().get_parent()

var lit := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = Vector2(UI.HUD_WIDTH, UI.LANTERN_HEIGHT)
	hide()


func _process(_delta: float) -> void:
	var can_use_lantern := player.controls_enabled and player.is_visible_in_tree() and player.can_process()
	if can_use_lantern and not visible:
		position = UI.HUD_ORIGIN
		if get_tree().has_group(&"sanity_hud"):
			position.y += UI.SANITY_HEIGHT + UI.HUD_GAP
	visible = can_use_lantern
	# Brief scripted flicker does not change the selected lantern state.
	var next := player.lantern_light.enabled
	if next != lit:
		lit = next
		queue_redraw()


func _draw() -> void:
	UI.draw_hud_frame(self)
	var tint := Color("#d9bf8e") if lit else UI.MUTED
	var key_box := Rect2(11, 6, 17, 15)
	draw_rect(key_box, Color("#25232b"))
	draw_rect(key_box, UI.EDGE, false, 1)
	draw_string(UI.FONT, Vector2(11, 18), "F", HORIZONTAL_ALIGNMENT_CENTER, 17, 13, UI.HUD_INK)
	draw_string(UI.FONT, Vector2(35, 18), "ФОНАРЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UI.HUD_INK)
	draw_rect(Rect2(136, 11, 5, 5), tint if lit else Color("#58505a"), lit)
	draw_string(UI.FONT, Vector2(146, 18), "ВКЛ" if lit else "ВЫКЛ", HORIZONTAL_ALIGNMENT_RIGHT, 47, 14, tint)
