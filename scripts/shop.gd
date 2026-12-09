extends Control

@onready var list: VBoxContainer = $List
@onready var coins_label: Label = $CoinsLabel

func _ready() -> void:
	coins_label.text = "Tangalar: %d" % GameState.coins
	$BackBtn.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	for key in GameState.SKINS:
		var btn := Button.new()
		var info: Dictionary = GameState.SKINS[key]
		if key in GameState.owned_skins:
			btn.text = info["nom"] + " — tanlash" if GameState.current_skin != key \
				else info["nom"] + " — tanlangan"
			btn.pressed.connect(func():
				GameState.current_skin = key
				GameState.save_game()
				get_tree().reload_current_scene())
		else:
			btn.text = "%s — %d tanga" % [info["nom"], info["narx"]]
			btn.pressed.connect(func():
				if GameState.buy_skin(key):
					coins_label.text = "Tangalar: %d" % GameState.coins
					get_tree().reload_current_scene()
				else:
					coins_label.text = "Tanga yetmadi!")
		list.add_child(btn)
