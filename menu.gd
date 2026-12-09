extends Control

@onready var status: Label = $Status
@onready var ip_edit: LineEdit = $IPEdit
@onready var coins_label: Label = $CoinsLabel

func _ready() -> void:
	coins_label.text = "Tangalar: %d" % GameState.coins
	$HostBtn.pressed.connect(_on_host)
	$JoinBtn.pressed.connect(_on_join)
	$ShopBtn.pressed.connect(func(): get_tree().change_scene_to_file("res://shop.tscn"))
	$PlayBtn.pressed.connect(func(): get_tree().change_scene_to_file("res://duel.tscn"))

func _on_host() -> void:
	if Network.host_game():
		status.text = "Xona ochildi! IP: " + Network.get_local_ip() \
			+ " — do'stingizga yuboring, keyin Jangga kirish"
		$PlayBtn.text = "Jangga kirish"
	else:
		status.text = "Xona ochilmadi, qayta urinib ko'ring"

func _on_join() -> void:
	var ip := ip_edit.text.strip_edges()
	if Network.join_game(ip):
		status.text = "Ulandi! Jangga kirishingiz mumkin"
		$PlayBtn.text = "Jangga kirish"
	else:
		status.text = "Ulanib bo'lmadi, IP ni tekshiring"
