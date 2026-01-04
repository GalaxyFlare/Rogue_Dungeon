extends Node2D

var active_effects : Array = []


func _process(delta):
	for effect in active_effects:
		effect.time_passed += delta
		if effect.time_passed >= effect.tick_rate:
			effect.time_passed = 0
			effect.apply_effect(owner, effect)
			effect.duration -= effect.tick_rate
		if effect.duration <= 0 and effect in active_effects:
			if effect.effect_name in ["Slowing", "Speed"] and effect.has_meta("original_speed"):
				owner.SPEED = effect.get_meta("original_speed")
			active_effects.erase(effect)
		else:
			pass

func add_effect(effect: Effect):
	for e in active_effects:
		if e.effect_name == effect.effect_name:
			e.duration = effect.duration
			e.tick_rate = effect.tick_rate
			e.effect_value = effect.effect_value
			return
	var copy = effect.duplicate()
	if copy.effect_name in ["Slowing","Speed"]:
		if not copy.has_meta("original_speed"):
			copy.set_meta("original_speed", owner.SPEED)
		owner.SPEED *= copy.effect_value
	active_effects.append(copy)
