extends Control


func _on_replay_pressed() -> void:
	var game  = get_tree().get_first_node_in_group("game_global")
	game.restart_or_retry_game()


func _on_exit_pressed() -> void:
	get_tree().quit()
