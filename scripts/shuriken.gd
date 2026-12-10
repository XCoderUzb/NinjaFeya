extends Area2D

const SPEED := 700.0

var direction := 1
var owner_id := 1
var life := 2.0

func _ready() -> void:
	body_entered.connect(_on_body)

func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta
	life -= delta
	if life <= 0.0:
		queue_free()

func _on_body(body: Node) -> void:
	if body.is_in_group("players"):
		if body.is_multiplayer_authority() and body.get_multiplayer_authority() != owner_id:
			body.take_damage(25)
			queue_free()
	elif body.is_in_group("enemies"):
		body.take_damage(25)
		queue_free()
	elif body is StaticBody2D:
		queue_free()
