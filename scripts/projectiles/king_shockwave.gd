extends Node2D
var player_attacked = false

func _ready() -> void:
	$AnimationPlayer.play("shockwave")
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shockwave":
		queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and !player_attacked:
		var attack = Attackclass.new()
		attack.damage = 45
		attack.knockback = 2500
		attack.attack_position = global_position
		body.take_damage(attack)
		player_attacked = true
