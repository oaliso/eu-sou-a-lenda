extends CanvasLayer

signal restart_requested
signal menu_requested

@onready var overlay: Control = $Overlay

@onready var title: Label = $Overlay/Center/VBox/Title
@onready var message: Label = $Overlay/Center/VBox/Message

@onready var restart_button: Button = $Overlay/Center/VBox/RestartButton
@onready var menu_button: Button = $Overlay/Center/VBox/MenuButton


func _ready() -> void:
	overlay.hide()

	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)


func show_result(victory: bool) -> void:
	if victory:
		title.text = "VOCÊ SOBREVIVEU!"
		title.modulate = Color("#F5C76B")

		message.text = "O amanhecer chegou. Você resistiu."
	else:
		title.text = "GAME OVER"
		title.modulate = Color("#E74C3C")

		message.text = "Você não sobreviveu à noite."

	overlay.show()

	restart_button.grab_focus()


func _on_restart_pressed() -> void:
	restart_requested.emit()


func _on_menu_pressed() -> void:
	menu_requested.emit()
