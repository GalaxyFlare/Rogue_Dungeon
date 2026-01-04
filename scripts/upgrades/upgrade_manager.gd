extends Node2D

var acquired_upgrades: Array[Upgrade] = []

func apply_upgrade(upgrade: Upgrade, player):
	if upgrade and upgrade.apply_upgrade:
		upgrade.apply_upgrade.call(player)
		acquired_upgrades.append(upgrade)

func reset_upgrades():
	acquired_upgrades.clear()

var fatal_save_cd := 5.0
var fatal_save_off_cd = true

func _process(delta: float) -> void:
	if !fatal_save_off_cd:
		fatal_save_cd -= delta
	if fatal_save_cd <= 0:
		fatal_save_off_cd = true
