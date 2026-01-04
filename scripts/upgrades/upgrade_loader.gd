
extends Node

func load_upgrades():
	var health_upgrade = preload("res://upgrades/health_upgrade.tres")
	health_upgrade.apply_upgrade = func(player): player.apply_health_upgrade()
	UpgradeLibrary.register_upgrade(health_upgrade)
	var damage_upgrade = preload("res://upgrades/damage_upgrade.tres")
	damage_upgrade.apply_upgrade = func(player): player.apply_damage_upgrade()
	UpgradeLibrary.register_upgrade(damage_upgrade)
	#var Cooldown_reduction = preload("res://upgrades/Cooldown_reduc_attack.tres")
	#Cooldown_reduction.apply_upgrade = func(player): player.apply_cooldown_reduc()
	#UpgradeLibrary.register_upgrade(Cooldown_reduction)
	var Speed_Upgrade = preload("res://upgrades/Speed_Upgrade.tres")
	Speed_Upgrade.apply_upgrade = func(player): player.apply_speed_upgrade()
	UpgradeLibrary.register_upgrade(Speed_Upgrade)
	#var Fatal_Save = preload("res://upgrades/Fatal_Save.tres")
	#Fatal_Save.apply_upgrade = func(player): player.apply_FatalSave_upgrade()
	#UpgradeLibrary.register_upgrade(Fatal_Save)
