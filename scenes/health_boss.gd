extends ColorRect
@export var boss: Node
var initial_size 

func _ready() -> void:
	initial_size = size.x
	boss.health_changed.connect(_on_boss_health_changed)
	_on_boss_health_changed(boss.curr_hp, boss.max_hp * boss.lvl)

func _on_boss_health_changed(current_health, max_health):
	var health_percent = clamp(float(current_health) / float(max_health), 0.0, 1.0)
	size.x = initial_size * health_percent
