extends Node2D
var run_duration: float = 0.0
var player_alive: bool = true
@export var boss_time_threshold: float = 280.0
var boss_time: bool = false

var weapon_lvl: float = 0

func _process(_delta: float) -> void:
	if player_alive:
		run_duration += _delta
	if run_duration >= boss_time_threshold:
		boss_time = true
		
func give_xp_to_weapon(xp_amount) -> void:
	xp_amount = 0.3
	weapon_lvl += xp_amount
	print(weapon_lvl)
