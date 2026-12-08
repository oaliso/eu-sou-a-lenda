extends Area2D

@export var speed: float = 600.0
@export var lifetime: float = 2.5
@export var damage: int = 1


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Vector2.RIGHT.rotated(global_rotation)

	global_position += direction * speed * delta

	lifetime -= delta

	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if is_queued_for_deletion():
		return

	if body.is_in_group("enemies"):
		body.call("take_damage", damage)

	queue_free()
