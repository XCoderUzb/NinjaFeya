extends Node

var coins := 0
var current_skin := "default"
var owned_skins: Array = ["default"]
var game_version := 0
var pack_version := 0

const SAVE_PATH := "user://save.json"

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

func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"coins": coins,
		"skin": current_skin,
		"owned": owned_skins,
		"ver": game_version,
		"pack": pack_version,
	}))
	f.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		coins = int(d.get("coins", 0))
		current_skin = String(d.get("skin", "default"))
		var o = d.get("owned", ["default"])
		owned_skins = o if o is Array else ["default"]
		game_version = int(d.get("ver", 0))
		pack_version = int(d.get("pack", 0))
