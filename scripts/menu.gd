extends Control

@onready var status: Label = $Status
@onready var ip_edit: LineEdit = $IPEdit
@onready var coins_label: Label = $CoinsLabel
@onready var play_btn: Button = $PlayBtn

func _ready() -> void:
	add_to_group("updater_ui")
	var coins = GameState.get("coins")
	if coins == null:
		coins = 0
	coins_label.text = "Tangalar: %d" % int(coins)
	var ver = GameState.get("game_version")
	if ver == null:
		ver = 0
	var v := get_node_or_null("Version")
	if v:
		v.text = "Versiya: %d" % int(ver)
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
	var con = Network.get("connected")
	if con == null:
		con = false
	if con:
		get_tree().change_scene_to_file("res://scenes/duel.tscn")
	elif ResourceLoader.exists("res://scenes/level1.tscn"):
		get_tree().change_scene_to_file("res://scenes/level1.tscn")
	else:
		status.text = "Xato: daraja fayli topilmadi!"

func on_updated() -> void:
	status.text = "Yangilanish yuklandi! O'yinni yopib qayta oching."
	var ver = GameState.get("game_version")
	if ver == null:
		ver = 0
	var v := get_node_or_null("Version")
	if v:
		v.text = "Versiya: %d" % int(ver)
