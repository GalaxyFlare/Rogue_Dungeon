extends Area2D

@export var SPEED = 400.0
var direction = Vector2.ZERO
var attack_data

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))
	rotation = direction.angle()
func _physics_process(delta):
	position += direction.normalized() * SPEED * delta

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.take_damage(attack_data)
	if body.has_method("add_effect"):
			for effect in attack_data.effects:
				body.add_effect(effect)
	queue_free()
