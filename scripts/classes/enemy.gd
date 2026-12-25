class_name Enemy extends CharacterBody2D

signal damage_taken
signal died
signal healed
signal damage_delt

@export var stats : EnemyStats

@export_group("Setup Nodes")
@export var status_bus : StatusBus
@export var base_sprite: AnimatedSprite2D
@export var attack_area: Area2D
@export var attack_cooldown: Timer
@export var heal_anim : AnimatedSprite2D
@export var collider : CollisionShape2D

var base_modulate : Color = Color.WHITE
	
var health : float:
	set(value):
		health = value
		health_bar.update(health)
		
		if health <= 0:
			died.emit()
			death()

@export var health_bar : HealthBar

var damage : float
var speed : float
var flip : bool = false
var flip_timer : Timer = Timer.new()
var is_dead : bool = false

func _ready() -> void:
	health = stats.max_health
	speed = stats.speed
	damage = stats.damage
	health_bar.set_max_health(stats.max_health)
	
	attack_cooldown.wait_time = stats.attack_speed
	
	status_bus.status_changed.connect(update_stats)
	status_bus.deathrattle_finished.connect(func(): queue_free())
	
	flip_timer.one_shot = true
	flip_timer.wait_time = 1
	flip_timer.name = "flip timer"
	add_child(flip_timer)
	
	if flip:
		flip_sprites()
		
func flip_sprites() -> void:
	speed *= -1
	attack_area.position.x *= -1
	base_sprite.flip_h = flip
		
func _physics_process(delta: float) -> void:
	if is_dead:
		return
		
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		velocity.y = 0
	
	# check for targets
	if not attack_area.get_overlapping_bodies().is_empty():
		idle()
	else:
		walk()
	
	if is_on_wall():
		check_direction()
	
	move_and_slide()

func idle() -> void:
	attack()
	velocity.x = 0

func walk() -> void:
	velocity.x = speed

func attack() -> void:
	# check if can attack 
	if not attack_cooldown.is_stopped() or is_dead:
		return
		
	for target in attack_area.get_overlapping_bodies():
		# check if target is valid
		if target.is_in_group("ally"):
			damage_delt.emit(await DH.attack(target, self, stats.status))
			attack_cooldown.start()
			break

func take_damage(dmg : float) -> float:
	var adjusted_dmg : float = status_bus.get_mutation("take_damage", dmg)
	health -= adjusted_dmg
	damage_taken.emit(adjusted_dmg)
	
	base_sprite.modulate = Color.CRIMSON
	await get_tree().create_timer(.1).timeout
	base_sprite.modulate = base_modulate
	
	return adjusted_dmg
	
func death() -> void:
	collider.set_deferred("disabled", true)
	is_dead = true
	status_bus.do_deathrattle()

func heal(hp : float) -> void:
	var adjusted_hp : float = status_bus.get_mutation("heal", hp)
	
	if health + adjusted_hp >= stats.max_health:
		healed.emit(stats.max_health - health)
		health = stats.max_health
	else:
		health += adjusted_hp
		healed.emit(adjusted_hp)
	
	if not heal_anim.is_playing():
		heal_anim.play("default")

func check_direction() -> void:
	if flip_timer.is_stopped():
		flip = !flip
		flip_sprites()
		flip_timer.start()

func update_stats() -> void:
	health = status_bus.get_mutation("health", health)
	speed = status_bus.get_mutation("speed", stats.speed)
	damage = status_bus.get_mutation("damage", stats.damage)
	attack_cooldown.wait_time = status_bus.get_mutation("attack_speed", stats.attack_speed)
