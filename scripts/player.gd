extends CharacterBody2D

var SPEED = 400.0
var Dashspeed = 5000
var dashready: bool = true
var is_attacking: bool = false
var health = 100
var damage_multiplier = 1.0
var knockback_multiplier = 1.0
var crit_multiplier = 1.0
var damagable_hitbox_o = ["lootbox", "swordenemy", "Wraith", "golem", "hitbox"]
var attackable = false
var body = null
var max_health = 100
var collected_upgrades = []
var sword_scene = preload("res://scenes/weapons/swordweap.tscn")
var current_weapon : Node = null
var taking_damage = false
var game_started = false
var player_dead = false
signal died
@onready var healthbar = $HUD/Healthbar
@onready var hurtbox = $hurtbox
func _ready():
	healthbar.max_value = max_health
	healthbar.value = health
	equip_weapon(sword_scene)
	$HUD.visible = false

func game_start():
	hurtbox.disabled = false
	heal(1000) # there is no way this is a permanent solution
	healthbar.max_value = max_health
	healthbar.value = health
	game_started = true
	player_dead = false
	$HUD.visible = true
	$"/root/UpgradeManager".acquired_upgrades.clear()

func game_stop():
	game_started = false
	$HUD.visible = false

func _physics_process(delta):
	if !game_started:
		return
	var directionh := Input.get_axis("left", "right")
	var directionv := Input.get_axis("up", "down")
	var dash := Input.is_action_just_pressed("Dash")
	if directionh < 0:
		$AnimatedSprite2D.flip_h = true
		$hurtbox.scale.x = -1
		$Weaponholder.scale.x = -1
	elif directionh > 0:
		$AnimatedSprite2D.flip_h = false
		$hurtbox.scale.x = 1
		$Weaponholder.scale.x = 1
	if directionh:
		velocity.x = directionh * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	if directionv:
		velocity.y = directionv * SPEED
	else:
		velocity.y = move_toward(velocity.y, 0, SPEED)
	
	#if dashready:
		#if Input.is_action_just_pressed("Dash"):
			#if  dash:
				#velocity.x = directionh * Dashspeed
				#velocity.y = directionv * Dashspeed
			#dashready = false
			#$Dashcooldown.start()
	if directionh != 0 or directionv != 0:
		$AnimationPlayer.play("move")
	else:
		$AnimationPlayer.play("standby")

	if Input.is_action_just_pressed("Attack"):
		if !taking_damage:
			velocity = Vector2.ZERO
		is_attacking = true
		if current_weapon:
			current_weapon.attack(damage_multiplier, knockback_multiplier, crit_multiplier)
	move_and_slide()
	if health <= 0:
		dead()
		#queue_free()

func dead():
	if !player_dead:
		hurtbox.disabled = true
		emit_signal("died")
		player_dead = true

func _on_dashcooldown_timeout():
	dashready = true

func take_damage(attack : Attackclass):
	taking_damage = true
	#if health - attack.damage <= 0:
		#apply_FatalSave_upgrade()
	health -= attack.damage
	velocity = (global_position - attack.attack_position).normalized()*attack.knockback
	healthbar.max_value = max_health
	healthbar.value = health
	taking_damage = false

func _on_attackcooldown_timeout():
	is_attacking = false

func _on_swordslash_area_entered(area):
	if area.name in damagable_hitbox_o:
		attackable = true
		body = area

func _on_swordslash_area_exited(area):
	if body == area:
		attackable = false
		body = null

func apply_health_upgrade():
	max_health +=50
	health +=50
	healthbar.max_value = max_health
	healthbar.value = health
func apply_speed_upgrade():
	SPEED += 20
func apply_cooldown_reduc():
	$Attack/attackcooldown.wait_time *= .9
func apply_damage_upgrade():
	damage_multiplier += 0.5
func apply_damage_reduc():
	var take_damage_function_behavior : Callable    #idkdkdkd
#func apply_FatalSave_upgrade():
	#var manager = get_node("/root/UpgradeManager")
	#if manager.fatal_save_off_cd:
		#clamp(health, 1 , max_health) 
		#manager.fatal_save_off_cd = false

func add_effect(effect: Effect):
	$EffectManager.add_effect(effect)

func equip_weapon(weapon : PackedScene):
	if current_weapon:
		current_weapon.queue_free()
		current_weapon = null
	current_weapon = weapon.instantiate()
	$Weaponholder.add_child(current_weapon)

func heal(amount: int) -> void:
	health = clamp(health + amount, 0, max_health)
	healthbar.value = health
