extends Node2D

@export var enemies_scenes: Array[PackedScene] = []
@export var enemy_count_min: int = 4
@export var enemy_count_max: int = 4
# Properties set by DungeonGenerator
var grid_pos: Vector2i
var room_pixel_size: Vector2i = Vector2i(288,288)
var alive_enemies: Array = []
var is_start: bool = false
var is_exit: bool = false
var entered: bool = false
var cleared: bool = false
@onready var doors := $Doors
@onready var spawn_trigger := $Area2D
@onready var spawn_points := $spawns
var lootbox_scene := preload("res://scenes/lootbox.tscn")
var current_wave = 0
var wave_count = 1
func _ready() -> void:
	# start room is always open
	if is_start:
		_set_doors_open(true)

# Called by generator after instancing
func configure_doors(up: bool, down: bool, left: bool, right: bool) -> void:
	if doors.has_node("DoorUp"): 
		doors.get_node("DoorUp").set_neighbor(up)
	if doors.has_node("DoorDown"):
		doors.get_node("DoorDown").set_neighbor(down)
	if doors.has_node("DoorLeft"):
		doors.get_node("DoorLeft").set_neighbor(left)
	if doors.has_node("DoorRight"):
		doors.get_node("DoorRight").set_neighbor(right)
func get_door_markers() -> Dictionary:
	var doors := {}
	if has_node("DoorUp"):
		doors[Vector2i.UP] = $Doors/DoorUp
	if has_node("DoorDown"):
		doors[Vector2i.DOWN] = $Doors/DoorDown
	if has_node("DoorLeft"):
		doors[Vector2i.LEFT] = $Doors/DoorLeft
	if has_node("DoorRight"):
		doors[Vector2i.RIGHT] = $Doors/DoorRight
	return doors
# helpers for door control
func _set_doors_open(open: bool) -> void:
	for d in doors.get_children():
		if d.has_method("set_open"):
			d.set_open(open)

func _set_doors_locked(locked: bool) -> void:
	for d in doors.get_children():
		if d.has_method("set_locked"):
			d.set_locked(locked)

func _on_spawn_trigger_body_entered(body: Node2D) -> void:
	if cleared or entered:
		return
	if body.is_in_group("player") or body.name == "player":
		entered = true
		_set_doors_locked(true)
		call_deferred("spawn_encounter")

func spawn_encounter():
	var number_to_spawn = randi_range(enemy_count_min,enemy_count_max)
	var spawns = spawn_points.get_children()
	spawns.shuffle()
	
	for s in range(number_to_spawn):
		if s >= spawns.size():
			break
		var enemy_scene = enemies_scenes.pick_random()
		var enemy = enemy_scene.instantiate()
		enemy.global_position = spawns[s].position
		add_child(enemy)
		alive_enemies.append(enemy)
		
		if enemy.has_signal("died"):
			enemy.connect("died", Callable(self, "enemy_death"))

func enemy_death(enemy: Node) -> void:
	if enemy in alive_enemies: 
		alive_enemies.erase(enemy)
	if alive_enemies.is_empty():
		encounter_cleared()

func encounter_cleared():
	cleared = true
	_set_doors_locked(false)
	var lootbox = lootbox_scene.instantiate()
	add_child(lootbox)
