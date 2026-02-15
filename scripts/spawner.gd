extends Node
#region OBJECT REFERENCES:
@export var player: Node2D 
@export var enemy_container: Node
@export var instancing_range_area: Area2D ## WARNING: Different bugs related to this logic. Mainly, the enemies and player position relative to this area can unintentionally destroy enemies. TODO: This area can be considered obsolete, the spawn points are taken with range variables now.
	#endregion
#region SPAWN VARIABLES:
@export var min_spawn_distance: float = 150.0
@export var max_spawn_distance: float = 2000.0
var spawned_enemies: Array = []
var init_max_enemies: int = 0
@export var max_enemies: int = 200 ## WARNING: Doesn't necessarily account for enemies that have been instantiated by other enemies. This can cause the instances to "flood" the enemy container, lowering the chance of other enemies to spawn.
var init_spawn_interval: float = 0
@export var spawn_interval: float = 1.0
var spawn_timer: float = 0.0
@export var increment_interval: float = 60.0
@export var boss_mode: bool = false
var enemy_id: int = 0
	#endregion
#region SCENE COLLECTION:
var common_enemies = [
	#preload("res://scenes/enemy_dice.tscn"),
	preload("res://scenes/enemy_spearer.tscn"),
]
var rare_enemies = [
	#preload("res://scenes/enemy_tree.tscn")
	preload("res://scenes/enemy_spearer.tscn")
]
@export var rare_spawn_chance: float = 0.15
var boss_scene := preload("res://scenes/dark_demon.tscn")
	#endregion
#region DEBUG:
var tmp_timer: float = 0.0
var curr_enemy_count_debug: int = 0
@export var debug_on: bool ## Activates debug logs for this node.
@export var log_freq: float = 4.0
	#endregion

func _ready():
	init_max_enemies = max_enemies
	init_spawn_interval = spawn_interval
	
	if game_manager.run_duration > game_manager.boss_time_threshold:
		boss_mode = true
	
	if not instancing_range_area:
		push_error("Instancing range area not assigned!")
		return
	
	if not instancing_range_area is Area2D:
		push_error("Instancing range must be an Area2D node!")
		return
	
	if not player:
		push_warning("Player not assigned!")
	
	if not enemy_container:
		push_warning("Enemy container not assigned! Creating default container...")
		enemy_container = Node.new()
		enemy_container.name = "enemies"
		get_tree().current_scene.add_child(enemy_container)
		
	var timer: Timer = Timer.new()
	timer.wait_time = increment_interval
	timer.timeout.connect(_on_timeout)
	add_child(timer)
	timer.start()
		
func _process(delta):

	if debug_on:
		debug(delta)
	
	spawn_timer += delta
	
	var current_enemy_count = 0
	if enemy_container:
		current_enemy_count = enemy_container.get_child_count()
		curr_enemy_count_debug = current_enemy_count
	
	if spawn_timer >= spawn_interval and current_enemy_count < max_enemies:
		spawn_enemy()
		spawn_timer = 0.0
	
	check_enemies_in_range()

func spawn_enemy():
	var spawn_pos: Vector2
	var valid_position = false
	var max_attempts = 10
	var attempts = 0
	
	while not valid_position and attempts < max_attempts:
		spawn_pos = get_random_position_in_area()
		
		if player:
			var distance_to_player = spawn_pos.distance_to(player.global_position)
			if distance_to_player >= min_spawn_distance and distance_to_player <= max_spawn_distance:
				valid_position = true
		else:
			valid_position = true
		
		attempts += 1
	
	if not valid_position:
		return
	
	var enemy_scene: PackedScene
	if boss_mode:
		enemy_scene = boss_scene
	else:
		if randf() < rare_spawn_chance:
			enemy_scene = rare_enemies[randi() % rare_enemies.size()]
		else:
			enemy_scene = common_enemies[randi() % common_enemies.size()]
	
	var enemy = enemy_scene.instantiate()
	
	enemy.global_position = spawn_pos
	
	enemy_container.add_child(enemy)
	spawned_enemies.append(enemy)
	global_statistics.enemies_spawned += 1
	
func get_random_position_in_area() -> Vector2:
	var collision_shape = instancing_range_area.get_child(0) as CollisionShape2D
	
	if not collision_shape:
		return instancing_range_area.global_position
	
	var shape = collision_shape.shape
	
	if shape is CircleShape2D:
		var radius = shape.radius
		var angle = randf() * TAU
		var distance = randf() * radius
		return instancing_range_area.global_position + Vector2(cos(angle), sin(angle)) * distance
	
	elif shape is RectangleShape2D:
		var extents = shape.size / 2
		var random_x = randf_range(-extents.x, extents.x)
		var random_y = randf_range(-extents.y, extents.y)
		return instancing_range_area.global_position + Vector2(random_x, random_y)
	
	return instancing_range_area.global_position

func check_enemies_in_range():
	max_enemies = init_max_enemies
	
	for i in range(spawned_enemies.size() - 1, -1, -1):
		var enemy = spawned_enemies[i]
		
		if not is_instance_valid(enemy):
			spawned_enemies.remove_at(i)
			continue
		
		if not is_position_in_area(enemy.global_position):
			enemy.queue_free()
			spawned_enemies.remove_at(i)

func is_position_in_area(pos: Vector2) -> bool:
	var collision_shape = instancing_range_area.get_child(0) as CollisionShape2D
	
	if not collision_shape:
		return false
	
	var shape = collision_shape.shape
	var local_pos = pos - instancing_range_area.global_position
	
	if shape is CircleShape2D:
		return local_pos.length() <= shape.radius
	
	elif shape is RectangleShape2D:
		var extents = shape.size / 2
		return abs(local_pos.x) <= extents.x and abs(local_pos.y) <= extents.y
	
	return false

func _on_timeout() -> void:
	var _current_count = enemy_container.get_child_count() if enemy_container else 0
	@warning_ignore("integer_division")
	max_enemies += max_enemies / 2
	spawn_interval -= spawn_interval / 2

func clear_all_enemies() -> void:
	max_enemies = init_max_enemies
	spawn_interval = init_spawn_interval
	
	if not enemy_container:
		push_warning("Enemy container not assigned!")
		return
	
	spawned_enemies.clear()
	
	for child in enemy_container.get_children():
		child.queue_free()
	
func debug(time):
	tmp_timer += time
	if tmp_timer >= log_freq: 
		print("enemies alive: ", curr_enemy_count_debug)
		print("enemies destroyed: ", global_statistics.player_kills)
		tmp_timer = 0
