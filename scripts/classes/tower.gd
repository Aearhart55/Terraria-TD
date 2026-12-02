class_name Tower extends Sprite2D

@export_enum("Closest", "Status", "Lowest") var firing_mode : int
@export var stats : TowerStats
var cooldown: float
var damage : float
var speed : float
var status : Array[PackedScene]
var bullet_life_span : float

func _ready() -> void:
	cooldown = stats.cooldown
	damage = stats.damage
	speed = stats.speed
	status = stats.status
	bullet_life_span = stats.bullet_life_span
