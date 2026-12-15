class_name Stage extends Node

signal hub_changed
signal win_signal(String)

@export var hub : StaticBody2D:
	set(value):
		hub = value
		hub_changed.emit()
@export var player : CharacterBody2D
@export var ui : UI
@export var spawner : Node

@export var next_stage : String = "start"

var income_timer := Timer.new()

func _ready() -> void:
	win_signal.connect(ui.level_won)
	spawner.win_signal.connect(level_won)
	
	income_timer.wait_time = Global.player_income_interval
	income_timer.timeout.connect(func(): Global.player_cash += Global.player_income_value)
	add_child(income_timer)
	income_timer.start()
	
func level_won() -> void:
	win_signal.emit(next_stage)
