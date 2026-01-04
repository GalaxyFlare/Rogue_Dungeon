extends CanvasLayer

@onready var animation = $AnimationPlayer
@onready var fade = $fadelay
func _ready() -> void:
	fade.visible = false

func fade_out(): #function has been misnamed
	fade.visible = true
	animation.play("fadein")
	await animation.animation_finished

	await get_tree().process_frame

func fade_in(): #function has been misnamed
	animation.play("fadeout")
	await animation.animation_finished
	fade.visible = false
