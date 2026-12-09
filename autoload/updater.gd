extends Node

# === BU YERGA O'Z MA'LUMOTLARINGIZNI YOZING ===
# Masalan: https://raw.githubusercontent.com/Alisher123/NinjaFeya/main/version.json
const VERSION_URL := "https://raw.githubusercontent.com/XCoderUzb/NinjaFeya/main/version.json"

var http: HTTPRequest

func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 15.0
	add_child(http)
	# O'yin ochilganda yangilanishni avtomatik tekshiradi (internet kerak bo'lsa)
	check_updates.call_deferred()

func check_updates() -> void:
	# Agar internet yo'q bo'lsa — jim o'tamiz, o'yin ofline ishlayveradi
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
	if server_version > GameState.game_version and not pack_url.is_empty():
		print("Yangilanish topildi: v", server_version)
		_download_pack(pack_url, server_version)
	else:
		print("O'yin eng so'nggi versiyada: v", GameState.game_version)

func _download_pack(url: String, ver: int) -> void:
	if http.request(url) != OK:
		return
	var r: Array = await http.request_completed
	if r[0] != HTTPRequest.RESULT_SUCCESS:
		return
	# Yangi kontentni xotiraga saqlaymiz
	var f := FileAccess.open("user://update.pck", FileAccess.WRITE)
	if f == null:
		return
	f.store_buffer(r[3])
	f.close()
	# Yangi darajalar/skinlarni o'yin ichiga yuklaymiz — APK qayta o'rnatilmaydi
	if ProjectSettings.load_resource_pack("user://update.pck", true):
		GameState.game_version = ver
		GameState.save_game()
		print("Yangilandi: v", ver)
