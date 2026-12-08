extends Node2D

const MAIN_MENU_PATH = "res://scenes/ui/main_menu.tscn"

@onready var player = $Player
@onready var wave_manager = $WaveManager
@onready var hud = $HUD
@onready var result_screen = $ResultScreen

var game_finished: bool = false


func _ready() -> void:
	connect_signals()

	hud.update_health(player.health, player.max_health)


func connect_signals() -> void:
	player.health_changed.connect(
		hud.update_health
	)
	
	player.died.connect(_on_player_died)

	wave_manager.all_waves_completed.connect(
		_on_all_waves_completed
	)

	result_screen.restart_requested.connect(
		_on_restart_requested
	)

	result_screen.menu_requested.connect(
		_on_menu_requested
	)

	wave_manager.wave_started.connect(
		hud.update_wave
	)

	wave_manager.enemies_remaining_changed.connect(
		hud.update_enemies_remaining
	)

	wave_manager.countdown_changed.connect(
		hud.update_countdown
	)

func _on_player_died() -> void:
	finish_game(false)


func _on_all_waves_completed() -> void:
	finish_game(true)


func finish_game(victory: bool) -> void:
	if game_finished:
		return

	game_finished = true

	call_deferred("show_end_screen", victory)


func show_end_screen(victory: bool) -> void:
	result_screen.show_result(victory)

	get_tree().paused = true


func _on_restart_requested() -> void:
	get_tree().paused = false

	get_tree().reload_current_scene()


func _on_menu_requested() -> void:
	get_tree().paused = false

	get_tree().change_scene_to_file(MAIN_MENU_PATH)
