extends Node

@export var grid_size: Vector2i = Vector2i(4, 4) # total grid cells
@export var main_path_len: int = 4 # length of the guaranteed path
@export var branch_attempts: int = 4 # extra branches
@export var room_size_px: Vector2i = Vector2i(544, 544) # used to place rooms in world spaceor something
@export var use_seed: bool = false
@export var seed_value: int = 0
@export var player_path : NodePath
@export var total_stages: int = 3
var current_stage = 1
var boss_floor = false
var player: Node = null
var spawn_room_scene := preload("res://scenes/rooms/Spawn_room.tscn")
var regular_room_scenes = [
	preload("res://scenes/rooms/sqaure.tscn"),
	preload("res://scenes/rooms/4_pillars.tscn")
]
var corridors: Array = []
var advance_room_scene := preload("res://scenes/rooms/advance_room.tscn")
var hallway_h := preload("res://scenes/rooms/hallway_h.tscn")
var hallway_v := preload("res://scenes/rooms/hallway_v.tscn")
var boss_room_scene := preload("res://scenes/rooms/throne_room.tscn")
const DIRS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var cells: Array = [] # 2D array of bool/room refs
var start_cell: Vector2i
var exit_cell: Vector2i
var room_nodes := {} # Vector2i -> Node (Room instance)


func _ready() -> void:
	add_to_group("room_gen")
	if player_path != NodePath():
		player = get_node(player_path)
	if use_seed:
		var rng = RandomNumberGenerator.new().seed
		rng.seed = seed_value

func _generate_layout(boss_floor: bool = false) -> void:
	# init grid
	cells.clear()
	for y in range(grid_size.y):
		var row: Array = []
		for x in range(grid_size.x):
			row.append(false)
		cells.append(row)

# start from roughly center
	start_cell = Vector2i(grid_size.x / 2, grid_size.y / 2)
	var pos := start_cell
	cells[pos.y][pos.x] = true

	if boss_floor:
		_place_boss_room(start_cell, Vector2i(1,1))
		exit_cell = start_cell
		return
# carve a main path
	for i in range(main_path_len):
		var dirs_shuffled = DIRS.duplicate()
		dirs_shuffled.shuffle()
		var moved = false
		for dir in dirs_shuffled:
			var nxt = pos + dir
			if _in_bounds(nxt) and not cells[nxt.y][nxt.x]:
				pos = nxt
				cells[pos.y][pos.x] = true
				moved = true
				break
		if not moved:
			break # stuck, stop path
	exit_cell = _find_farthest_cell_from(start_cell)
	# sprinkle branches
	
	for i in range(branch_attempts):
		var base := _random_filled_cell()
		if base == null:
			continue
		var tries := randi_range(1, 4)
		var p := base
		for j in range(tries):
			var d :Vector2i= DIRS.pick_random()
			var n :Vector2i= p + d
			if _in_bounds(n):
				cells[n.y][n.x] = true
				p = n

func _instantiate_rooms(boss_floor: bool = false) -> void:
	room_nodes.clear()
	var boss_room_size = Vector2i(2, 2)
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			if cells[y][x]:
				var cell = Vector2i(x,y)
				var room: Node = null
				if boss_floor and cell == start_cell:
					room = boss_room_scene.instantiate()
					room.global_position = Vector2(
					(cell.x + boss_room_size.x / 2.0) * room_size_px.x,
					(cell.y + boss_room_size.y / 2.0) * room_size_px.y
					)
					room_nodes[cell] = room
					for by in range(boss_room_size.y):
						for bx in range(boss_room_size.x):
							var bcell = cell + Vector2i(bx, by)
							room_nodes[bcell] = room
				elif cell == start_cell:
					room = spawn_room_scene.instantiate()
				elif !boss_floor and cell == exit_cell:
					room = advance_room_scene.instantiate()
				else:
					var scene = regular_room_scenes.pick_random()
					room = scene.instantiate()
				
				add_child(room)
				room.global_position = Vector2(x * room_size_px.x, y * room_size_px.y)
				room.grid_pos = cell
				room.is_start = (cell == start_cell)
				room.is_exit = (cell == exit_cell)
				room.room_pixel_size = room_size_px
				room_nodes[cell] = room

