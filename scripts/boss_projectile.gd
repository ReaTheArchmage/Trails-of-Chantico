extends Area2D
var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 5.0
var spike_damage: int = 50
@export var projectile: Area2D

func _ready() -> void:
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _process(delta: float) -> void:
	position += velocity * delta
