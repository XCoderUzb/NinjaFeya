extends Control

const SKINS := [
	{"id": "default", "name": "Qora", "price": 0},
	{"id": "qizil", "name": "Qizil", "price": 50},
	{"id": "yashil", "name": "Yashil", "price": 100},
	{"id": "oq", "name": "Oq", "price": 200},
]

@onready var list: VBoxContainer = $List
@onready var coins_label: Label = $CoinsLabel

func _ready() -> void:
	$BackBtn.pressed.connect(_on_back)
	refresh()

func refresh() -> void:
	for c in list.get_children():
		c.queue_free()
	coins_label.text = "Tangalar: %d" % GameState.coins
	for s in SKINS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 30)
		var lbl := Label.new()
		lbl.text = "%s — %d tanga" % [s["name"], s["price"]]
		lbl.custom_minimum_size = Vector2(400, 90)
		lbl.add_theme_font_size_override("font_size", 40)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(260, 90)
		btn.add_theme_font_size_override("font_size", 34)
		if s["id"] in GameState.owned_skins:
			if GameState.current_skin == s["id"]:
				btn.text = "Tanlangan"
				btn.disabled = true
			else:
				btn.text = "Kiyinish"
				btn.pressed.connect(_select.bind(s["id"]))
		else:
			btn.text = "Sotib olish"
			btn.disabled = GameState.coins < s["price"]
			btn.pressed.connect(_buy.bind(s["id"]))
		row.add_child(btn)
		list.add_child(row)

func _select(id: String) -> void:
	GameState.current_skin = id
	GameState.save_game()
	refresh()

func _buy(id: String) -> void:
	for s in SKINS:
		if s["id"] == id and GameState.coins >= s["price"]:
			GameState.coins -= s["price"]
			GameState.owned_skins.append(id)
			GameState.current_skin = id
			GameState.save_game()
			refresh()
			return

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
