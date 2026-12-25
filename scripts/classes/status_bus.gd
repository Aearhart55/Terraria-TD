class_name StatusBus extends Node2D

signal status_changed
signal deathrattle_finished

@export var parent : Node2D

var active_status : Array[Status]
var parent_traits : Dictionary[String, bool] = {
	"health" : false,
	"damage" : false,
	"speed" : false,
	"attack_speed" : false,
	"passive_heal_value" : false,
	"passive_heal_rate" : false
}

func _ready() -> void:
	for key in parent_traits:
		if parent.get(key) != null:
			parent_traits[key] = true
	
func has_status(new_status : Status) -> bool:
	for stat in active_status:
		if new_status.tag == stat.tag:
			return true
	return false

func has_status_tag(new_status : String) -> bool:
	for stat in active_status:
		if new_status == stat.tag:
			return true
	return false

func get_status(new_status : Status) -> Status:
	var status : Status = null
	for stat in active_status:
		if new_status.tag == stat.tag:
			status = stat
	return status
	
func get_status_tag(new_status : String) -> Status:
	var status : Status = null
	for stat in active_status:
		if new_status == stat.tag:
			status = stat
	return status
	
func add_status(new_status : Status) -> bool:
	var stat_added : bool = false
	if has_status(new_status):
		get_status(new_status).reset_status()
		stat_added = true
	elif check_mutators(new_status):
		call_deferred("add_child", new_status)
		active_status.append(new_status)
		new_status.status_bus = self
		new_status.start()
		status_changed.emit()
		stat_added = true
	return stat_added
	
func check_mutators(new_status : Status) -> bool:
	for mutation in new_status.get_mutators():
		if parent_traits[mutation]:
			return true
	return false

func remove_status(new_status : Status) -> bool:
	if not has_status(new_status):
		return false
	
	active_status.erase(new_status)
	status_changed.emit()
	
	return true

func call_status_timeout(new_status : Status) -> bool:
	if not has_status(new_status):
		return false
	
	new_status._on_status_timer_timeout()
	return true

func get_mutation(key : String, value):
	var new_value = value
	for status in active_status:
		new_value = status.get_mutation(key, new_value, value)
	return new_value

func do_deathrattle() -> void:
	for stat in active_status:
		await stat.get_mutation("deathrattle", null, null)
		
	deathrattle_finished.emit()
