extends ColorRect
var boss_curr_health: int = 0
@export var boss_max_health: int = 0
@export var damage_bar: Node 
var max_bar_width
@onready var color_rect: ColorRect = $"."

func _ready() -> void:
	max_bar_width = color_rect.size.x

func update_health() -> void:
	if boss_curr_health >= 0:
		var health_percent = float(boss_curr_health) / float(boss_max_health)
		var damage_percent = 1.0 - health_percent
		damage_bar.size.x = max_bar_width * damage_percent
