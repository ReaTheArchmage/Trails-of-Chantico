extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var normal_speed := true

func _ready() -> void:
	animation_player.speed_scale = 1.0
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("skip_scene"):
		animation_player.speed_scale = 12.0
	elif Input.is_action_just_released("skip_scene"):
		animation_player.speed_scale = 1.0
