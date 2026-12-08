extends Node

signal wave_started(wave_number: int, enemy_count: int)
signal enemies_remaining_changed(remaining: int)
signal countdown_changed(seconds: int)
signal all_waves_completed

enum State {
	IDLE,
	ACTIVE,
	INTERMISSION,
	FINISHED
}

const ENEMY_SCENE = preload(
	"res://scenes/enemy/enemy.tscn"
)

const WAVE_COUNTS = [4, 6, 8, 10, 12]
const WAVE_SPEEDS = [70.0, 80.0, 90.0, 100.0, 110.0]

const SPAWN_POINTS: Array[Vector2] = [
	Vector2(64, 64),
	Vector2(640, 64),
	Vector2(1216, 64),
	Vector2(64, 360),
	Vector2(1216, 360),
	Vector2(64, 656),
	Vector2(640, 656),
	Vector2(1216, 656)
]

@export var spawn_interval: float = 0.8
@export var intermission_duration: float = 5.0
@export var min_spawn_distance: float = 250.0

@onready var enemies: Node2D = $"../Enemies"
@onready var player: CharacterBody2D = $"../Player"

var state: State = State.IDLE

var current_wave: int = 0
var total_enemies: int = 0
var enemies_spawned: int = 0
var enemies_remaining: int = 0

var spawn_cooldown: float = 0.0
var intermission_remaining: float = 0.0
var last_countdown: int = 0


func _ready() -> void:
	player.connect("died", stop_waves)

	call_deferred("start_next_wave")


func _process(delta: float) -> void:
	match state:
		State.ACTIVE:
			handle_spawning(delta)

		State.INTERMISSION:
			handle_intermission(delta)


func start_next_wave() -> void:
	if state == State.FINISHED:
		return

	current_wave += 1

	total_enemies = WAVE_COUNTS[current_wave - 1]
	enemies_remaining = total_enemies
	enemies_spawned = 0

	spawn_cooldown = 0.0

	state = State.ACTIVE

	print("Wave ", current_wave, " started")

	wave_started.emit(current_wave, total_enemies)
	enemies_remaining_changed.emit(enemies_remaining)


func handle_spawning(delta: float) -> void:
	if enemies_spawned >= total_enemies:
		return

	spawn_cooldown = maxf(0.0, spawn_cooldown - delta)

	if spawn_cooldown <= 0.0:
		if spawn_enemy():
			enemies_spawned += 1

		spawn_cooldown = spawn_interval


func spawn_enemy() -> bool:
	if not is_instance_valid(player):
		stop_waves()
		return false

	var spawn_position: Vector2 = get_spawn_position()

	if spawn_position == Vector2.INF:
		return false

	var enemy: CharacterBody2D = ENEMY_SCENE.instantiate()

	enemy.set("speed", WAVE_SPEEDS[current_wave - 1])

	enemy.position = enemies.to_local(spawn_position)

	enemy.connect("died", _on_enemy_died)

	enemies.add_child(enemy)

	return true


func get_spawn_position() -> Vector2:
	var points: Array[Vector2] = SPAWN_POINTS.duplicate()

	points.shuffle()

	for point in points:
		if point.distance_to(player.global_position) < min_spawn_distance:
			continue

		if is_spawn_position_free(point):
			return point

	return Vector2.INF


func is_spawn_position_free(point: Vector2) -> bool:
	for child in enemies.get_children():
		var enemy: Node2D = child as Node2D

		if not is_instance_valid(enemy):
			continue

		if enemy.is_queued_for_deletion():
			continue

		if point.distance_to(enemy.global_position) < 40.0:
			return false

	return true


func _on_enemy_died() -> void:
	if state != State.ACTIVE:
		return

	enemies_remaining -= 1

	enemies_remaining_changed.emit(enemies_remaining)

	print("Enemies remaining: ", enemies_remaining)

	if enemies_remaining <= 0:
		finish_wave()


func finish_wave() -> void:
	print("Wave ", current_wave, " completed")

	if current_wave >= WAVE_COUNTS.size():
		state = State.FINISHED

		print("Victory! You survived the night!")

		all_waves_completed.emit()

		return

	state = State.INTERMISSION

	intermission_remaining = intermission_duration
	last_countdown = ceili(intermission_remaining)

	countdown_changed.emit(last_countdown)

	print("Next wave in: ", last_countdown)


func handle_intermission(delta: float) -> void:
	intermission_remaining = maxf(
		0.0,
		intermission_remaining - delta
	)

	var seconds: int = ceili(intermission_remaining)

	if seconds != last_countdown:
		last_countdown = seconds

		countdown_changed.emit(seconds)

		print("Next wave in: ", seconds)

	if intermission_remaining <= 0.0:
		start_next_wave()


func stop_waves() -> void:
	state = State.FINISHED

	print("Wave manager stopped")
