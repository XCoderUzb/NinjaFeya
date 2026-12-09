extends Node

const SAVE_PATH := "user://ninja_feya.json"

var coins: int = 0
var game_version: int = 1
var current_skin: String = "default"
var owned_skins: Array = ["default"]

const SKINS := {
	"default": {"nom": "Klassik ninja", "narx": 0},
	"qizil":    {"nom": "Qizil iton",    "narx": 100},
	"yashil":   {"nom": "Yashil soyabon","narx": 250},
	"oq":       {"nom": "Oq saya",       "narx": 500},
}

func _ready() -> void:
	load_game()
	_setup_actions()

func _setup_actions() -> void:
	var map := {"move_left": KEY_A, "move_right": KEY_D,
		"jump": KEY_SPACE, "shuriken": KEY_F}
	for action in map:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		var ev := InputEventKey.new()
		ev.physical_keycode = map[action]
		InputMap.action_add_event(action, ev)

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data:
		coins = int(data.get("coins", 0))
		current_skin = data.get("skin", "default")
		owned_skins = data.get("owned", ["default"])
		game_version = int(data.get("version", 1))

func buy_skin(key: String) -> bool:
	if key in owned_skins:
		current_skin = key
		save_game()
		return true
	var price: int = SKINS[key]["narx"]
	if coins >= price:
		coins -= price
		owned_skins.append(key)
		current_skin = key
		save_game()
		return true
	return false
