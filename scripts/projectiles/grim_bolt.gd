extends Node2D
@export var SPEED = 400.0
var direction = Vector2.ZERO
var attack_data

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(attack_data)
	if body.has_method("add_effect"): #check for projectile effects
			for effect in attack_data.effects:
				body.add_effect(effect)
	queue_free()
func _ready():
	rotation = direction.angle()
func _physics_process(delta):
	position += direction.normalized() * SPEED * delta
