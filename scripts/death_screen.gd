extends Control



func _on_retry_pressed() -> void:
	get_parent().get_parent().restart_or_retry_game()


func _on_quit_pressed() -> void:
	get_tree().quit()
