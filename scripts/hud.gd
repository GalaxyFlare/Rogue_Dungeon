extends CanvasLayer

@export var pause_menu_scene: PackedScene = preload("res://scenes/pausemenu.tscn")
var pause_menu_instance: Node

func _on_pausebutton_pressed() -> void:
	if not pause_menu_instance:
		pause_menu_instance = pause_menu_scene.instantiate()
		add_child(pause_menu_instance)
	
	pause_menu_instance.visible = true
	
	if pause_menu_instance.has_method("pause"):
		pause_menu_instance.call_deferred("pause")
