extends CharacterBody2D

var SPEED = 150.0
var health = 125
var max_health = 125
var player = null
var player_attacked = false
var attack_off_cooldown = true
var can_damage = false
var taking_damage = false
signal died
enum State {
	STANDBY,
	CHASING,
	ATTACK,
}
var current_state = State.STANDBY
func _physics_process(delta):
	if !player:
		current_state = State.STANDBY
		$AnimationPlayer.play("standby")
		return
	var direction = (player.global_position - global_position).normalized()
	var distance = global_position.distance_to(player.global_position)
	if current_state != State.ATTACK:
		if direction.x > 0:
			$AnimatedSprite2D.flip_h = true
			$AttackArea.scale.x = -1
		else:
			$AnimatedSprite2D.flip_h = false
			$AttackArea.scale.x = 1
	match current_state:
		State.STANDBY: 
			$AnimationPlayer.play("standby")
			velocity = Vector2.ZERO #SAVE CLOUD BACKUP
			if attack_off_cooldown and player and $AttackArea.get_overlapping_bodies().has(player):
				current_state = State.ATTACK
			elif player and !attack_off_cooldown or $detection.get_overlapping_bodies().has(player):
				current_state = State.CHASING
		State.CHASING:
			$AnimationPlayer.play("chase")
			if !taking_damage:
				velocity = direction * SPEED
			if attack_off_cooldown and $AttackArea.get_overlapping_bodies().has(player):
				current_state = State.ATTACK
			taking_damage = false
		State.ATTACK:
			if !taking_damage:
				velocity = Vector2.ZERO
			attack()
	move_and_slide()
	if health <= 0:
		velocity = Vector2.ZERO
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


func _on_detection_body_exited(body):
	if body.is_in_group("player"):
		player = null
		current_state = State.STANDBY
		#var distance = global_position.distance_to(player.global_position)
		#if distance >= 100:
			#player = null
			#current_state = State.STANDBY

func _on_attacktimer_timeout():
	attack_off_cooldown = true

func attack():
	if player and attack_off_cooldown:
		player_attacked = false
		$AnimationPlayer.play("attack")
		attack_off_cooldown = false
		$Attacktimer.start()

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "attack":
		current_state = State.STANDBY

func damage():
	if !player or player_attacked:
		return
	var attack = Attackclass.new()
	attack.damage = 25
	attack.knockback = 750
	attack.attack_position = global_position
	if $AttackArea.get_overlapping_bodies().has(player):
		player.take_damage(attack)
		player_attacked = true
