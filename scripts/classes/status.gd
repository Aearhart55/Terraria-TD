@abstract
class_name Status extends AnimatedSprite2D

@export var duration : float
@export var tag : String

var status_bus : StatusBus

var status_timer : Timer = Timer.new()

func start() -> void:
	add_child(status_timer)
	status_timer.wait_time = duration
	status_timer.timeout.connect(_on_status_timer_timeout)
	status_timer.call_deferred("start")
	
func reset_status() -> void:
	status_timer.start()

func _on_status_timer_timeout() -> void:
	status_bus.remove_status(self)
	queue_free()

func get_mutation(key : String, value, _base_value):
	match key:
		_:
			return value

@abstract func get_mutators() -> Array[String]
