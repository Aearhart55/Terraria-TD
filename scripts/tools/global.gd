extends Node

enum wave_types {RANDOM, BURST, EVEN, ONE}
enum enemies {BIG_SLIME, ZOMBIE, SKELETON, DEMON, SLIME, BAT, KING_SLIME}

var player_income_value : int = 1
var player_income_interval : float = 5

var player_cash : int:
	set(value):
		player_cash = value
		Signals.money_changed.emit(player_cash)
	
