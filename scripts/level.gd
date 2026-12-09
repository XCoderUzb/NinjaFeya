extends Node2D

const PLAYER_SCENE := preload("res://scenes/player.tscn")

@onready var spawn: Marker2D = $Spawn
@onready var coins_label: Label = $UI/Coins
@onready var result: Label = $UI/Result

func _ready() -> void:
	add_to_group("hud")
	var p := PLAYER_SCENE.instantiate()
	p.position = spawn.global_position
	add_child(p)
	p.died.connect(_on_player_died)
	$Exit.body_entered.connect(_on_exit)
	refresh_coins()

func refresh_coins() -> void:
	coins_label.text = "Tangalar: %d" % GameState.coins

func _on_player_died() -> void:
	result.text = "Yutqazdingiz! Qayta boshlanmoqda..."
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()

func _on_exit(body: Node) -> void:
	if not body.is_in_group("players"):
		return
	result.text = "Daraja tugadi! Tabriklaymiz!"
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
