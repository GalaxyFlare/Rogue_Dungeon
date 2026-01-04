extends Node2D

@onready var player = get_node("player")
var paused : bool = false
@onready var room_gen = $RoomGeneration
@onready var main_menu = $"CanvasLayer/Main Menu"
@onready var fade = $fades
@onready var camera = $player/Camera2D
@onready var victory_screen = $fades/VictoryScreen
@onready var tilemap = $TileMapLayer
@onready var death_screen = $fades/death_screen
var game_start = false
func _ready():
	UpgradeLoader.load_upgrades()
	main_menu.visible = true
	camera.zoom = Vector2(5, 5)
	victory_screen.visible = false

func victory():
	await fade.fade_out()
	player.queue_free()
	player.game_stop()
	victory_screen.visible = true
	await fade.fade_in()

func _on_player_died() -> void:
	await fade.fade_out()
	if !death_screen.visible:
		death_screen.visible = true
	await fade.fade_in()

func _on_main_menu_game_start_main_menu() -> void:
	if !game_start:
		game_start = true
		await fade.fade_out()
		main_menu.visible = false
		camera.zoom = Vector2(2,2)
		if tilemap:
			tilemap.queue_free()
		room_gen.generate_floor()
		await fade.fade_in()
		player.game_start()

func restart_or_retry_game():
	await fade.fade_out()
	room_gen.current_stage = 1
	if player and !player.hurtbox.disabled:
		player.hurtbox.disabled = true
	main_menu.visible = false
	death_screen.visible = false
	camera.zoom = Vector2(2,2)
	room_gen.generate_floor()
	await fade.fade_in()
	player.game_start()
