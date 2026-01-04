extends Area2D

@export var upgrade: Upgrade  # Drag a .tres file in the editor


func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))
	if upgrade and upgrade.icon and $Sprite2D:
		apply_icon($Sprite2D, upgrade.icon)
func _on_body_entered(body):
	if body.is_in_group("player") and upgrade:
		UpgradeManager.apply_upgrade(upgrade, body)
		queue_free() 

func apply_icon(sprite: Sprite2D, icon: Texture2D, size: float = 0.5):
	sprite.texture = icon
	sprite.scale = Vector2(size, size)
