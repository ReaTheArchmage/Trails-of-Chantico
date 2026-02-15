extends Node
@onready var game_loop: Node2D = $".."
@onready var spawner: Node = $spawner
@onready var boss_spawner: Node = $boss_spawner
var boss_time_limit: float = 10.0
var boss_time: bool = false

func _ready() -> void:
	boss_time_limit = game_loop.boss_time_threshold
	boss_spawner.process_mode = Node.PROCESS_MODE_DISABLED

func _process(_delta) -> void:
	if game_loop.run_duration > boss_time_limit and !boss_time:
		spawner.process_mode = Node.PROCESS_MODE_DISABLED
		boss_spawner.process_mode = Node.PROCESS_MODE_INHERIT
		boss_time = true
