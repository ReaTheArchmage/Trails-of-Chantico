extends Node
@export var base_damage: int = 100
@export var additive_value: int = 0
@export var critical_chance: int = 0
@export var critical_damage: float = 2
@export var multiplicative_value: float = 1
@export var multiplicative_value_1: float = 1
@export var multiplicative_value_2: float = 1
@export var damage_hit_value: int = 1

func apply_damage(taker): 
	taker.health -= damage_hit()

func damage_hit() -> int:
	var critical_try: int = 0
	critical_try = randi() % 100
	if critical_try < critical_chance:
		multiplicative_value_1 = critical_damage
	@warning_ignore("narrowing_conversion")
	damage_hit_value = ((base_damage + additive_value) * multiplicative_value * multiplicative_value_1) * multiplicative_value_2
	return damage_hit_value
