extends TextureButton

func _ready():
	if not OS.has_feature("mobile"):
		visible = false
	modulate.a = 0.2

func _on_button_down() -> void:
	Input.action_press("Attack")
	modulate.a = .4


func _on_button_up() -> void:
	Input.action_release("Attack")
	modulate.a = .2
