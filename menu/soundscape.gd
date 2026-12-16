extends Node

# Keep the score continuous across scene reloads. Scripted silences in the
# finale still belong to Teeth, including the cut to the vision on the reef.
const Save = preload("res://story/checkpoint_store.gd")

# Resolve audio after a fresh checkout has imported its WAV and Ogg files.
@onready var SCORE: AudioStream = load("res://assets/audio/coast/undertow.ogg")
@onready var RAIN: AudioStream = load("res://assets/audio/coast/rain.ogg")
@onready var CLOCK: AudioStream = load("res://assets/audio/coast/clock.ogg")
@onready var WARD: AudioStream = load("res://assets/audio/coast/ward.ogg")
@onready var FACTORY: AudioStream = load("res://assets/audio/coast/machinery.ogg")
@onready var WAVES: AudioStream = load("res://assets/audio/coast/waves.ogg")
@onready var DRIPS: AudioStream = load("res://assets/audio/coast/drips.ogg")
@onready var WASH: AudioStream = load("res://assets/audio/coast/wash.ogg")
@onready var TREES: AudioStream = load("res://assets/audio/coast/trees.ogg")
@onready var CLICK: AudioStream = load("res://assets/audio/coast/switch.wav")
@onready var BUTTON: AudioStream = load("res://assets/audio/coast/button.wav")

var music := AudioStreamPlayer.new()
var bed: AudioStreamPlayer
var click := AudioStreamPlayer.new()
var tick := AudioStreamPlayer.new()
var score_db := -32.0
var last_tick := -100
var active_scene := 0
var in_menu := false
var suspended := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for channel in [music, click, tick]:
		add_child(channel)
		channel.volume_db = -70.0
	music.bus = &"Music"
	music.stream = SCORE
	click.bus = &"SFX"
	click.stream = BUTTON
	click.volume_db = -20
	tick.bus = &"SFX"
	tick.stream = CLICK
	tick.volume_db = -24
	get_tree().node_added.connect(_wire)
	get_tree().scene_changed.connect(_enter)
	# Direct project/scene launches may attach the first scene without a change signal.
	_enter.call_deferred()


func _wire(node: Node) -> void:
	if node is BaseButton:
		node.button_down.connect(_click.bind(node))
	elif node is Slider:
		node.value_changed.connect(_adjust.bind(node))


func _click(button: BaseButton) -> void:
	if button.disabled or not button.is_visible_in_tree():
		return
	click.pitch_scale = 0.90 if button.toggle_mode else 1.0
	click.play()


func _adjust(_value: float, slider: Slider) -> void:
	# Do not click during initialization or on every pixel of a drag.
	if slider.is_visible_in_tree() and (slider.has_focus() or Rect2(Vector2.ZERO, slider.size).has_point(slider.get_local_mouse_position())):
		var now := Time.get_ticks_msec()
		if now - last_tick > 125:
			last_tick = now
			tick.play()


func reef_bed(room: int) -> AudioStream:
	if room == 12: return CLOCK
	if room == 6: return WASH
	if room == 7: return RAIN
	if room == 4: return WARD
	return DRIPS if room < 6 else WAVES


func _enter() -> void:
	var scene := get_tree().current_scene
	if not scene or scene.get_instance_id() == active_scene:
		return
	active_scene = scene.get_instance_id()
	in_menu = scene.scene_file_path == "res://menu/MainMenu.tscn"
	suspended = false
	score_db = -32.0
	match scene.scene_file_path:
		"res://menu/MainMenu.tscn":
			music.stop()
			music.volume_db = -70
			_layer(RAIN, -23)
		"res://world.tscn":
			suspended = true
			_layer(null)
		"res://story/forest/gully_bank.tscn": _layer(WASH, -23)
		"res://story/forest/gully_trail.tscn", "res://story/forest/hollow_oak.tscn": _layer(TREES, -24)
		"res://story/forest/wreck.tscn": _layer(DRIPS, -16)
		"res://story/forest/dawn.tscn": _layer(TREES, -26)
		"res://story/forest/chapter_ending.tscn":
			suspended = true
			_layer(null)
		"res://story/street/apartment_street.tscn": _layer(TREES, -28)
		"res://story/street/station_street.tscn": _layer(RAIN, -21)
		"res://story/police_station.tscn", "res://story/hospital/hospital.tscn": _layer(WARD, -27)
		Save.VESSEL_SCENE:
			match scene.stage:
				Save.VESSEL_APARTMENT: _layer(CLOCK, -24)
				Save.VESSEL_ASYLUM, Save.VESSEL_HELEN, Save.VESSEL_DRY: _layer(WARD, -25)
				Save.VESSEL_PARK: _layer(RAIN, -22)
				Save.VESSEL_STREET: _layer(WAVES, -25)
				Save.VESSEL_HYDRO: _layer(DRIPS, -13)
				Save.VESSEL_CANNERY: _layer(FACTORY, -22)
				Save.VESSEL_BRINE: _layer(WASH, -19)
				Save.VESSEL_PIER, Save.VESSEL_EBB: _layer(WAVES, -19)
				_: _layer(null)
		Save.TEETH_SCENE:
			score_db = -34.0
			_layer(null)
		_:
			suspended = true
			_layer(null)


func silence_for_exit() -> void:
	for channel in get_children():
		if channel is AudioStreamPlayer:
			channel.stop()


func apartment_revealed() -> void:
	suspended = false
	_layer(CLOCK, -23)


func _layer(stream: AudioStream, db := -60.0) -> void:
	if bed and bed.stream == stream and is_equal_approx(float(bed.get_meta("gain")), db):
		return
	if bed:
		var old := bed
		var out := create_tween()
		out.tween_property(old, "volume_db", -72.0, 0.65)
		out.tween_callback(old.queue_free)
		bed = null
	if stream == null:
		return
	bed = AudioStreamPlayer.new()
	add_child(bed)
	bed.set_meta("gain", db)
	bed.stream = stream
	bed.bus = &"World"
	bed.volume_db = -70
	bed.play()
	create_tween().tween_property(bed, "volume_db", db, 1.25)


func _process(delta: float) -> void:
	var scene := get_tree().current_scene
	if in_menu or not scene or scene.get_instance_id() != active_scene:
		return
	var target := score_db
	if suspended or (scene.scene_file_path == Save.TEETH_SCENE and not scene.ambience.playing):
		target = -70
	elif get_tree().paused or ("busy" in scene and scene.busy) or (scene.scene_file_path == "res://world.tscn" and scene.has_node("joshua2D") and not scene.get_node("joshua2D").controls_enabled):
		target -= 9.0
	if not music.playing and target > -65:
		music.play()
	music.volume_db = move_toward(music.volume_db, target, delta * (32.0 if target < music.volume_db else 13.0))
