extends Node2D
@onready var anim = $AnimatedSprite2D
@export var speed = 200.0
var last_dir = "down"

func _process(delta):
	var direction = Vector2.ZERO
	var moving = false
	if Input.is_action_pressed("up"):
		last_dir = "up"
		moving = true
	if Input.is_action_pressed("down"):
		last_dir = "down"
		moving = true
	if Input.is_action_pressed("left"):
		last_dir = "left"
		moving = true
	if Input.is_action_pressed("right"):
		last_dir = "right"
		moving = true
	
	if moving:
		direction = direction.normalized()
		anim.play("walk_" + last_dir)
		position += direction * speed * delta
	else:
		anim.play("idle_" + last_dir)
