extends Button

signal completed

@export_range(0.25, 5.0, 0.05) var hold_seconds := 3.0
var elapsed := 0.0
var source: StringName = &""


func _ready() -> void:
	button_down.connect(start_hold.bind(&"mouse"))
	button_up.connect(release_hold.bind(&"mouse"))
	mouse_exited.connect(release_hold.bind(&"mouse"))
	visibility_changed.connect(_visibility_changed)
	set_process(false)
	# Keep the outer ring clear of the text by reserving the left edge.
	var label_style := StyleBoxFlat.new()
	label_style.bg_color = Color("#121117")
	label_style.border_color = Color("#584934")
	label_style.set_border_width_all(1)
	label_style.content_margin_left = 41.0
	label_style.content_margin_right = 12.0
	add_theme_stylebox_override("normal", label_style)
	var hover_style: StyleBoxFlat = label_style.duplicate()
	hover_style.bg_color = Color("#201919")
	for state in ["hover", "pressed"]:
		add_theme_stylebox_override(state, hover_style)


func start_hold(kind: StringName) -> void:
	if not visible or source != &"":
		return
	source = kind
	elapsed = 0.0
	set_process(true)
	queue_redraw()


func release_hold(kind: StringName) -> void:
	if source == kind:
		_reset()


func _process(delta: float) -> void:
	elapsed = minf(elapsed + delta, hold_seconds)
	queue_redraw()
	if elapsed >= hold_seconds:
		source = &""
		set_process(false)
		completed.emit()


func _draw() -> void:
	var center := Vector2(20.0, size.y * 0.5)
	draw_arc(center, 10.0, 0.0, TAU, 40, Color("#68523a"), 3.0, true)
	if elapsed > 0.0:
		draw_arc(center, 10.0, -PI * 0.5, -PI * 0.5 + TAU * elapsed / hold_seconds,
			40, Color("#efbe76"), 3.0, true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		_reset()


func _visibility_changed() -> void:
	if not is_visible_in_tree():
		_reset()


func _reset() -> void:
	source = &""
	elapsed = 0.0
	set_process(false)
	queue_redraw()
