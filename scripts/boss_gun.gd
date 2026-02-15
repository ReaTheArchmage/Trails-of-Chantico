extends Node2D
#BOSS:
@onready var boss: RigidBody2D = $".."
@onready var boss_area: Area2D = $"../Boss"
var initial_speed: float
@export var speed_increment: float = 50
@export var speed_cap: float = 360
var initial_scale: Vector2
@export var scale_increment = Vector2(0.4, 0.4)
@export var scale_incr_steps: int = 4
var is_bigger: bool = false
var how_big: int = 0
#BULLET:
@export var bullet_scene: PackedScene
@export var num_bullets: int = 8
@export var num_bullets_increment: int = 1
var initial_bullet_speed: float
@export var bullet_speed: float = 200.0
@export var bullet_speed_increment: float = 100.0
@export var bullet_speed_inc_cap: float = 900.0
@export var fire_rate: float = 2.0
@export var fire_rate_increment: float = 1.0
@export var rotation_per_shot: float = 15.0
var current_rotation: float = 0.0
@export var spawn_radius: float = 0.0
@export var attack_duration: float = 5.0
@export var cooldown_duration: float = 3.0
# TIMER:
var atk_timer: Timer = Timer.new()
var phase_timer: Timer = Timer.new()
var is_attacking: bool = false

func _ready() -> void:
	initial_bullet_speed = bullet_speed
	initial_speed = boss.move_speed
	initial_scale = boss_area.scale

	add_child(atk_timer)
	atk_timer.wait_time = 1.0 / fire_rate
	atk_timer.timeout.connect(_on_attack_timeout)
	
	add_child(phase_timer)
	phase_timer.timeout.connect(_on_phase_timeout)
	phase_timer.one_shot = true
	
	start_attack()

func start_attack() -> void:
	is_attacking = true
	atk_timer.start()
	phase_timer.start(attack_duration)

func start_cooldown() -> void:
	num_bullets += num_bullets_increment
	fire_rate += fire_rate_increment
	bullet_speed += bullet_speed_increment
	if bullet_speed > bullet_speed_inc_cap:
		bullet_speed = initial_bullet_speed
	boss.move_speed += speed_increment
	if boss.move_speed >= speed_cap:
		boss.move_speed = initial_speed
	boss_area.scale += scale_increment
	how_big += 1
	if how_big >= scale_incr_steps:
		how_big = 0
		boss_area.scale = initial_scale
		
	is_attacking = false
	atk_timer.stop()
	phase_timer.start(cooldown_duration)

func _on_attack_timeout() -> void:
	if is_attacking:
		shoot_circle()
		current_rotation += rotation_per_shot

func _on_phase_timeout() -> void:
	if is_attacking:
		start_cooldown()
	else:
		start_attack()

func shoot_circle() -> void:
	var angle_step = 360.0 / num_bullets
	
	for i in range(num_bullets):
		var angle_deg = (i * angle_step) + current_rotation
		var angle_rad = deg_to_rad(angle_deg)
		var direction = Vector2(cos(angle_rad), sin(angle_rad))
		var bullet = bullet_scene.instantiate()
		bullet.global_position = global_position + (direction * spawn_radius)
		
		if bullet.has_method("set_velocity"):
			bullet.set_velocity(direction * bullet_speed)
		elif "velocity" in bullet:
			bullet.velocity = direction * bullet_speed
		elif "direction" in bullet:
			bullet.direction = direction
			bullet.speed = bullet_speed
		
		bullet.rotation = angle_rad
		get_tree().current_scene.add_child(bullet)
