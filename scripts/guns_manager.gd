## OBSOLETE SCRIPT -- OBSOLETE SCRIPT -- OBSOLETE SCRIPT -- OBSOLETE SCRIPT --
extends Node2D
var weapon_index:= 0
@export var weapons: Array[Node] = []

func _ready():
	if weapons.is_empty():
		weapons = get_children()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("switch_gun"):
		switch_guns()

	for i in range(weapons.size()):
		if i == weapon_index:
			weapons[i].process_mode = Node.PROCESS_MODE_ALWAYS
			weapons[i].modulate = Color.WHITE
		else:
			weapons[i].process_mode = Node.PROCESS_MODE_DISABLED
			weapons[i].modulate.a = 0

func switch_guns():
	weapon_index += 1
	if weapon_index >= weapons.size():
		weapon_index = 0

## OBSOLETE SCRIPT -- OBSOLETE SCRIPT -- OBSOLETE SCRIPT -- OBSOLETE SCRIPT --
