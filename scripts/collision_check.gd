extends Area2D
@export var damage_calculator: Node

func _ready():
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("damage") and damage_calculator:
		var damage: int = damage_calculator.damage_hit()
		apply_damage_to(area, damage)

func apply_damage_to(area: Area2D, damage: int):
	if area.has_method("take_damage"):
		area.take_damage(damage)
	elif area.get_parent().has_method("take_damage"):
		area.get_parent().area.take_damage(damage)
		
func set_damage_calculator(dc: Node) -> void:
	damage_calculator = dc
