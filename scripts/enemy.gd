extends CharacterBody2D

const SPEED := 80.0

var dir := -1
var hp := 50
var hit_cd := 0.0

func _physics_process(delta: float) -> void:
	hit_cd = maxf(hit_cd - delta, 0.0)
	if not is_on_floor():
		velocity += get_gravity() * delta
	velocity.x = dir * SPEED
	if is_on_wall():
		dir = -dir
	move_and_slide()

func take_damage(amount: int) -> void:
	hp -= amount
	if hp <= 0:
		GameState.coins += 20
		GameState.save_game()
		get_tree().call_group("hud", "refresh_coins")
		queue_free()

func _on_hurt(body: Node) -> void:
	if hit_cd <= 0 and body.is_in_group("players"):
		hit_cd = 1.0
		body.take_damage.rpc(20)
