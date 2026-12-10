extends Node

const PORT := 7777

var connected := false

func host_game() -> bool:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT, 1) != OK:
		return false
	multiplayer.multiplayer_peer = peer
	connected = true
	return true

func join_game(ip: String) -> bool:
	if ip.is_empty():
		return false
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(ip, PORT) != OK:
		return false
	multiplayer.multiplayer_peer = peer
	connected = true
	return true

func disconnect_game() -> void:
	multiplayer.multiplayer_peer = null
	connected = false

func get_local_ip() -> String:
	for ip in IP.get_local_addresses():
		if ip.begins_with("192.168.") or ip.begins_with("10.") or ip.begins_with("172."):
			return ip
	return "IP topilmadi"
