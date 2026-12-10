extends Node2D

const PLAYER_SCENE := preload("res://scenes/player.tscn")

@onready var p1hp: ProgressBar = $UI/P1HP
@onready var p2hp: ProgressBar = $UI/P2HP
@onready var result: Label = $UI/Result

func _ready() -> void:
	var other_id := 1
	if multiplayer.is_server():
		var peers := multiplayer.get_peers()
		if peers.size() > 0:
			other_id = peers[0]
	_spawn(1, Vector2(250, 620))
	_spawn(other_id, Vector2(1030, 620))

func _spawn(id: int, pos: Vector2) -> void:
	var p := PLAYER_SCENE.instantiate()
	p.name = "P%d" % id
	p.position = pos
	p.set_multiplayer_authority(id)
	add_child(p)
	p.hp_changed.connect(_on_hp.bind(id))

func _on_hp(id: int, hp: int) -> void:
	if id == 1:
		p1hp.value = hp
	else:
		p2hp.value = hp
	if hp <= 0:
		result.text = "G'alaba! +30 tanga"
		GameState.coins += 30
		GameState.save_game()
