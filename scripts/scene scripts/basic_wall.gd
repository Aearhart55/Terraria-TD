extends StaticBody2D

signal damage_taken
signal died
signal healed

@export var health_bar : HealthBar
@export var sprite : AnimatedSprite2D
@export var heal_anim : AnimatedSprite2D
@export var passive_heal_timer : Timer
@export var base_passive_heal_value : float = 0.5
@export var passive_heal_rate : float = 1
@export var status_bus : StatusBus
@export var collider : CollisionShape2D
@export var interaction_area : InteractionArea
@export var cost : int

@export var max_health : float = 20.0
var health : float:
	set(value):
		health = value
		health_bar.update(health)
		
		if health <= 0:
			died.emit()
			death()

var passive_heal_value : float

func _ready() -> void:
	health = max_health
	health_bar.set_max_health(max_health)
	passive_heal_value = base_passive_heal_value
	
	passive_heal_timer.wait_time = passive_heal_rate
	passive_heal_timer.timeout.connect(func(): heal(passive_heal_value))

	status_bus.status_changed.connect(update_stats)
	
func take_damage(dmg : float) -> float:
	var adjusted_dmg : float = status_bus.get_mutation("take_damage", dmg)
	health -= adjusted_dmg
	damage_taken.emit(adjusted_dmg)
	
	passive_heal_timer.start()
	
	sprite.modulate = Color.CRIMSON
	await get_tree().create_timer(.1).timeout
	sprite.modulate = Color.WHITE
	
	return adjusted_dmg

func death() -> void:
	sprite.play("broken")
	collider.set_deferred("disabled", true)

func fully_healed() -> void:
	sprite.play("active")
	collider.set_deferred("disabled", false)

func heal(hp : float) -> void:
	var adjusted_hp : float = status_bus.get_mutation("heal", hp)
	
	if health + adjusted_hp >= max_health:
		healed.emit(max_health - health)
		health = max_health
		passive_heal_timer.stop()
		fully_healed()
	else:
		health += adjusted_hp
		healed.emit(adjusted_hp)
	
	if not heal_anim.is_playing():
		heal_anim.play("default")

func update_stats() -> void:
	health = status_bus.get_mutation("health", health)
	passive_heal_timer.wait_time = status_bus.get_mutation("passive_heal_rate", passive_heal_rate)
	passive_heal_value = status_bus.get_mutation("passive_heal_value", base_passive_heal_value)

func bought() -> void:
	if Global.player_cash > cost and not Settings.towers_no_cost:
		return
	
	Global.player_cash -= cost
	collider.set_deferred("disabled", false)
	sprite.play("active")
	interaction_area.disable()
	health_bar.show()
