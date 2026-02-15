extends Node2D

@export var player: Node2D  # Reference to the player node
@export var projectile_scene: PackedScene
@export var projectile_speed: float = 600.0
@export var fire_rate: float = 1.0
@export var use_timed_projectile: bool = false
@export var projectile_lifetime: float = 2.0
@export var max_range: float = 1000.0  # Optional: limit how far you can shoot
var time_since_last_shot: float = 0.0
var can_fire: bool = true

var weapon_level: float = 0.0

func _ready():
	if not projectile_scene:
		push_warning("Projectile Scene not assigned!")
	if not player:
		push_warning("Player reference not assigned!")

func _process(delta):
	time_since_last_shot += delta
	
	# Check if fire rate cooldown has elapsed
	if time_since_last_shot >= 1.0 / fire_rate:
		can_fire = true
	
	# Fire on mouse click
	if Input.is_action_just_pressed("ui_select") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if can_fire:
			fire_towards_mouse()
			time_since_last_shot = 0.0
			can_fire = false

func fire_towards_mouse():
	if not projectile_scene or not player:
		return
	
	var origin_pos: Vector2 = player.global_position
	var mouse_pos: Vector2 = get_global_mouse_position()
	var direction: Vector2 = (mouse_pos - origin_pos).normalized()
	var distance: float = origin_pos.distance_to(mouse_pos)
	
	# Optional: Check if target is within max range
	if distance > max_range:
		distance = max_range
		mouse_pos = origin_pos + direction * max_range
	
	var projectile: Node = projectile_scene.instantiate()

	add_child(projectile)
	
	projectile.global_position = origin_pos
	projectile.rotation = direction.angle()
	
	var travel_time: float = distance / projectile_speed
	
	if use_timed_projectile:
		fire_timed_projectile(projectile, mouse_pos, travel_time)
	else:
		fire_hit_projectile(projectile, mouse_pos, travel_time)

func fire_hit_projectile(projectile: Node, target_pos: Vector2, travel_time: float):
	var tween: Tween = create_tween()
	tween.tween_property(projectile, "global_position", target_pos, travel_time)
	tween.tween_callback(func():
		if is_instance_valid(projectile):
			projectile.queue_free()
	)

func fire_timed_projectile(projectile: Node, target_pos: Vector2, travel_time: float):
	var tween: Tween = create_tween()
	tween.tween_property(projectile, "global_position", target_pos, travel_time)
	
	get_tree().create_timer(projectile_lifetime).timeout.connect(func():
		if is_instance_valid(projectile):
			projectile.queue_free()
	)
	
	
