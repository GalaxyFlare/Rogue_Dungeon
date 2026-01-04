extends Node

var UPGRADES: Array = []

func get_all_upgrades() -> Array:
	return UPGRADES

func register_upgrade(upgrade: Resource) -> void:
	if upgrade in UPGRADES:
		return
	UPGRADES.append(upgrade)
