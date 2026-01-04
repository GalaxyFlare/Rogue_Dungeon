extends Node2D

var grid_pos: Vector2i
var room_pixel_size: Vector2i
var is_start: bool = false
var is_exit: bool = false

@onready var doors := $doors

func _ready() -> void:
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

func get_player_spawn_offset() -> Vector2:
	return $PlayerSpawn.position

func _set_doors_open(open: bool) -> void:
	for d in doors.get_children():
		if d.has_method("set_open"):
			d.set_open(open)
			d.z_index = -1

func _set_doors_locked(locked: bool) -> void:
	for d in doors.get_children():
		if d.has_method("set_locked"):
			d.set_locked(locked)
			d.z_index = 0
