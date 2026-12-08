extends CharacterBody2D

signal health_changed(current_health: int, max_health: int)
signal died

const PROJECTILE_SCENE = preload(
	"res://scenes/projectile/projectile.tscn"
)

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var max_health: int = 5
@export var invulnerability_duration: float = 1.0
@export var speed: float = 250.0

@export var fire_rate: float = 5.0
@onready var aim_pivot: Node2D = $AimPivot
@onready var muzzle: Marker2D = $AimPivot/Muzzle
@onready var projectiles: Node2D = $"../Projectiles"

var health: int
var invulnerability_remaining: float = 0.0
var shoot_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("player")
	health = max_health
	health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
	update_invulnerability(delta)
	handle_movement()
	handle_aim()
	handle_animation()
	handle_shooting(delta)

func handle_movement() -> void:
	var direction: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	velocity = direction * speed

	move_and_slide()


func handle_aim() -> void:
	var mouse_position: Vector2 = get_global_mouse_position()

	var direction: Vector2 = mouse_position - global_position

	if direction.length_squared() > 0.0:
		aim_pivot.global_rotation = direction.angle()


func handle_shooting(delta: float) -> void:
	shoot_cooldown = maxf(0.0, shoot_cooldown - delta)

	if Input.is_action_pressed("shoot") and shoot_cooldown <= 0.0:
		shoot()
		shoot_cooldown = 1.0 / fire_rate


func shoot() -> void:
	var projectile: Area2D = PROJECTILE_SCENE.instantiate()

	projectiles.add_child(projectile)

	projectile.global_position = muzzle.global_position
	projectile.global_rotation = aim_pivot.global_rotation

func take_damage(amount: int) -> void:
	if health <= 0 or invulnerability_remaining > 0.0:
		return

	health = maxi(0, health - amount)

	health_changed.emit(health, max_health)

	print("Player health: ", health, "/", max_health)

	if health <= 0:
		die()
		return

	invulnerability_remaining = invulnerability_duration

	modulate = Color(1.0, 1.0, 1.0, 0.45)


func update_invulnerability(delta: float) -> void:
	if invulnerability_remaining > 0.0:
		invulnerability_remaining -= delta

		if invulnerability_remaining <= 0.0:
			invulnerability_remaining = 0.0
			modulate = Color.WHITE


func die() -> void:
	print("Game Over")

	set_physics_process(false)

	died.emit()

	queue_free()

func handle_animation() -> void:
	var is_moving: bool = get_real_velocity().length_squared() > 1.0

	var aim_direction: Vector2 = Vector2.RIGHT.rotated(
		aim_pivot.global_rotation
	)

	var direction: String = get_facing_direction(aim_direction)

	var animation_prefix: String

	if is_moving:
		animation_prefix = "walk_"
	else:
		animation_prefix = "idle_"

	var animation_name: StringName = StringName(
		animation_prefix + direction
	)

	if animated_sprite.animation != animation_name or not animated_sprite.is_playing():
		animated_sprite.play(animation_name)

func get_facing_direction(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		if direction.x > 0:
			return "right"
		else:
			return "left"
	else:
		if direction.y > 0:
			return "down"
		else:
			return "up"
