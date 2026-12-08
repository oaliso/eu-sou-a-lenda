extends CanvasLayer

@export var total_waves: int = 5

@onready var health_label: Label = $Interface/HealthLabel
@onready var health_bar: ProgressBar = $Interface/HealthBar
@onready var wave_label: Label = $Interface/WaveLabel
@onready var enemies_label: Label = $Interface/EnemiesLabel
@onready var countdown_label: Label = $Interface/CountdownLabel


func _ready() -> void:
	countdown_label.hide()


func update_health(current_health: int, max_health: int) -> void:
	health_label.text = "VIDA: %d/%d" % [
		current_health,
		max_health
	]

	health_bar.max_value = max_health
	health_bar.value = current_health


func update_wave(wave_number: int, enemy_count: int) -> void:
	wave_label.text = "ONDA: %d/%d" % [
		wave_number,
		total_waves
	]

	update_enemies_remaining(enemy_count)

	countdown_label.hide()


func update_enemies_remaining(remaining: int) -> void:
	enemies_label.text = "INFECTADOS: %d" % remaining


func update_countdown(seconds: int) -> void:
	if seconds > 0:
		countdown_label.text = "PRÓXIMA ONDA EM: %d" % seconds

		countdown_label.show()
	else:
		countdown_label.hide()
