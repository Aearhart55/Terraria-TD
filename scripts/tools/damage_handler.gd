extends Node

func attack(reciever : Node, attacker : Node, status_scenes: Array[PackedScene] = []) -> float:
	if reciever == null or attacker == null:
		print("null value")
		return 0.0
	
	if not reciever.has_method("take_damage"):
		print("invalid target: no take damage")
		return 0.0
	
	var final_damage : float = attacker.damage
	var active_status : Array[Status] = reciever.active_status
	
	if not status_scenes.is_empty():
		var status : Array[Status] = []
		for new_status in status_scenes:
			if new_status.instantiate() is Status:
				status.append(new_status.instantiate())
		
		if not active_status:
			for new_status : Status in status:
				new_status.parent = reciever
				reciever.call_deferred("add_child", new_status)
				new_status.start()
				active_status = reciever.active_status
		
		else:	
			var is_matching_status : bool = false	
			for new_status : Status in status:
				is_matching_status = false
				for current_status : Status in active_status:
					if current_status.tag == new_status.tag:
						is_matching_status = true
						current_status.reset_status()
						
				if not is_matching_status:
					new_status.parent = reciever
					reciever.call_deferred("add_child", new_status)
					new_status.start()
					
	if active_status:
		for current_status in active_status:
			match current_status.tag:
				"slow_status":
					pass

	reciever.take_damage(final_damage)
	
	return final_damage

func direct_attack(reciever : Node, damage : float, status_scenes: Array[PackedScene] = []) -> float:
	var attacker = Enemy.new()
	attacker.damage = damage
	attacker.name = "temp_attacker_node"
	
	return attack(reciever, attacker, status_scenes)
