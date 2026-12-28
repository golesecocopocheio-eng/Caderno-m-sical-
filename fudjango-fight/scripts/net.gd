extends Node
## Jogo em rede local (mesmo Wi-Fi ou roteador do celular), sem internet.
## Quem cria a sala ("host") roda a luta; o outro ("guest") manda os comandos
## e recebe o estado da luta em tempo real.

signal room_found(ip: String, info: String)
signal peer_joined(char_id: String)
signal joined_ok
signal join_failed
signal start_match(cfg: Dictionary)
signal peer_left
signal version_mismatch   # os dois celulares estão com versões diferentes do jogo

const PORT := 47777
const DISC_PORT := 47778
## revisão do protocolo da luta em rede: mude sempre que mudar o que vai e volta
## (botões, estado do lutador...). Celulares com revisões diferentes não se conectam.
const PROTO := 15   # 15: Touro, Carneiro e Porco Aranha; 14: Raposa, Jacaré e Macaco; 13: Jaguar, Pantera e Puma; 12: Zé, Jurema e Léo; 11: poderes próprios de seis lutadores; 10: poderes de comando dos outros 18 lutadores (9: Lucas, Barolo e Alexandre)
const MAGIC := "FUDJANGO%d" % PROTO

var role := ""           # "host", "guest" ou ""
var peer: ENetMultiplayerPeer
var udp_out: PacketPeerUDP
var udp_in: PacketPeerUDP
var beacon_t := 0.0
var room_info := ""
var fight: Node = null   # luta em andamento (recebe entradas e estados)
var remote_char := ""
var hello_wait := -1.0   # host: tempo esperando o "olá" de quem entrou (versão antiga não manda)


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(func(): joined_ok.emit())
	# a conexão só é desfeita no fim do quadro: destruir dentro do próprio aviso de queda fechava o jogo
	multiplayer.connection_failed.connect(func(): _falhou.call_deferred())
	multiplayer.server_disconnected.connect(func(): _lost.call_deferred(peer))


# ---------------------------------------------------------------- endereço / código
static func local_ip() -> String:
	var best := ""
	for a in IP.get_local_addresses():
		if a.count(".") != 3 or a.begins_with("127.") or a.begins_with("169.254"):
			continue
		if a.begins_with("192.168.") or a.begins_with("10.") or a.begins_with("172."):
			return a
		best = a
	return best


static func code_for(ip: String) -> String:
	# código curto = dois últimos números do endereço (ex.: 192.168.43.17 -> 43.17)
	var p := ip.split(".")
	return "%s.%s" % [p[2], p[3]] if p.size() == 4 else ip


static func ip_from_code(code: String) -> String:
	code = code.strip_edges()
	if code.count(".") == 3:
		return code
	var mine := local_ip().split(".")
	var c := code.split(".")
	if mine.size() == 4 and c.size() == 2:
		return "%s.%s.%s.%s" % [mine[0], mine[1], c[0], c[1]]
	if mine.size() == 4 and c.size() == 1:
		return "%s.%s.%s.%s" % [mine[0], mine[1], mine[2], c[0]]
	return code


# ---------------------------------------------------------------- sala
func host(info: String) -> bool:
	stop()
	peer = ENetMultiplayerPeer.new()
	if peer.create_server(PORT, 1) != OK:
		peer = null
		return false
	multiplayer.multiplayer_peer = peer
	role = "host"
	room_info = info
	udp_out = PacketPeerUDP.new()
	udp_out.set_broadcast_enabled(true)
	udp_out.set_dest_address("255.255.255.255", DISC_PORT)
	return true


func join(ip: String) -> bool:
	stop()
	peer = ENetMultiplayerPeer.new()
	if peer.create_client(ip, PORT) != OK:
		peer = null
		return false
	multiplayer.multiplayer_peer = peer
	role = "guest"
	return true


func listen_rooms() -> void:
	if udp_in: return
	udp_in = PacketPeerUDP.new()
	if udp_in.bind(DISC_PORT) != OK:
		udp_in = null


func stop() -> void:
	if peer:
		peer.close()
	peer = null
	multiplayer.multiplayer_peer = null
	role = ""
	if udp_out: udp_out.close(); udp_out = null
	if udp_in: udp_in.close(); udp_in = null
	fight = null


