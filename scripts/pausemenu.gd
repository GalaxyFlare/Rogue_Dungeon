extends Control
var paused : bool = false

func _ready() -> void:
	visible = false

func _on_resume_pressed() -> void:
	visible = false
	get_tree().paused = false
	$ColorRect.visible = false


func _on_quit_pressed() -> void:
	get_tree().quit()

func pause():
	visible = true
	get_tree().paused = true
	$ColorRect.visible = true

func resume():
	visible = false
	get_tree().paused = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and get_tree().paused == false:
		pause()
	elif event.is_action_pressed("pause") and get_tree().paused == true:
		resume()


func _on_restart_pressed() -> void:
	resume()
	var game  = get_tree().get_first_node_in_group("game_global")
	game.restart_or_retry_game()
