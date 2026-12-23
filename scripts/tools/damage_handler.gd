extends Node

func attack(reciever : Node, attacker : Node, status_scenes: Array[PackedScene] = []) -> float:
	if reciever == null or attacker == null:
		print("null value")
		return 0.0
	
	if not reciever.has_method("take_damage"):
		print("invalid target: no take damage")
		return 0.0
	
	if not status_scenes.is_empty() and reciever.get("status_bus"):
		for new_status in status_scenes:
			if new_status.instantiate() is Status:
				reciever.status_bus.add_status(new_status.instantiate())

	
	
	return await reciever.take_damage(attacker.damage)

func direct_attack(reciever : Node, damage : float, status_scenes: Array[PackedScene] = []) -> float:
	var attacker = Enemy.new()
	attacker.damage = damage
	attacker.name = "temp_attacker_node"
	
	return await attack(reciever, attacker, status_scenes)
