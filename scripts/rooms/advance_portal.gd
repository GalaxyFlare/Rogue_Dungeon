extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.name == "player":
		var fade = get_tree().get_first_node_in_group("fadelayer")
		var room_gen = get_tree().get_first_node_in_group("room_gen")
		await fade.fade_out()
		if room_gen:
			room_gen.call_deferred("advance_floor")
		await fade.fade_in()
