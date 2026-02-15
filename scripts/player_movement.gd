extends Node2D
@onready var anim = $AnimatedSprite2D
@export var speed: float = 200.0
var last_dir: String = " "
var curr_dir: String = "up"

func _ready() -> void:
	pass
	#Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _process(delta):
	var direction: Vector2 = Vector2.ZERO
	var moving: bool = false
	
	if Input.is_action_pressed("up"):
		direction.y = -1
		last_dir = curr_dir
		curr_dir = "up"
		moving = true
	if Input.is_action_pressed("down"):
		direction.y = 1
		last_dir = curr_dir
		curr_dir = "down"
		moving = true
	if Input.is_action_pressed("left"):
		direction.x = -1
		last_dir = curr_dir
		curr_dir = "left"
		moving = true
	if Input.is_action_pressed("right"):
		direction.x = 1
		last_dir = curr_dir
		curr_dir = "right"
		moving = true
	
	if moving:
		direction = direction.normalized()
		anim.play("walk_" + curr_dir)
		position += direction * speed * delta
	else:
		anim.play("idle_" + curr_dir)
