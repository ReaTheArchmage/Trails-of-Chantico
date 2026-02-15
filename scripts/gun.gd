extends Node2D
@export var player: Node2D 
@export var detection_area: Area2D
@export var projectile_scene: PackedScene
#@export var damage_calculator: Node
var enemy_group: String = "enemy"
@export var projectile_speed: float = 600.0
@export var fire_rate: float = 1.0
@export var use_timed_projectile: bool = false
@export var projectile_lifetime: float = 2.0
var time_since_last_shot: float = 0.0
var raycast: RayCast2D


func _ready():
	raycast = RayCast2D.new()
	raycast.enabled = true
	raycast.collide_with_areas = true
	raycast.collide_with_bodies = true
	add_child(raycast)
	
	if not detection_area:
		push_warning("Detection Area not assigned!")
	if not projectile_scene:
		push_warning("Projectile Scene not assigned!")

func _process(delta):
	time_since_last_shot += delta
	if time_since_last_shot >= 1.0 / fire_rate:
		check_and_fire()
		time_since_last_shot = 0.0

func check_and_fire():
	if not detection_area:
		return
	
	var areas: Array[Area2D] = detection_area.get_overlapping_areas()
	var bodies: Array[Node2D] = detection_area.get_overlapping_bodies()
	var enemies: Array = []
	
	for area in areas:
		var parent: Node = area.get_parent()
		if parent and parent.is_in_group(enemy_group):
			if parent.has_method("is_being_targeted") and not parent.is_being_targeted():
				enemies.append(parent)
	
		elif area.is_in_group(enemy_group):
			if area.has_method("is_being_targeted") and not area.is_being_targeted():
				enemies.append(area)
	
	for body in bodies:
		if body.is_in_group(enemy_group):
			if body.has_method("is_being_targeted") and not body.is_being_targeted():
				enemies.append(body)
	
	if enemies.is_empty():
		return
	
	var closest_enemy = null
	var closest_distance = INF
	
	for enemy in enemies:
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest_enemy = enemy
	
	if closest_enemy:
		fire_at_target(closest_enemy)

func fire_at_target(target: Node2D):
	if not projectile_scene:
		return
	
	if target.has_method("set_targeted"):
		target.set_targeted(true)
	
	raycast.target_position = target.global_position - global_position
	raycast.force_raycast_update()
	
	var projectile: Node = projectile_scene.instantiate()
	get_tree().root.add_child(projectile)
	projectile.global_position = global_position
	
	#if projectile.has_method("set_damage_calculator"):
		#projectile.set_damage_calculator(damage_calculator)

	if projectile.has_method("set_target"):
		projectile.set_target(target)
	
	var direction: Vector2 = (target.global_position - global_position).normalized()
	projectile.rotation = direction.angle()
	
	var distance: float = global_position.distance_to(target.global_position)
	var travel_time: float = distance / projectile_speed
	
	var target_ref = weakref(target)
	
	if use_timed_projectile:
		fire_timed_projectile(projectile, target, travel_time, target_ref)
	else:
		fire_hit_projectile(projectile, target, travel_time, target_ref)

func fire_hit_projectile(projectile: Node, target: Node2D, travel_time: float, target_ref: WeakRef):
	var tween: Tween = create_tween()
	tween.tween_property(projectile, "global_position", target.global_position, travel_time)
	tween.tween_callback(func():
		
		var target_obj = target_ref.get_ref()
		if target_obj and target_obj.has_method("set_targeted"):
			target_obj.set_targeted(false)
		if is_instance_valid(projectile):
			projectile.queue_free()
	)

func fire_timed_projectile(projectile: Node, target: Node2D, travel_time: float, target_ref: WeakRef):
	
	var tween: Tween = create_tween()
	tween.tween_property(projectile, "global_position", target.global_position, travel_time)
	tween.tween_callback(func():
		
		var target_obj = target_ref.get_ref()
		if target_obj and target_obj.has_method("set_targeted"):
			target_obj.set_targeted(false)
	)
	
	get_tree().create_timer(projectile_lifetime).timeout.connect(func():
		if is_instance_valid(projectile):
			projectile.queue_free())
