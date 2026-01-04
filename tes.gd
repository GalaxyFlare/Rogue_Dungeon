extends Node2D
var player

	
func _physics_process(delta: float) -> void:
	$AnimationPlayer.play("new_animation")
	if !player or !is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		if !player:
			return
	var direction = (player.global_position - global_position).normalized()
	var distance = (player.position - position).length()
	if direction.x > 0:
		$hol.scale.x = -1
	else:
		$hol.scale.x = 1
	print(direction)
