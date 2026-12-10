extends Control

@onready var status: Label = $Status
@onready var ip_edit: LineEdit = $IPEdit
@onready var coins_label: Label = $CoinsLabel
@onready var play_btn: Button = $PlayBtn

func _ready() -> void:
	add_to_group("updater_ui")
	coins_label.text = "Tangalar: %d" % GameState.coins
	$Version.text = "Versiya: %d" % GameState.game_version
	$HostBtn.pressed.connect(_on_host)
	$JoinBtn.pressed.connect(_on_join)
	$ShopBtn.pressed.connect(_on_shop)
	play_btn.pressed.connect(_on_play)

func _on_shop() -> void:
	get_tree().change_scene_to_file("res://scenes/shop.tscn")

func _on_host() -> void:
	if Network.host_game():
		status.text = "Xona ochildi! IP: " + Network.get_local_ip()
	else:
		status.text = "Xona ochilmadi, qayta urinib ko'ring"

func _on_join() -> void:
	if Network.join_game(ip_edit.text.strip_edges()):
		status.text = "Ulandi!"
	else:
		status.text = "Ulanib bo'lmadi, IP ni tekshiring"

func _on_play() -> void:
	if Network.connected:
		get_tree().change_scene_to_file("res://scenes/duel.tscn")
	elif ResourceLoader.exists("res://scenes/level1.tscn"):
		get_tree().change_scene_to_file("res://scenes/level1.tscn")
	else:
		status.text = "Xato: daraja fayli topilmadi!"

func on_updated() -> void:
	status.text = "Yangilanish yuklandi! O'yinni qayta oching."
	$Version.text = "Versiya: %d" % GameState.game_version
