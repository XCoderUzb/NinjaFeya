extends Control

@onready var status: Label = $Status
@onready var ip_edit: LineEdit = $IPEdit
@onready var coins_label: Label = $CoinsLabel
@onready var play_btn: Button = $PlayBtn

func _ready() -> void:
	coins_label.text = "Tangalar: %d" % GameState.coins
	$HostBtn.pressed.connect(_on_host)
	$JoinBtn.pressed.connect(_on_join)
	$ShopBtn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/shop.tscn"))
	play_btn.pressed.connect(_on_play)

func _on_host() -> void:
	if Network.host_game():
		status.text = "Xona ochildi! IP: " + Network.get_local_ip()
		play_btn.text = "Jangga kirish"
	else:
		status.text = "Xona ochilmadi, qayta urinib ko'ring"

func _on_join() -> void:
	if Network.join_game(ip_edit.text.strip_edges()):
		status.text = "Ulandi!"
		play_btn.text = "Jangga kirish"
	else:
		status.text = "Ulanib bo'lmadi, IP ni tekshiring"

func _on_play() -> void:
	if Network.connected:
		get_tree().change_scene_to_file("res://scenes/duel.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/level1.tscn")
