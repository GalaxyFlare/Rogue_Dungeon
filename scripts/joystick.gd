extends Control

@export var action_left := "left"
@export var action_right := "right"
@export var action_up := "up"
@export var action_down := "down"

@onready var base = $base
@onready var knob = $knob

var radius := 80.0
var dragging := false
var current_vector := Vector2.ZERO
var base_center := Vector2.ZERO
func _ready():
	#if not OS.has_feature("mobile"):
	visible = false
	base.modulate.a = 0.2
	knob.modulate.a = 0.4
	# Use base size to set radius if base is e.g. a TextureRect/Circle
	if base.has_method("get_size"):
		radius = base.get_size().x * 0.5
	elif base.has_meta("size"):
		# fallback if you used custom properties
		radius = base.size.x * 0.5
		base_center = base.position + base.size * 0.5

func _gui_input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			dragging = true
			# no need to store start_pos for this style of joystick
		else:
			_reset_joystick()
	elif event is InputEventScreenDrag and dragging:
		var local_pos = (event.position)
		var offset = local_pos - base.position
		# MANUAL clamp (replacement for .clamped(radius))
		if offset.length() > radius:
			offset = offset.normalized() * radius
		current_vector = offset / radius
		knob.position = base_center + offset - knob.size * 0.5
		_update_input()

func _unhandled_input(event):
	# ensure releases are handled even if touch ends outside this Control
	if event is InputEventScreenTouch and not event.pressed:
		_reset_joystick()

func _update_input():
	_release_input()
	if current_vector.x < -0.3:
		Input.action_press(action_left)
	elif current_vector.x > 0.3:
		Input.action_press(action_right)
	if current_vector.y < -0.3:
		Input.action_press(action_up)
	elif current_vector.y > 0.3:
		Input.action_press(action_down)

func _release_input():
	Input.action_release(action_left)
	Input.action_release(action_right)
	Input.action_release(action_up)
	Input.action_release(action_down)

func _reset_joystick():
	dragging = false
	current_vector = Vector2.ZERO
	knob.position = base_center - knob.size * 0.5
	_release_input()
