extends Node2D
@export var health : float= 100
#@export var max_health = 100


func _ready():
	#health = max_health
	pass
func take_damage(damage_amount):
	health -= damage_amount
	if health <= 0:
		get_parent().die()

func restore_health(heal_amount):
	health += heal_amount
