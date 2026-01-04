extends CharacterBody2D

var SPEED = 50.0
var health = 125
var max_health = 125
var player_chase = false
var player = null
var is_attacking = false
var attack_off_cooldown = true
var can_attack = false
var attack_1_off_cooldown = true
var attack_2_off_cooldown = true
var taking_damage = false
signal died
@onready var projectile = preload("res://scenes/projectiles/ice_spike.tscn")
enum State {
	STANDBY,
	CHASING,
	RUNNING,
	ATTACK1,
	ATTACK2
}
var current_state = State.STANDBY
func _physics_process(delta):
	if !player:
		return
	var direction = (player.global_position - global_position).normalized()
	var distance = (player.position - position).length()
	match current_state:
		State.STANDBY:
			velocity = Vector2.ZERO #SAVE CLOUD BACKUP
			if player and distance > 120:
				current_state = State.CHASING
			if player and distance <= 70:
				current_state = State.RUNNING
			if player and attack_1_off_cooldown:
				current_state = State.ATTACK1
		State.CHASING:
			if attack_1_off_cooldown: 
				current_state = State.ATTACK1
			elif distance <= 20:
				current_state = State.RUNNING
			elif !taking_damage:
				velocity = -direction * SPEED
		State.RUNNING:
			if attack_1_off_cooldown:
				current_state = State.ATTACK1
			elif distance > 40:
				current_state = State.CHASING
			elif !taking_damage:
				velocity = direction * SPEED
		State.ATTACK1:
			attack_1()
		State.ATTACK2:
			attack_2()
	move_and_slide()
	
	if health <= 0:
		emit_signal("died", self)
		queue_free()

func take_damage(attack: Attackclass):
	health -= attack.damage
	taking_damage = true
	velocity = (global_position - attack.attack_position).normalized()*attack.knockback
	#damage_indicator.visible = true
	#hittimer.start()


func _on_detection_body_entered(body):
	if body.is_in_group("player"):
		player = body
		current_state = State.ATTACK1


func _on_detection_body_exited(body):
	if body == player:
		player = null
		current_state = State.STANDBY


func _on_attacktimer_1_timeout():
	attack_1_off_cooldown = true

func attack_1():
	var direction = (player.global_position - global_position).normalized()
	var distance = (player.position - position).length()
	var projectile_attack = projectile.instantiate()
	projectile_attack.global_position = global_position
	projectile_attack.direction = direction
	projectile_attack.attack_data = Attackclass.new()
	projectile_attack.attack_data.damage = 15
	projectile_attack.attack_data.knockback = 100
	projectile_attack.attack_data.attack_position = global_position
	var effect = Effect.new()
	effect.effect_name = "Slowing"
	effect.duration = 3.0
	effect.tick_rate = 1.0
	effect.effect_value = .75
	projectile_attack.attack_data.effects.append(effect)
	get_tree().current_scene.add_child(projectile_attack)
	$Attacktimer1.start()
	velocity = Vector2.ZERO
	current_state = State.STANDBY
	attack_1_off_cooldown = false
func attack_2():
	var direction = (player.global_position - global_position).normalized()
	var distance = (player.position - position).length()
	var projectile_attack = projectile.instantiate()
	projectile_attack.global_position = global_position
	projectile_attack.direction = direction
	projectile_attack.attack_data = Attackclass.new()
	projectile_attack.attack_data.damage = 15
	projectile_attack.attack_data.knockback = 100
	projectile_attack.attack_data.attack_position = global_position
	var effect = Effect.new()
	effect.effect_name = "Slowing"
	effect.duration = 3.0
	effect.tick_rate = 1.0
	effect.effect_value = .75
	projectile_attack.attack_data.effects.append(effect)
	get_parent().add_child(projectile_attack)
	$Attacktimer1.start()
	velocity = Vector2.ZERO
	current_state = State.STANDBY
