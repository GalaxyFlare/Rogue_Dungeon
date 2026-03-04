extends Node2D

@export var enemies_scenes: Array[PackedScene] = []
@export var enemy_count_min: int = 3
@export var enemy_count_max: int = 5
# Properties set by DungeonGenerator
var grid_pos: Vector2i
var room_pixel_size: Vector2i = Vector2i(288,288)
var alive_enemies: Array = []
var is_start: bool = false
var is_exit: bool = false
var entered: bool = false
var cleared: bool = false
@onready var doors := $doors
@onready var spawn_point := $spawn
var current_wave = 0
var wave_count = 1
func _ready() -> void:
	# start room is always open
	if is_start:
		_set_doors_open(true)
	spawn_encounter()
	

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

func spawn_encounter():
	var number_to_spawn = randi_range(enemy_count_min,enemy_count_max)
	var spawns = spawn_point
	spawns.shuffle()
	
	for s in range(number_to_spawn):
		if s >= spawns.size():
			break
		var enemy_scene = enemies_scenes.pick_random()
		var enemy = enemy_scene.instantiate()
		enemy.global_position = spawns.position
		add_child(enemy)
		alive_enemies.append(enemy)
		
		if enemy.has_signal("died"):
			enemy.connect("died", Callable(self, "enemy_death"))
