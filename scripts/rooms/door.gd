extends Node2D
## A simple door/wall controller. If there is no neighbor room, it becomes a solid wall.

@export_enum("Vertical", "Horizontal") var orientation
@onready var col = $StaticBody2D/CollisionShape2D
var tex_open_horizontal = preload("res://sprites/doors/doors_openU.png")
var tex_closed_horizontal = preload("res://sprites/doors/doors_closedU.png")
var tex_open_vertical = preload("res://sprites/doors/doors_openL.png")
var tex_closed_vertical = preload("res://sprites/doors/doors_closedL.png")
var tex_wall_horizontal = preload("res://sprites/doors/doors_wallU.png")
var tex_wall_vertical = preload("res://sprites/doors/doors_wallsL.png")
var has_neighbor := false
var is_open := true
var is_locked := false


func set_neighbor(v: bool) -> void:
	has_neighbor = v
# If no neighbor, make it a permanent wall
	if !has_neighbor:
		_apply_collision(true)
	else:
		set_open(true)
	_update_visual()

func set_open(v: bool) -> void:
	if !has_neighbor:
		return # walls ignore open/close
	is_open = v
	is_locked = false
	_apply_collision(false)
	_update_visual()


func set_locked(v: bool) -> void:
	if !has_neighbor:
		return
	is_locked = v
	is_open = false
	if v:
		_apply_collision(true)
	else:
		set_open(true)
	_update_visual()


func _apply_collision(enabled: bool) -> void:
	if col:
		col.set_deferred("disabled", !enabled)


func _update_visual() -> void:
	if orientation == 0:
		if !has_neighbor:
			$Sprite2D.texture = tex_wall_vertical
			z_index = 1
		elif is_locked:
			$Sprite2D.texture = tex_closed_vertical
			z_index = 1
		elif is_open:
			$Sprite2D.texture = tex_open_vertical
			z_index = -1
	elif orientation == 1:
		if !has_neighbor:
			$Sprite2D.texture = tex_wall_horizontal
			z_index = 1
		elif is_locked:
			$Sprite2D.texture = tex_closed_horizontal
			z_index = 1
		elif is_open:
			$Sprite2D.texture = tex_open_horizontal
			z_index = -1
func _physics_process(delta: float) -> void:
	pass
