extends Control

signal game_start_main_menu
func _on_play_pressed() -> void:
	emit_signal("game_start_main_menu")


func _on_quit_pressed() -> void:
	get_tree().quit()
