extends Resource
class_name Upgrade

@export var name: String
@export var description: String
@export var icon: Texture2D
@export_enum("Common", "Uncommon", "Rare", "Epic", "Legendary") var rarity: String = "Common"
@export var apply_upgrade: Callable
