# Item.gd
class_name Item extends Node2D # or any suitable Node type
@export var item_name : String = "Item"
@export var item_description : String = "A generic item"
@export var sprite_path : String = "res://textures/item.png"
# Called when the node enters the scene tree for the first time.



func _ready():
	var sprite = Sprite2D.new()
	sprite.texture = load(sprite_path)
	add_child(sprite)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


 
