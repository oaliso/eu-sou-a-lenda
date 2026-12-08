extends CharacterBody2D

signal died

@export var speed: float = 120.0
@export var max_health: int = 2
@export var attack_damage: int = 1
@export var attack_interval: float = 1.0

var player: Node2D
var health: int
var attack_cooldown: float = 0.0


func _ready() -> void:
	add_to_group("enemies")

	health = max_health


func _physics_process(delta: float) -> void:
	if health <= 0:
		return

	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D

		if not is_instance_valid(player):
			velocity = Vector2.ZERO
			return

	if player.is_queued_for_deletion():
		velocity = Vector2.ZERO
		return

	update_attack_cooldown(delta)
	handle_movement()
	handle_attack()


func handle_movement() -> void:
	var direction: Vector2 = global_position.direction_to(
		player.global_position
	)

	velocity = direction * speed

	move_and_slide()


func update_attack_cooldown(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)


func handle_attack() -> void:
	if attack_cooldown > 0.0:
		return

	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)

		if collision.get_collider() == player:
			player.call("take_damage", attack_damage)

			attack_cooldown = attack_interval

			return


func take_damage(amount: int) -> void:
	if health <= 0:
		return

	health = maxi(0, health - amount)

	print(name, " health: ", health, "/", max_health)

	if health <= 0:
		die()


func die() -> void:
	set_physics_process(false)

	died.emit()

	queue_free()
