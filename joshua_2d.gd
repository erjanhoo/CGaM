
extends CharacterBody2D

@export var speed: float = 150.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing: String = "down"

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	sprite.play("idle_down")

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
        "ui_down"
	)

	velocity = direction * speed
	move_and_slide()

	if direction != Vector2.ZERO:
		if abs(direction.x) > abs(direction.y):
			facing = "right" if direction.x > 0 else "left"
		else:
			facing = "down" if direction.y > 0 else "up"

		var animation := "walk_" + facing

		if sprite.animation != animation:
			sprite.play(animation)
	else:
		var animation := "idle_" + facing

		if sprite.animation != animation:
			sprite.play(animation)
