extends Node2D

@onready var area = $Area2D
@onready var dmg_timer = $Timer
var attack_data
var targets = []

func _ready():
	dmg_timer.start()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if !targets.has(body):
			targets.append(body)

func _on_area_2d_body_exited(body: Node2D) -> void:
	targets.erase(body)

func _on_timer_timeout() -> void:
	for body in targets:
		if is_instance_valid(body):
			body.take_damage(attack_data)
