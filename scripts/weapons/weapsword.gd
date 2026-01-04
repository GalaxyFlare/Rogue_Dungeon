extends Node2D
@export var damage: int = 35
@export var knockback: float = 3
@export var crit_chance: float = 10
var attack_ended = true
var d_mult = 1.0
var k_mult = 1.0
var c_mult = 1.0

func _ready() -> void:
	$pivot/Area2D/CollisionShape2D.disabled = true

func attack(damage_multiplier: float, knockback_multiplier: float, crit_multiplier: float):
	if !attack_ended:
		return
	attack_ended = false
	$AnimationPlayer.play("swing")
	d_mult = damage_multiplier
	k_mult = knockback_multiplier
	c_mult = crit_multiplier

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "swing":
		attack_ended = true

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		var attack = Attackclass.new()
		attack.damage = damage * d_mult
		attack.knockback = knockback * k_mult
		attack.critical_hit_chance = crit_chance * c_mult
		attack.attack_position = global_position
		body.take_damage(attack)
	elif body.get_parent().has_method("take_damage"):
		var attack = Attackclass.new()
		attack.damage = damage * d_mult
		attack.knockback = knockback * k_mult
		attack.critical_hit_chance = crit_chance * c_mult
		attack.attack_position = global_position
		body.get_parent().take_damage(attack)
