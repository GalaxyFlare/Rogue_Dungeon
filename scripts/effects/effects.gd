extends Resource
class_name Effect

@export var effect_name: String
@export var description: String
@export var duration : float
@export var tick_rate : float
@export var icon: Texture2D
@export var effect_value: float
@export var add_effect: Callable
var time_passed = 0

func apply_effect(target, effect : Effect):
	if effect.effect_name == "Burn":
		target.take_damage(effect.effect_value)
	#elif effect.effect_name == "Slowing":
		#target.SPEED = target.SPEED * effect_value
	#elif effect.effect_name == "Speed":
		#target.SPEED = target.SPEED * effect_value
	elif effect.effect_name == "Healing":
		var healing = effect_value
		target.health = clamp(target.health + healing, 0 ,target.max_health)
