extends Node

signal completed(attitude: String)

const Lines = preload("res://story/ernie_call_lines.gd")
const DialogueUI = preload("res://story/dialogue_ui.gd")
const PICKUP = preload("res://assets/audio/receiver_pickup.wav")
const HANGUP = preload("res://assets/audio/receiver_disconnect.wav")
const STATIC = preload("res://assets/audio/phone_line_static.wav")
const DIAL_TONE = preload("res://assets/audio/phone_dial_tone.wav")

var running := false
var attitude := ""
var receiver := AudioStreamPlayer.new()
var static_line := AudioStreamPlayer.new()


func _ready() -> void:
	receiver.bus = &"SFX"
	static_line.bus = &"SFX"
	add_child(receiver)
	add_child(static_line)
	static_line.stream = STATIC
	static_line.volume_db = -33.0
	static_line.finished.connect(_loop_static)


func begin(dialogue: DialogueUI) -> void:
	if running:
		return
	running = true
	_play(PICKUP, -9.0)
	await receiver.finished
	static_line.volume_db = -23.0
	static_line.play()
	await get_tree().create_timer(0.55, false).timeout
	static_line.volume_db = -33.0

	dialogue.begin(Lines.MAIN, true)
	await dialogue.finished
	dialogue.choose(Lines.CHOICES.map(func(choice): return choice[1]))
	var index: int = await dialogue.choice_selected
	var choice: Array = Lines.CHOICES[index]
	attitude = choice[0]
	dialogue.begin(choice[2], true)
	await dialogue.finished
	dialogue.begin(Lines.ENDING, true)
	await dialogue.finished

	running = false
	static_line.stop()
	_play(HANGUP, -12.0)
	await receiver.finished
	_play(DIAL_TONE, -18.0)
	await get_tree().create_timer(1.2, false).timeout
	completed.emit(attitude)


func _play(sample: AudioStream, volume: float) -> void:
	receiver.stream = sample
	receiver.volume_db = volume
	receiver.play()


func _loop_static() -> void:
	if running:
		static_line.play()
