extends CharacterBody2D
@export var health = 50
@export var max_health = 30
var player = null
@export var SPEED = 100
var warping: bool = false
var can_warp = true
var within_warp_distance = false
var attack_off_cooldown = true
var taking_damage = false
var player_attacked = false
signal died

enum State {
	STANDBY,
	CHASE, 
	WARPING,
	ATTACK
	}
var current_state = null

func _ready():
	$hitbox/CollisionShape2D.disabled = true
	velocity = Vector2.ZERO
	$AnimationPlayer.play("appearance")
	$hitbox/CollisionShape2D.disabled = false
	current_state = null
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
			$AnimatedSprite2D.play("standby")
			velocity = Vector2.ZERO
			if player:
				current_state = State.CHASE
		State.CHASE:
			if attack_off_cooldown and $AttackArea.get_overlapping_bodies().has(player):
				current_state = State.ATTACK
			elif distance > 30 and !taking_damage:
				velocity = direction * SPEED
			#if (player.position - position).length() >= 50:
					#current_state = State.Warping
			taking_damage = false
		State.WARPING:
			can_warp = false
			velocity = Vector2.ZERO
			$WarpAnimation.start()
			$WarpTimer.start()
			$WarpTimer/WarpCooldown.start()
		State.ATTACK:
			if !taking_damage: 
				velocity = Vector2.ZERO
			attack()
	move_and_slide()
	
	if health <= 0:
		velocity = Vector2.ZERO
		emit_signal("died", self)
		queue_free()


func _on_warp_timer_timeout():
	warping = false
	current_state = State.CHASE
func take_damage(attack : Attackclass):
	health -= attack.damage
	taking_damage = true
	velocity = (global_position - attack.attack_position).normalized()*attack.knockback

func _on_warp_cooldown_timeout():
	can_warp = true
	current_state = State.CHASE


func _on_detection_body_entered(body):
	if body.is_in_group("player"):
		player = body
		current_state = State.CHASE


func _on_detection_body_exited(body):
	if body == player:
		player = null
		current_state = State.STANDBY


func _on_attackcooldown_timeout():
	attack_off_cooldown = true

func attack():
	if player and attack_off_cooldown:
		player_attacked = false
		$AnimationPlayer.play("attack")
		$Attackcooldown.start()
		attack_off_cooldown = false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "attack":
		current_state = State.STANDBY
	if anim_name == "appearance":
		current_state = State.STANDBY

func damage():
	if !player or player_attacked:
		return
	var attack = Attackclass.new()
	attack.damage = 25
	attack.knockback = 500
	attack.attack_position = global_position
	if $AttackArea.get_overlapping_bodies().has(player):
		player.take_damage(attack)
		player_attacked = true
