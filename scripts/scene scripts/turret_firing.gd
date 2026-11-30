extends State



@export_group("Setup Nodes")
@export var attack_area: Area2D
@export var idle_state: State
@export var bullet_orgin: Marker2D
@export var cooldown_timer: Timer
@export var tower : Tower

@export var projectile : PackedScene

@onready var projectile_scene : Resource = load(projectile.resource_path)

var cooldown: float
var damage : float
var speed : float
var status : Array[PackedScene]
var life_span : float

var hub : StaticBody2D

var off_cooldown : bool = true
var target: Node2D
var change_state_bool : bool = false

func _ready() -> void:
	cooldown = tower.cooldown
	damage = tower.damage
	speed = tower.damage
	status = tower.status
	life_span = tower.bullet_life_span
	if get_tree().current_scene.hub == null:
		await get_tree().current_scene.hub_changed
	hub = get_tree().current_scene.hub

func enter() -> void:
	cooldown_timer.wait_time = cooldown
	cooldown_timer.timeout.connect(func(): off_cooldown = true)
	cooldown_timer.start()

func physics_update(_delta: float) -> void:
	if attack_area.get_overlapping_bodies().is_empty():
		change_state.emit(idle_state)
		
	change_state_bool = true
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("enemy"):
			change_state_bool = false
	
	if change_state_bool:
		change_state.emit(idle_state)
	
	if off_cooldown:
		if pick_target():
			var new_bullet : Bullet = projectile_scene.instantiate()
			new_bullet.position = bullet_orgin.global_position
			new_bullet.look_at(target.position)
			new_bullet.damage = damage
			new_bullet.life_span = life_span
			new_bullet.speed = speed
			new_bullet.status = status
			add_child(new_bullet)
		off_cooldown = false
		cooldown_timer.start()

func pick_target() -> Node2D:
	var target_distance : float = -1
	target = null
	for enemy in attack_area.get_overlapping_bodies():
		if enemy.is_in_group("enemy"):
			if hub.global_position.distance_to(enemy.global_position) < target_distance or target_distance == -1:
				target = enemy
				target_distance = hub.global_position.distance_to(target.global_position)
	return target
