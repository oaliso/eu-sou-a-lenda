extends Control

const GAME_PATH = "res://scenes/game/game.tscn"

@onready var play_button: Button = $Center/VBox/PlayButton
@onready var quit_button: Button = $Center/VBox/QuitButton


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(GAME_PATH)


func _on_quit_pressed() -> void:
	get_tree().quit()
