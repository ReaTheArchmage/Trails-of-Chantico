extends Area2D
# OBJECT REFERENCES:
@onready var player: Node2D = $".."
@onready var game_loop: Node2D = $"../.."
@onready var spawner: Node = $"../../spawners/spawner"
@onready var sprite: AnimatedSprite2D = $"../AnimatedSprite2D"
var overlapping_enemies: Array[Area2D] = []
# HEALTH:
@export var p_max_health: int = 1000
@export var p_curr_health: int = 1000
@export var regen_index: float = 1.0
@export var health_regen_on: bool = false
var is_dead: bool = false
# DAMAGE TAKEN:
@export var min_dmg: int = 50
@export var max_dmg: int = 100
var damage_timer: Timer
@export var normal_max_dmg: int
@export var normal_min_dmg: int
@export var boss_time_dmg: int = 400
@export var boss_time: bool = false
@export var damage_tick_interval: float = 0.5
# UI TEMP. REFERENCES:
@onready var label: Label = $"../Label"
@onready var run_timing: Label = $"../Label/run_duration"
@onready var run_timing_2: Label = $"../Camera2D/CanvasLayer/timer"
@onready var damage_bar: ColorRect = $"../Camera2D/CanvasLayer/health_bar/damage_bar"
var max_bar_width: float
var original_modulate: Color = Color.WHITE

func _ready():
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	is_dead = p_curr_health < 0
	label.modulate = Color(0.0, 0.0, 0.0, 0.0)
	
	if sprite:
		original_modulate = sprite.self_modulate
	
	damage_timer = Timer.new()
	damage_timer.wait_time = damage_tick_interval
	damage_timer.timeout.connect(_on_damage_tick)
	add_child(damage_timer)
	
	normal_max_dmg = max_dmg
	max_bar_width = damage_bar.size.x
	p_curr_health = p_max_health

func _process(_delta: float) -> void:
	global_statistics.player_hp = p_curr_health
	if game_loop.boss_time and !boss_time:
		max_dmg = boss_time_dmg
		@warning_ignore("integer_division")
		min_dmg = boss_time_dmg / 2
		print(min_dmg,"/", max_dmg)
		boss_time = true
	
	if is_dead and Input.is_action_just_pressed("accept"):
		respawn()
		
	update_health()
	if health_regen_on:
		health_regen()
	
	var _run: float = 0.0
	_run = game_manager.run_duration
	run_timing_2.text = "%d" % floor(_run)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		overlapping_enemies.append(area)
		
		var _damage: int = randi_range(min_dmg, max_dmg)
		take_dmg(_damage)
		
		if overlapping_enemies.size() == 1:
			damage_timer.start()

func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		overlapping_enemies.erase(area)
		
		if overlapping_enemies.is_empty():
			damage_timer.stop()

func _on_damage_tick() -> void:
	if not overlapping_enemies.is_empty():
		var _damage: int = randi_range(min_dmg, max_dmg)
		take_dmg(_damage)

func take_dmg(dmg: int) -> void:
	p_curr_health -= dmg
	
	if p_curr_health <= 0:
		is_dead = true
		p_die()

func p_die() -> void:
	if is_dead:
		game_manager.player_alive = false
		var _run: float = 0.0
		_run = game_manager.run_duration
		run_timing.text = "time: %d s" % floor(_run)
		label.modulate = Color(1.0, 1.0, 1.0, 1.0)
		player.speed = 0

func respawn() -> void:
	spawner.clear_all_enemies()
	game_manager.player_alive = true
	game_manager.run_duration = 0
	var _respawn: Node2D = get_node("../../spawners/player_spawnpoint")
	
	is_dead = false
	p_curr_health = p_max_health
	player.global_position = _respawn.global_position
	overlapping_enemies.clear()
	damage_timer.stop()
	player.speed = player.max_speed
	label.modulate = Color(1.0, 1.0, 1.0, 0.0)

func update_health() -> void:
	if p_curr_health >= 0:
		var health_percent = float(p_curr_health) / float(p_max_health)
		var damage_percent = 1.0 - health_percent
		damage_bar.size.x = max_bar_width * damage_percent

func health_regen() -> void:
	if p_curr_health > 0 and p_curr_health < p_max_health:
		@warning_ignore("narrowing_conversion")
		p_curr_health += regen_index
