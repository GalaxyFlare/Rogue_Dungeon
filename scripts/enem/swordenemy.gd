extends Node2D
var SPEED = 20
var damagereach = false
var velocity = Vector2.ZERO
var randomnum
var player = null
var player_chase = false
var health = 100
var detection_range_increase = false


#enum {
	#STANDBY,
	#HIT,
	#CHASE,
	#ATTACK,
#}
#var state = STANDBY
func move(target, delta):
	var direction = (target - global_position).normalized()
	var desired_velocity = direction * SPEED
	var steering = (desired_velocity - velocity) * delta * 2.5
	velocity += steering
func ready(): 
	player = get_tree().current_scene.get_node("player")
	print("defr")
	
func take_damage(amount):
	health -= amount
func _physics_process(delta):
	#match state:
		#STANDBY:
	if player_chase:
		position += (player.position - position)/SPEED
		if(player.position.x - position.x) < 0:
			$AnimatedSprite2D.flip_h = false
		else:
			$AnimatedSprite2D.flip_h = true
		#else:
		#position = (global.position - position)/SPEED
	#if damagereach:
		#if area.is_in_group("damageablehitbox"):
			#area.take_damage(20)
		#print("L")
	if health <= 0:
			var pulsecannon = Item.new() # Instantiate the base class
			pulsecannon.item_name = "Pulsecannon"
			pulsecannon.item_description = "A delicious fruit"
			pulsecannon.sprite_path = "res://sprites/pulsecannon.png"
			add_child(pulsecannon)
	
	

#func get_circle_position(random):
	#var kill_circle_centre = player.global_position
	


func attack():
	$attackcooldown.start()
	take_damage(20)

func _on_attackcooldown_timeout():
	pass 



func _on_detection_body_entered(body):
	player = body
	player_chase = true

func _on_detection_body_exited(body):
	player = null
	player_chase = false
	detection_range_increase = true
	#if detection_range_increase:
		#$Detectioncooldown.start()
	

func _on_attackradius_body_entered(body):
	player = body
	damagereach = true
	
	
func _on_attackradius_body_exited(body):
	player = null
	damagereach = false
