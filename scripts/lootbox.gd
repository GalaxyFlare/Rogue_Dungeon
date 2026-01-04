extends Node2D
var health = 10
var chest_opened = preload("res://sprites/silverchestopen.png")
var fade_speed = 4
var is_fading = false

@onready var lootbox = $Chest
@onready var damage_indicator = $Chest/ColorRect
@onready var hittimer = $Chest/ColorRect/hittimer
@onready var fadetimer = $fadetimer
@export var pickup: PackedScene
@export var available_weapons: Array[PackedScene] = []  
var spawned_upgrade = false
@export var health_orb_scene: PackedScene

var loot_weights = {
	"health_orb": 50,  
	"upgrade":    50,
	"weapon":     0
}

func _ready():
	damage_indicator.visible = false



func _process(delta: float):
	if health <= 0 and !spawned_upgrade:
		spawned_upgrade = true
		lootbox.texture = chest_opened
		fadetimer.start()
		spawn_upgrade()
		$hitbox/CollisionShape2D.disabled = true
	
	if is_fading:
		lootbox.modulate.a -= fade_speed * delta
		if lootbox.modulate.a <= 0:
			queue_free()

func take_damage(attack: Attackclass):
	health -= attack.damage
	damage_indicator.visible = true
	hittimer.start()


func _on_hittimer_timeout():
	damage_indicator.visible = false


func _on_fadetimer_timeout():
	is_fading = true


func spawn_upgrade():
		# Get player (needed for upgrade status)
	var player := get_tree().get_first_node_in_group("player")
	if not player:
		return

	#list of possible loot
	var possible := []

	# only adds upgrades that the player doesn't own yet
	var upgrades: Array = []
	for u in UpgradeLibrary.get_all_upgrades():
		# checks if the player already has this Upgrade resource
		if u not in UpgradeManager.acquired_upgrades:
			upgrades.append(u)
	var weapons := available_weapons.duplicate()

	# Adjusts weights if some categories empty
	var weights = loot_weights.duplicate()
	if upgrades.is_empty():
		weights["upgrade"] = 0
	if weapons.is_empty():
		weights["weapon"] = 0

	var reward_type = pick_weighted(weights)

	match reward_type:
		"health_orb":
			spawn_health_orb()
		"upgrade":
			if not upgrades.is_empty():
				var upgrade_resource = upgrades[randi() % upgrades.size()]
				spawn_upgrade_pickup(upgrade_resource)
			else:
				spawn_health_orb()       # fallback


func pick_weighted(weights: Dictionary) -> String:
	var total := 0
	for k in weights.keys():
		total += weights[k]
	if total == 0:
		return "health_orb"   # default fallback

	var roll = randi() % total
	var accum = 0
	for k in weights.keys():
		accum += weights[k]
		if roll < accum:
			return k
	return "health_orb"       # safety fallback

func spawn_upgrade_pickup(upgrade_resource: Resource) -> void:
	if not pickup:
		return
	var p = pickup.instantiate()
	p.upgrade = upgrade_resource  # assign the resource
	get_parent().add_child(p)
	p.global_position = global_position + Vector2(0, -16)

func spawn_health_orb() -> void:
	if not health_orb_scene:
		return
	var orb = health_orb_scene.instantiate()
	get_parent().add_child(orb)
	orb.global_position = global_position + Vector2(0, -16)
