extends Node2D
@onready var enemy_tree: Node2D = $"."
@export var enemy_container: Node2D
@export var underling_spawn: Node2D
var underling = preload("res://scenes/underling.tscn")
var underlings_number: int = 3
var tot_underlings: Array
var max_underlings: int = 15
var spawn_interval: float = 10.0
var spawn_timer: Timer 
var timer: float
@export var force_dequeue_time: float = 70.0 ## Auto deletion after x seconds.
var free_timer: float = 0.0

func _ready() -> void:
	spawn_timer = Timer.new()
	spawn_timer.timeout.connect(_on_timeout)
	add_child(spawn_timer)
	spawn_timer.wait_time = 2.0 
	spawn_timer.start()
	@warning_ignore("integer_division")
	force_dequeue_time = max_underlings * spawn_interval / randi_range(1, max_underlings / randi_range(1, 4))
	self.name = "Tree "
	
	if not enemy_container:
		enemy_container = get_tree().current_scene.find_child("enemies", true, false)
		if not enemy_container:
			push_warning("Enemy container not found! Underlings will spawn as children of current scene.")

func _process(_delta: float) -> void:
	timer += _delta
	free_timer += _delta
	if timer >= 1.0:
		tot_underlings = tot_underlings.filter(func(u): return is_instance_valid(u))
		timer = 0
	
	
	
	if free_timer >= force_dequeue_time:
		enemy_tree.queue_free()
	
	if tot_underlings.size() >= max_underlings:
		spawn_timer.stop()
	else:
		if spawn_timer.is_stopped():
				spawn_timer.start()


func spawn_underlings() -> void:
	var spawn_delay = 0.2
	
	for i in range(underlings_number):
		await get_tree().create_timer(i * spawn_delay).timeout
		
		var enemy = underling.instantiate()
		var offset = Vector2(randf_range(-100, 100), randf_range(-100, 0))
		
		if enemy_container:
			enemy_container.add_child(enemy)
		else:
			get_tree().current_scene.add_child(enemy)
		
		enemy.global_position = underling_spawn.position + offset
		
		var scale_variation = randf_range(0.9, 1.1)
		enemy.scale = Vector2(scale_variation, scale_variation)
		
		tot_underlings.append(enemy)
		enemy.tree_exited.connect(_on_enemy_removed.bind(enemy))

func _on_enemy_removed(enemy) -> void:
	tot_underlings.erase(enemy)

func _on_timeout() -> void:
	spawn_underlings()
	spawn_timer.wait_time = spawn_interval
