extends Node

const VERSION_URL := "https://raw.githubusercontent.com/XCoderUzb/NinjaFeya/main/version.json"

var http: HTTPRequest

func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 20.0
	add_child(http)
	var bundled := _bundled_version()
	if bundled > GameState.game_version:
		GameState.game_version = bundled
		GameState.save_game()
	_cleanup_old_pack(bundled)
	check_updates.call_deferred()

func _bundled_version() -> int:
	if not FileAccess.file_exists("res://version.json"):
		return 0
	var f := FileAccess.open("res://version.json", FileAccess.READ)
	if f == null:
		return 0
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		return int(d.get("version", 0))
	return 0

func _cleanup_old_pack(bundled: int) -> void:
	if not FileAccess.file_exists("user://update.pck"):
		return
	var pv = GameState.get("pack_version")
	if pv == null:
		pv = 0
	if int(pv) <= bundled:
		# APK ichidagi kontent paketdan yangi yoki teng — eski paketni o'chirib tashlaymiz
		var dir := DirAccess.open("user://")
		if dir:
			dir.remove("update.pck")
		GameState.pack_version = 0
		GameState.save_game()
	else:
		ProjectSettings.load_resource_pack("user://update.pck", true)

func check_updates() -> void:
	if http.request(VERSION_URL) != OK:
		return
	var r: Array = await http.request_completed
	if r[0] != HTTPRequest.RESULT_SUCCESS:
		return
	var data = JSON.parse_string(r[3].get_string_from_utf8())
	if data == null or not data is Dictionary:
		return
	var server_version := int(data.get("version", 0))
	var pack_url := String(data.get("pack", ""))
	if server_version > _bundled_version() and not pack_url.is_empty():
		_download_pack(pack_url, server_version)

func _download_pack(url: String, ver: int) -> void:
	if http.request(url) != OK:
		return
	var r: Array = await http.request_completed
	if r[0] != HTTPRequest.RESULT_SUCCESS:
		return
	var f := FileAccess.open("user://update.pck", FileAccess.WRITE)
	if f == null:
		return
	f.store_buffer(r[3])
	f.close()
	if ProjectSettings.load_resource_pack("user://update.pck", true):
		GameState.pack_version = ver
		GameState.game_version = ver
		GameState.save_game()
		get_tree().call_group("updater_ui", "on_updated")
