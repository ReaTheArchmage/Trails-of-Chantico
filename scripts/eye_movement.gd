extends AnimatedSprite2D
var player: Node2D
var origin_position: Vector2
@export var speed: float = 200
@export var max_distance: float = 40.0

func _ready():
	origin_position = position
	player = get_tree().get_first_node_in_group("player")

func _process(_delta):
	var direction = (player.global_position - origin_position).normalized()
	var desired_position = origin_position + direction * max_distance
	position = position.move_toward(desired_position, speed * _delta)
