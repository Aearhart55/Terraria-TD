class_name Tower extends Sprite2D

@export_enum("Closest", "Status", "Lowest") var firing_mode : int
@export var cooldown: float
@export var damage : float
@export var speed : float
@export var status : Array[PackedScene] = []
@export var bullet_life_span : float
