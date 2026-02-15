extends Node
signal health_changed(old_health, new_health)
@export var enemy: Node
@export var lvl: int = 1
@export var max_hp: int = 199
var curr_hp: int = 0
var last_hp: int
var is_being_damaged: bool = false
var death_treshold: bool = false
@export var death_token: int = 1

func _ready() -> void:
	curr_hp = max_hp * lvl

func _process(_delta: float) -> void:
	if curr_hp <= 0:
		die()

func take_damage(damage):
	curr_hp -= damage
	last_hp = curr_hp
	health_changed.emit(curr_hp, max_hp)

func die():
	enemy.queue_free()
	global_statistics.player_kills += death_token
	game_manager.give_xp_to_weapon(0.3)
