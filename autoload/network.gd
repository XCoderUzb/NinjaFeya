extends Node

const PORT := 7777
var connected := false

func host_game() -> bool:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT, 1) != OK:
		return false
	multiplayer.multiplayer_peer = peer
	is_host = true
	return true

func join_game(ip: String) -> bool:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(ip, PORT) != OK:
		return false
	multiplayer.multiplayer_peer = peer
	is_host = false
	return true

func disconnect_game() -> void:
	multiplayer.multiplayer_peer = null
	is_host = false

# Telefonning tarmoqdagi IP manzili (do'stga berish uchun)
func get_local_ip() -> String:
	for ip in IP.get_local_addresses():
		if ip.begins_with("192.168.") or ip.begins_with("10.") \
				or (ip.begins_with("172.") and not ip.begins_with("172.16.32.")):
			return ip
	return "192.168.43.1"
