extends Area2D

@export var parent = get_parent()

func take_damage(attack : Attackclass):
	if parent:
		parent.take_damage(attack)
