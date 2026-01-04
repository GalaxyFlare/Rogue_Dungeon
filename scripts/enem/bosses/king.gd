extends CharacterBody2D
var SPEED = 50.0
var health = 450
var max_health = 450
var player_chase = false
@onready var player = get_tree().get_first_node_in_group("player")
var is_attacking = false
var attack_off_cooldown = true
var can_attack = false
var projectile_off_cooldown = true
var beam_off_cooldown = true
var knockback_attack_off_cooldown = true
var summon_off_cooldown = true
var taking_damage = false
var player_attacked = false
var allies_summoned = false
var beam_attack
signal died
enum State {
	STANDBY,
	CHASING,
	PROJECTILE,
	BEAM,
	KNOCKBACK_ATTACK,
	SUMMON
}

var current_state = State.STANDBY

func _physics_process(delta: float) -> void:
	if !player or !is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		if !player:
			current_state = State.STANDBY
			$AnimationPlayer.play("standby")
			return
	var direction = (player.global_position - global_position).normalized()
	var distance = global_position.distance_to(player.global_position)
	if current_state != State.KNOCKBACK_ATTACK or current_state != State.PROJECTILE:
		if direction.x >= 0:
			$body.scale.x = -1
			$scepterhold.scale.x = -1
		else:
			$scepterhold.scale.x = 1
			$body.scale.x = 1
	match current_state:
		State.STANDBY:
			velocity = Vector2.ZERO
			$AnimationPlayer.play("standby")
			if distance >= 201:
				current_state = State.CHASING
			elif (knockback_attack_off_cooldown and distance < 60) \
			or (projectile_off_cooldown and distance > 60) or summon_off_cooldown:
				attack_choose()
		State.CHASING:
			$AnimationPlayer.play("move")
			if !taking_damage:
				velocity = direction * SPEED
			if distance <= 200:
				current_state = State.STANDBY
			elif (knockback_attack_off_cooldown and distance < 60) \
			or (projectile_off_cooldown and distance > 60) or summon_off_cooldown:
				attack_choose()
			taking_damage = false
		State.KNOCKBACK_ATTACK:
			if player and knockback_attack_off_cooldown:
				velocity = Vector2.ZERO
				player_attacked = false
				$AnimationPlayer.play("knockback")
				knockback_attack_off_cooldown = false
				$knockbacktimer.start()
		State.PROJECTILE:
			if player and projectile_off_cooldown:
				if !taking_damage:
					velocity = Vector2.ZERO
				player_attacked = false
				$AnimationPlayer.play("projectile")
				projectile_off_cooldown = false
				$projectiletimer.start()
		State.BEAM:
			if player and projectile_off_cooldown:
				velocity = Vector2.ZERO
				$AnimationPlayer.play("beam")
				$beamtimer.start()
				if beam_attack and player:
					var dir = (player.global_position - global_position).angle()
					beam_attack.global_position = global_position
					beam_attack.rotation = dir
		State.SUMMON:
			if summon_off_cooldown and !allies_summoned:
				velocity = Vector2.ZERO
				$AnimationPlayer.play("summon")
				ally_summon()
				summon_off_cooldown = false
				$summontimer.start()
				allies_summoned = true
			else:
				attack_choose()
	move_and_slide()
	
	if health <= 0:
		emit_signal("died", self)
		queue_free()

func take_damage(attack: Attackclass):
	health -= attack.damage
	taking_damage = true
	velocity = (global_position - attack.attack_position).normalized()*.2*attack.knockback
	#damage_indicator.visible = true
	#hittimer.start()

func knockback_attack():
	var shockwave = preload("res://scenes/projectiles/king_shockwave.tscn").instantiate()
	shockwave.position = global_position 
	get_tree().current_scene.add_child(shockwave)

func _on_knockbacktimer_timeout() -> void:
	knockback_attack_off_cooldown = true

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "knockback":
		current_state = State.STANDBY
	if anim_name == "projectile":
		current_state = State.STANDBY
	if anim_name == "beam":
		current_state = State.STANDBY
	if anim_name == "summon":
		current_state = State.STANDBY


func _on_projectiletimer_timeout() -> void:
	projectile_off_cooldown = true

func projectile_attack():
	var projectile = preload("res://scenes/projectiles/grim_bolt.tscn")
	var num_projectiles = 3
	var spread_angle = deg_to_rad(60.0)
	if !player:
		return
	var main_direction = (player.global_position - global_position).normalized()
	var angle = main_direction.angle()
	var angle_step = spread_angle / max(num_projectiles - 1, 1)
	for i in range(num_projectiles):
		var projectile_attack = projectile.instantiate()
		projectile_attack.global_position = global_position
		# Offset angle for this projectile
		var angle_offset = -spread_angle / 2 + i * angle_step
		var final_angle = angle + angle_offset
		var direction = Vector2.RIGHT.rotated(final_angle)
		projectile_attack.global_position = global_position
		projectile_attack.direction = direction
		projectile_attack.attack_data = Attackclass.new()
		projectile_attack.attack_data.damage = 25
		projectile_attack.attack_data.knockback = 500
		
		get_tree().current_scene.add_child(projectile_attack)

func beam_start():
	if !beam_attack:
		var beam_attack = preload("res://scenes/projectiles/king_beam.tscn").instantiate()
		beam_attack.rotation = (player.global_position - global_position).angle()
		beam_attack.attack_data = Attackclass.new()
		beam_attack.global_position = global_position
		beam_attack.attack_data.damage = 3
		beam_attack.attack_data.knockback = 100
		get_tree().current_scene.add_child(beam_attack)
func beam_stop():
	if beam_attack and is_instance_valid(beam_attack):
		beam_attack.queue_free()
	beam_attack = null

func ally_summon():
	var summonables = [preload("res://scenes/enem/sentaxe.tscn"), preload("res://scenes/enem/sentientsword.tscn")]
	var positions = [
		Vector2(100, 0),
		Vector2(-100, 0),
		Vector2(0, 100),
	]
	for offset in positions:
		var enemy_scenes = summonables[randi() % summonables.size()]
		var enemy = enemy_scenes.instantiate()
		enemy.global_position = global_position + offset
		get_tree().current_scene.add_child(enemy)

func attack_choose():
	var choices = []
	var distance = global_position.distance_to(player.global_position)
	if knockback_attack_off_cooldown and distance < 60:
		choices.append(State.KNOCKBACK_ATTACK)
	if projectile_off_cooldown and distance > 60:
		choices.append(State.PROJECTILE)
	#if beam_off_cooldown:
		#choices.append(State.BEAM)
	if summon_off_cooldown and !allies_summoned:
		choices.append(State.SUMMON)
	
	if choices.size() > 0:
		current_state = choices[randi() % choices.size()]
	else:
		current_state = State.STANDBY# fallback if nothing available

func _on_beamtimer_timeout() -> void:
	beam_off_cooldown = true

func _on_summontimer_timeout() -> void:
	summon_off_cooldown = true
