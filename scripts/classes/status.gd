class_name Status extends AnimatedSprite2D

@export var duration : float
@export var tag : String

var parent : Node

var status_timer : Timer = Timer.new()

func start() -> void:
	parent.active_status.append(self)
	
	add_child(status_timer)
	status_timer.wait_time = duration
	status_timer.timeout.connect(_on_status_timer_timeout)
	status_timer.call_deferred("start")
	
func reset_status() -> void:
	status_timer.start()

func _on_status_timer_timeout() -> void:
	parent.active_status.erase(self)
	queue_free()