func _process(dt: float) -> void:
	if udp_out and role == "host" and multiplayer.get_peers().is_empty():
		beacon_t -= dt
		if beacon_t <= 0:
			beacon_t = 1.0
			udp_out.put_packet(("%s|%s|%s" % [MAGIC, code_for(local_ip()), room_info]).to_utf8_buffer())
	if hello_wait > 0.0 and role == "host":
		hello_wait -= dt
		if hello_wait <= 0.0:
			# quem entrou não se apresentou: é uma versão antiga do jogo
			if OS.has_environment("NETDBG"): print("NET versão diferente: desconectando")
			for pid in multiplayer.get_peers():
				peer.disconnect_peer(pid)
			version_mismatch.emit()
	if udp_in:
		while udp_in.get_available_packet_count() > 0:
			var pk := udp_in.get_packet().get_string_from_utf8()
			var ip := udp_in.get_packet_ip()
			var parts := pk.split("|")
			if parts.size() >= 3 and parts[0] == MAGIC:
				room_found.emit(ip, parts[2])


func _on_peer_connected(id: int) -> void:
	if OS.has_environment("NETDBG"): print("NET conectado peer=", id, " papel=", role)
	if role == "guest" and id == 1:
		rpc_id(1, "hello_v", "%s+%s" % [Game.match_cfg.get("player", "fujango"), Game.match_cfg.get("partner", "")], PROTO)   # lutador+auxiliar
	if role == "host":
		hello_wait = 4.0


func _on_peer_disconnected(_id: int) -> void:
	_lost.call_deferred(peer)


func _falhou() -> void:
	stop()
	join_failed.emit()


## a queda avisa duas vezes: só vale para a conexão que caiu, nunca para uma sala nova
func _lost(caiu: ENetMultiplayerPeer) -> void:
	if caiu == null or caiu != peer:
		return
	var was := role
	stop()
	if was != "":
		peer_left.emit()


# ---------------------------------------------------------------- lobby
@rpc("any_peer", "reliable")
func hello_v(char_id: String, proto: int) -> void:
	if role != "host": return
	hello_wait = -1.0
	if OS.has_environment("NETDBG"): print("NET olá de ", char_id, " versão ", proto)
	var who := multiplayer.get_remote_sender_id()
	if proto != PROTO:
		rpc_id(who, "incompatible", PROTO)
		get_tree().create_timer(0.5).timeout.connect(func(): if peer: peer.disconnect_peer(who))
		version_mismatch.emit()
		return
	remote_char = char_id
	peer_joined.emit(char_id)


@rpc("authority", "reliable")
func incompatible(_host_proto: int) -> void:
	version_mismatch.emit()


@rpc("authority", "reliable")
func begin(cfg: Dictionary) -> void:
	start_match.emit(cfg)


func send_begin(cfg: Dictionary) -> void:
	rpc("begin", cfg)


## "lutador+auxiliar" que veio de quem entrou na sala
static func dupla(t: String) -> PackedStringArray:
	var p := t.split("+")
	return PackedStringArray([p[0], p[1] if p.size() > 1 else ""])


## tem alguém do outro lado agora?
func amigo_na_sala() -> bool:
	return role != "" and peer != null and not multiplayer.get_peers().is_empty()


# ---------------------------------------------------------------- luta
func send_input(arr: Array) -> void:
	if role == "guest" and peer:
		rpc_id(1, "remote_input", arr)


@rpc("any_peer", "unreliable_ordered")
func remote_input(arr: Array) -> void:
	if role == "host" and fight:
		fight.net_input(arr)


func send_state(arr: Array) -> void:
	if role == "host" and peer and not multiplayer.get_peers().is_empty():
		rpc("remote_state", arr)


@rpc("authority", "unreliable_ordered")
func remote_state(arr: Array) -> void:
	if role == "guest" and fight:
		fight.net_state(arr)


func send_event(ev: Array) -> void:
	if role == "host" and peer and not multiplayer.get_peers().is_empty():
		rpc("remote_event", ev)


@rpc("authority", "reliable")
func remote_event(ev: Array) -> void:
	if role == "guest" and fight:
		fight.net_event(ev)


func send_guest_event(ev: Array) -> void:
	if role == "guest" and peer:
		rpc_id(1, "guest_event", ev)


@rpc("any_peer", "reliable")
func guest_event(ev: Array) -> void:
	if role == "host" and fight:
		fight.net_event(ev)