func _wire_doors() -> void:
	
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			if !cells[y][x]:
				continue
			var pos := Vector2i(x, y)
			var room: Node = room_nodes[pos]
			var up := _has_room(pos + Vector2i.UP)
			var dn := _has_room(pos + Vector2i.DOWN)
			var lf := _has_room(pos + Vector2i.LEFT)
			var rt := _has_room(pos + Vector2i.RIGHT)
			room.configure_doors(up, dn, lf, rt)
			var dirs = {
				Vector2i.UP: pos + Vector2i.UP,
				Vector2i.DOWN: pos + Vector2i.DOWN,
				Vector2i.LEFT: pos + Vector2i.LEFT,
				Vector2i.RIGHT: pos + Vector2i.RIGHT,
			}
			for dir in dirs.keys():
				var neighbor_pos = dirs[dir]
				if !_has_room(neighbor_pos):
					continue    # To avoid duplicate corridor spawns (A->B and B->A), only spawn if neighbor is "after"
				if neighbor_pos < pos:
					continue
				var neighbor: Node = room_nodes.get(neighbor_pos, null)
				if room.has_method("get_door_markers") and neighbor.has_method("get_door_markers"):
					var doors = room.get_door_markers()
					var neighbor_doors = neighbor.get_door_markers()
					var opposite = -dir
					if doors.has(dir) and neighbor_doors.has(opposite):
						var from_marker: Node2D = doors[dir]
						var to_marker: Node2D = neighbor_doors[opposite]
						_spawn_corridor(room, neighbor, from_marker.global_position, to_marker.global_position)
						continue # skip fallback _hallway_spawns()
				_hallway_spawns(room, room_nodes[neighbor_pos], dir)

func _hallway_spawns(room_a: Node, room_b : Node, dir: Vector2i):
	_spawn_corridor(room_a, room_b, room_a.global_position, room_b.global_position)

func _spawn_corridor(from_room: Node, to_room: Node, from_pos: Vector2, to_pos: Vector2) -> void:
	var use_short = false
	if from_room.is_exit or to_room.is_exit:
		use_short = true

	var hallway: Node
	if abs(from_pos.x - to_pos.x) > abs(from_pos.y - to_pos.y):
		hallway = hallway_h.instantiate()
	else:
		hallway = hallway_v.instantiate()

	add_child(hallway)
	if use_short:
		hallway.global_position = (from_pos + to_pos)/2
	else:
		hallway.global_position = (from_pos + to_pos) / 2.0
	
	corridors.append(hallway)


func _position_player_at_start() -> void:
	var spawn_room: Node = room_nodes[start_cell]
	if not spawn_room:
		return
	#var player = get_tree().get_root().get_node("Node2D/player")
	#var player = get_node("../player")
	if not player:
		push_error("Player node not found in scene tree")
		return
	if spawn_room and player:
		player.global_position = spawn_room.global_position + spawn_room.get_player_spawn_offset()

func _in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.x < grid_size.x and p.y >= 0 and p.y < grid_size.y

func _has_room(p: Vector2i) -> bool:
	if !_in_bounds(p):
		return false
	return cells[p.y][p.x]

func _random_filled_cell() -> Vector2i:
	var filled: Array[Vector2i] = []
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			if cells[y][x]:
				filled.append(Vector2i(x, y))
	if filled.is_empty():
		return Vector2i(-1,-1)
	return filled.pick_random()

func generate_floor():
	grid_size = Vector2i(4, 4)
	for r in room_nodes.values():
		r.queue_free()
	room_nodes.clear()
	cells.clear()
	boss_floor = current_stage % 3 == 0
	for c in corridors:
		if is_instance_valid(c):
			c.queue_free()
	corridors.clear()
	_generate_layout(boss_floor)
	_instantiate_rooms(boss_floor)
	_wire_doors()
	_position_player_at_start()

func advance_floor():
	current_stage += 1
	if current_stage > total_stages:
		get_parent().victory()
		pass
	grid_size = Vector2i(4, 4)
	for r in room_nodes.values():
		r.queue_free()
	room_nodes.clear()
	cells.clear()
	boss_floor = current_stage % 3 == 0
	for c in corridors:
		if is_instance_valid(c):
			c.queue_free()
	corridors.clear()
	call_deferred("generate_floor")

func _place_boss_room(pos: Vector2i, size: Vector2i = Vector2i(2, 2)) -> void:
	for y in range(size.y):
		for x in range(size.x):
			var cell := pos + Vector2i(x, y)
			if _in_bounds(cell):
				cells[cell.y][cell.x] = true

func _find_farthest_cell_from(origin: Vector2i) -> Vector2i:
	var visited := {}
	var queue: Array = []
	queue.append({"pos": origin, "dist": 0})
	visited[origin] = true
	var farthest_pos: Vector2i = origin
	var farthest_dist := 0
	while queue.size() > 0:
		var current = queue.pop_front()
		var pos: Vector2i = current["pos"]
		var dist: int = current["dist"]
		if dist > farthest_dist:
			farthest_dist = dist
			farthest_pos = pos
		for dir in DIRS:
			var nxt: Vector2i = pos + dir
			if _in_bounds(nxt) and cells[nxt.y][nxt.x] and not visited.has(nxt):
				visited[nxt] = true
				queue.append({"pos": nxt, "dist": dist + 1})
	return farthest_pos
