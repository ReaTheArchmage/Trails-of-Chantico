extends RigidBody2D
@export var enemy_name: String
#region OBJECTS REFERENCED:
signal enemy_hit(damage_amount: float)
@export var enemy_health: Node
@export var sprite: AnimatedSprite2D
@export_node_path("Node2D") var player_path: NodePath
	#endregion
#region PROCESS VARIABLES:
@export var momentum: float = 0.1
@export var move_speed: float = 150.0
@export var push_force: float = 50.0
@export var stun_duration: float = 0.3
@export var use_sine_movement: bool = false
@export var sine_amplitude: float = 50.0
@export var sine_frequency: float = 2.0
@export var stun_color: Color = Color.RED
	#endregion
#region INTERNAL NO-EXPORTS:
var player: Node2D = null
var is_stunned: bool = false
var is_targeted: bool = false
var current_velocity: Vector2 = Vector2.ZERO
var stun_timer: float = 0.0
var sine_time: float = 0.0
var original_modulate: Color = Color.WHITE
var has_sprite: bool = false
var _move_speed_sq: float = 0.0
	#endregion

func _ready() -> void:
	gravity_scale = 0.0 
	lock_rotation = true
	contact_monitor = true
	max_contacts_reported = 4
	collision_layer = 2
	collision_mask = 3
	
	_move_speed_sq = move_speed * move_speed
	
	body_entered.connect(_on_body_entered, CONNECT_DEFERRED)
	
	if player_path:
		player = get_node(player_path)
	else:
		player = get_tree().get_first_node_in_group("player")
	
	if not player:
		push_warning("No player in group!")
		set_physics_process(false)
		return
	
	name = enemy_name + str(global_statistics.enemies_spawned)
	add_to_group("enemy")
	
	has_sprite = sprite != null
	if has_sprite:
		original_modulate = sprite.self_modulate
	
	if enemy_health and enemy_health.has_signal("health_changed"):
		enemy_health.health_changed.connect(_on_health_changed)
		enemy_hit.connect(_on_enemy_hit)
	else:
		push_warning("enemy_health unassigned")

func _physics_process(delta: float) -> void:
	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0.0:
			_end_stun()
		return
	
	var to_player: Vector2 = player.global_position - global_position
	var direction: Vector2 = to_player.normalized()
	var desired_velocity: Vector2 = direction * move_speed
	
	if use_sine_movement:
		sine_time += delta * sine_frequency
		desired_velocity.x += -direction.y * (sin(sine_time) * sine_amplitude)
		desired_velocity.y += direction.x * (sin(sine_time) * sine_amplitude)
	
	current_velocity = current_velocity.lerp(desired_velocity, momentum)
	linear_velocity = current_velocity

func _on_body_entered(body: Node) -> void:
	if body.has_meta("is_enemy") or body.is_in_group("enemy"):
		var push_direction: Vector2 = global_position - body.global_position
		
		if push_direction.length_squared() > 0.01:
			apply_central_impulse(push_direction.normalized() * push_force)

func apply_stun() -> void:
	is_stunned = true
	stun_timer = stun_duration
	current_velocity = Vector2.ZERO
	linear_velocity = Vector2.ZERO
	if has_sprite:
		sprite.self_modulate = stun_color

func _end_stun() -> void:
	is_stunned = false
	if has_sprite:
		sprite.modulate = original_modulate

func _on_health_changed(old_health: float, new_health: float) -> void:
	enemy_hit.emit(old_health - new_health)

func _on_enemy_hit(_damage_amount: float) -> void:
	apply_stun()

func set_targeted(targeted: bool) -> void:
	is_targeted = targeted

func is_being_targeted() -> bool:
	return is_targeted

func toggle_sine_movement(enabled: bool) -> void:
	use_sine_movement = enabled
	if not enabled:
		sine_time = 0.0

## TODO: use modulate.s towards red instead of self modulate for damage hit event
