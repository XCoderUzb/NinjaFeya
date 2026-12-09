extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body)

func _on_body(body: Node) -> void:
	if body.is_in_group("players"):
		GameState.coins += 5
		GameState.save_game()
		get_tree().call_group("hud", "refresh_coins")
		queue_free()
