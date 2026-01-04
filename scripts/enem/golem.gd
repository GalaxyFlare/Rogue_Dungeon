extends CharacterBody2D

@export var health = 350
@export var max_health = 350
@export var SPEED = 20.0
var player_chase = false
var player = null
var attack_off_cooldown = true
@onready var damage_indicator = $AnimatedSprite2D/ColorRect
@onready var hittimer = $AnimatedSprite2D/ColorRect/hittimer
#var texture_size = AnimatedSprite2D.texture.get_size()
var current_state = State.STANDBY
var player_attacked = false
signal died
enum State {
	STANDBY,
	CHASING,
	ATTACK
}

func _ready():
	damage_indicator.visible = false


func _physics_process(delta):
	if !player:
		current_state = State.STANDBY
		#$AnimationPlayer.play()
		return
	var direction = (player.global_position - global_position).normalized()
	var distance = (player.position - position).length()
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
			velocity = Vector2.ZERO
			if attack_off_cooldown and player and $AttackArea.get_overlapping_bodies().has(player):
				current_state = State.ATTACK
			elif !attack_off_cooldown and $detection.get_overlapping_bodies().has(player):
				current_state = State.CHASING
		State.CHASING:
			$AnimationPlayer.play("chasing")
			velocity = direction * SPEED
			if distance <= 70 and attack_off_cooldown and $AttackArea.get_overlapping_bodies().has(player):
				current_state = State.ATTACK
		State.ATTACK:
			velocity = Vector2.ZERO
			attack()
	move_and_slide()
	
	if health <= 0:
		velocity = Vector2.ZERO
		emit_signal("died", self)
		queue_free()

func take_damage(attack: Attackclass):
	health -= attack.damage
	damage_indicator.visible = true
	hittimer.start()

func _on_detection_body_entered(body):
	if body.is_in_group("player"):
		player = body
		current_state = State.CHASING

func _on_detection_body_exited(body):
	if body == player:
		player = null
		current_state = State.STANDBY

func _on_hittimer_timeout():
	damage_indicator.visible = false

func _on_attack_cooldown_timeout():
	attack_off_cooldown = true

func attack():
	if player and attack_off_cooldown:
		player_attacked = false
		$AnimationPlayer.play("attack")
		attack_off_cooldown = false
		$"attack cooldown".start()

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "attack":
		current_state = State.STANDBY

func damage():
	if !player or player_attacked:
		return
	var attack = Attackclass.new()
	attack.damage = 35
	attack.knockback = 1000
	attack.attack_position = global_position
	if $AttackArea.get_overlapping_bodies().has(player):
		player.take_damage(attack)
		player_attacked = true
