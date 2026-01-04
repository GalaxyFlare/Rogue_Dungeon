extends Node2D

#var upgrades = [
	#preload("res://upgrades/health_upgrade.tres"),
	#preload("res://upgrades/speed_boost.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/damage_upgrade.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#preload("res://upgrades/double_jump.tres"),
	#]

func _ready():
	#for u in upgrades:
		#UpgradeLibrary.register_upgrade(u)
	
	
	UpgradeLoader.load_upgrades()



func _process(delta: float) -> void:
	pass
