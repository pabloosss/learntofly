extends Node

## Dwa niezależne loty w prywatnej sieci. Nie replikujemy drzewa,
## rozgrywki, stanu kampanii ani przedmiotów. Żadnego deserializowania Variant.
##
## Nazwy klas ENet są rozwiązywane dopiero na komputerze. Ten sam plik
## ładuje się też w eksporcie Web bez wbudowanego ENet.

const PORT = 38642
const INTERVAL = 1.0/20.0
const RESUPPLY_MS = 12000
const HELLO = 1
const WELCOME = 2
const GO = 3
const POSITION = 4
const RESUPPLY = 5
const LAND = 6
const RELIABLE = 1
const TIMEOUT_MS = 10000
enum {IDLE, WAITING, JOINING, HANDSHAKE, LOBBY, IN_FLIGHT}

var _mode = IDLE
var _host = false
var _net
var _peer
var _view
var _addresses: Array[String] = []
var _ip = ""
var _server_ip = ""
var _index = 0
var _expires_at = 0
var _target: Dictionary = {}
var _replica: Dictionary = {}
var _remote_down = false
var _local_down = false
var _help = false
var _next_rx = 0
var _next_tx = 0
var _sent_time = 0.0
var _field: LineEdit
var _section: Control
var _hud: Label
var _status: Label
var _joined_ip = ""
var _message = ""
var _message_until = 0

func _ready() -> void:
	set_process(_net != null)

func online() -> bool:
	return _mode == IN_FLIGHT and _net != null and _peer != null

func _available() -> bool:
	return not OS.has_feature("web") and ClassDB.class_exists("ENetConnection")

func _trusted_ip(address: String) -> bool:
	if not address.is_valid_ip_address() or ":" in address:
		return false
	var fields = address.split(".")
	if fields.size() != 4:
		return false
	for field in fields:
		if field != str(int(field)) or int(field) < 0 or int(field) > 255:
			return false
	if address == "127.0.0.1":
		return true
	var a = int(fields[0])
	var b = int(fields[1])
	return a == 10 or (a == 172 and b >= 16 and b <= 31) or (a == 192 and b == 168) or (a == 169 and b == 254)

func _local_ips() -> void:
	_addresses.clear()
	for address in IP.get_local_addresses():
		if address != "127.0.0.1" and _trusted_ip(address) and not address in _addresses:
			_addresses.append(address)
	if _addresses.is_empty():
		_addresses.append("127.0.0.1")
	_index = clampi(_index, 0, _addresses.size()-1)

func show_page(u, _page: String, _arg: int) -> void:
	leave()
	_view = u
	u.duo = 0
	if _available():
		_local_ips()
	var paper = u.paper(Rect2(119, 87, 1040, 632), -1.6, "plain", "tape")
	u.btn(paper, "Wróć", Rect2(938, -13, 160, 61), u.go.bind("work"), 35, "back")
	u.txt(paper, "Multiplayer", Rect2(73, 24, 879, 90), 68, "hand", "#304658", "center")
	var divider = Line2D.new()
	divider.points = PackedVector2Array([Vector2(490,130),Vector2(488,421),Vector2(490,588)])
	divider.default_color = Color("#40576e7a")
	divider.width = 2.0
	divider.antialiased = true
	paper.add_child(divider)
	u.txt(paper, "Pojedynek", Rect2(33, 125, 424, 63), 45, "hand", "#903c2f", "center")
	u.txt(paper, "Na jednym komputerze", Rect2(31, 188, 426, 40), 30, "body", "#323f42", "center")
	u.pic(paper, "photo", Rect2(43, 251, 157, 118)).rotation_degrees = -4
	u.pic(paper, "running", Rect2(296, 238, 157, 118)).rotation_degrees = 4
	u.txt(paper, "VS", Rect2(211, 263, 71, 76), 54, "marker", "#993827", "center")
	u.txt(paper, "Dwa loty na zmianę, ten sam sprzęt. Wygrywa lepszy dystans. Wyniki nie zmieniają kampanii.", Rect2(43, 375, 406, 121), 26, "body", "#3b474c", "center")
	u.btn(paper, "Gramy!", Rect2(99, 508, 285, 86), _duel, 51, "go")
	u.txt(paper, "Wspólny lot", Rect2(512, 125, 509, 63), 45, "hand", "#285c52", "center")
	u.txt(paper, "Dwa komputery w jednej sieci LAN", Rect2(512, 188, 509, 41), 29, "body", "#323f42", "center")
	_section = Control.new()
	_section.position = Vector2(510,236)
	_section.size = Vector2(510,374)
	_section.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(_section)
	_refresh()

func _duel() -> void:
	var main = _view
	leave()
	main.duo = 1
	main.go("ready")

func _refresh(message: String = "") -> void:
	if not is_instance_valid(_view) or not is_instance_valid(_section):
		return
	var u = _view
	var root = _section
	for child in root.get_children():
		root.remove_child(child)
		child.queue_free()
	_field = null
	_status = null
	if not _available():
		u.pic(root, "team", Rect2(194, 34, 112, 93))
		u.txt(root, "Wspólny lot przez LAN jest dostępny w wersji na komputer. W przeglądarce zagracie na zmianę.", Rect2(37, 143, 431, 162), 29, "body", "#42566a", "center")
		return
	if _mode == IDLE:
		if _addresses.size() > 1:
			u.btn(root, "Twój adres    %s    ›" % _addresses[_index], Rect2(44, 0, 409, 51), _change_address, 30, "buy")
		else:
			var title = "Twój adres    %s" % _addresses[0]
			if _addresses[0] == "127.0.0.1":
				title = "Brak sieci LAN. Test na tym komputerze."
			u.txt(root, title, Rect2(10, 0, 485, 51), 26, "body", "#42566a", "center")
		u.btn(root, "Utwórz pokój", Rect2(77, 60, 346, 67), _create_room, 36, "box")
		u.txt(root, "albo wpisz adres gospodarza", Rect2(19, 127, 463, 53), 28, "hand", "#515664", "center")
		_field = LineEdit.new()
		_field.position = Vector2(34, 184)
		_field.size = Vector2(245, 60)
		_field.max_length = 15
		_field.placeholder_text = "192.168.1.25"
		_field.text = _ip
		_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
		_field.add_theme_color_override("font_color", Color("#203749"))
		_field.add_theme_color_override("caret_color", Color("#26364f"))
		_field.add_theme_color_override("font_placeholder_color", Color("#70858f"))
		_field.add_theme_font_size_override("font_size", 25)
		var style = StyleBoxFlat.new()
		style.bg_color = Color("#e6f3f5")
		style.border_color = Color("#4b6a79")
		style.set_border_width_all(2)
		style.set_corner_radius_all(3)
		_field.add_theme_stylebox_override("normal", style)
		root.add_child(_field)
		_field.text_changed.connect(_input_ip)
		_field.text_submitted.connect(_join)
		u.btn(root, "Dołącz", Rect2(292, 181, 176, 65), _join_click, 36, "buy")
		var info = "Wciśnij F, by wysłać paliwo raz na 12 s.\nKażdy rozwija własną postać."
		if not message.is_empty():
			info = message
		_status = u.txt(root, info, Rect2(25, 251, 453, 102), 25, "body", "#394960" if message.is_empty() else "#9d3e2e", "center")
	else:
		var tip = "Twój adres    %s" % _server_ip if _host else "Adres pokoju    %s" % _server_ip
		u.txt(root, tip, Rect2(8, 7, 485, 55), 30, "body", "#27586b", "center")
		if _mode == LOBBY:
			var who = "Gość    %s" % _joined_ip if _host else "Połączenie z gospodarzem gotowe."
			u.txt(root, who, Rect2(22, 62, 457, 51), 28, "body", "#2d6948", "center")
			if _host:
				u.btn(root, "Lecimy!", Rect2(94, 139, 306, 89), _host_start, 49, "go")
			else:
				u.txt(root, "Czekaj na start gospodarza.", Rect2(19, 116, 461, 101), 34, "hand", "#2d6948", "center")
		else:
			u.pic(root, "plane", Rect2(200, 66, 94, 73))
			var status = "Przekaż adres drugiej osobie.\nCzekam na jej dołączenie…" if _mode == WAITING else "Łączenie z partnerem…"
			u.txt(root, status, Rect2(18, 146, 462, 93), 28, "body", "#394960", "center")
		u.btn(root, "Rozłącz", Rect2(116, 272, 264, 65), _cancel, 34, "warn")

func _change_address() -> void:
	_index = (_index + 1) % _addresses.size()
	_refresh()

func _input_ip(text: String) -> void:
	_ip = text.strip_edges()

func _join_click() -> void:
	if is_instance_valid(_field):
		_join(_field.text)

func _join(address: String) -> void:
	_input_ip(address)
	if not _trusted_ip(_ip):
		if is_instance_valid(_status):
			_status.text = "Wpisz lokalny adres IPv4, np. 192.168.1.25."
			_status.add_theme_color_override("font_color", Color("#983b2d"))
		return
	_open(false, _ip)

func _create_room() -> void:
	_open(true, _addresses[_index])

func _open(as_host: bool, address: String) -> void:
	if _mode != IDLE or not _available() or not _trusted_ip(address):
		return
	_server_ip = address
	_host = as_host
	_net = ClassDB.instantiate("ENetConnection")
	var err = _net.create_host_bound(address, PORT, 1, 2) if as_host else _net.create_host(1, 2)
	if err != OK:
		_net = null
		_refresh("Nie można otworzyć portu UDP %d. Sprawdź adres i spróbuj ponownie." % PORT)
		return
	if _host:
		_mode = WAITING
	else:
		_mode = JOINING
		_peer = _net.connect_to_host(address, PORT, 2)
		if _peer == null:
			_cancel("Nie udało się rozpocząć połączenia.")
			return
		_expires_at = Time.get_ticks_msec() + TIMEOUT_MS
	set_process(true)
	_refresh()

func _cancel(message: String = "") -> void:
	_reset_connection()
	_refresh(message)

func _reset_connection() -> void:
	set_process(false)
	if _peer != null and _peer.is_active():
		_peer.peer_disconnect_now()
	_peer = null
	if _net != null:
		_net.destroy()
	_net = null
	_mode = IDLE
	_host = false
	_joined_ip = ""
	_server_ip = ""
	_target = {}
	_replica = {}
	_remote_down = false
	_local_down = false
	_sent_time = 0.0
	_expires_at = 0
	_next_tx = 0
	_next_rx = 0
	_help = false
	_message = ""
	_message_until = 0

func leave() -> void:
	_reset_connection()
	_view = null
	_field = null
	_hud = null
	_section = null
	_status = null

func _exit_tree() -> void:
	leave()

func _disconnected(reason: String) -> void:
	if _mode == IN_FLIGHT and is_instance_valid(_hud):
		_hud.text = "Partner odłączył się. Leć dalej solo."
	_reset_connection()
	if is_instance_valid(_view) and _view.page == "team":
		_refresh(reason)

func _process(_dt: float) -> void:
	if _net == null or not is_instance_valid(_view):
		leave()
		return
	if _mode != IN_FLIGHT and _view.page != "team":
		leave()
		return
	if _mode == IN_FLIGHT and _view.page == "results":
		_landed()
	if _expires_at != 0 and Time.get_ticks_msec() > _expires_at:
		_disconnected("Brak odpowiedzi. Sprawdź IPv4 gospodarza, sieć LAN i port UDP %d." % PORT)
		return
	# Budżet zdarzeń zapobiega zablokowaniu głównej pętli przez pakiety.
	for _i in range(32):
		if _net == null:
			break
		var event = _net.service(0)
		match event[0]:
			0: break
			1: _connected(event[1])
			3:
				var data: PackedByteArray = event[1].get_packet()
				if event[1] == _peer:
					_read(data, event[3])
			_:
				_disconnected("Połączenie zostało zamknięte.")
				break

func _connected(peer) -> void:
	if _mode != WAITING and _mode != JOINING:
		peer.peer_disconnect_now()
		return
	var ip: String = peer.get_remote_address()
	if not _trusted_ip(ip) or (not _host and ip != _server_ip):
		peer.peer_disconnect_now()
		return
	_peer = peer
	_joined_ip = ip
	_mode = HANDSHAKE
	_expires_at = Time.get_ticks_msec() + TIMEOUT_MS
	_peer.set_timeout(8, 2500, 7000)
	if not _host:
		_emit(HELLO)

# Sygnatura gry, wersja protokołu, kod zdarzenia. Wyłącznie pozycja ma dane.
func _emit(code: int) -> bool:
	if _peer == null or not _peer.is_active():
		return false
	var ok = _peer.send(0, PackedByteArray([75, 67, 1, code]), RELIABLE) == OK
	if ok:
		_net.flush()
	return ok

func _read(buffer: PackedByteArray, channel: int) -> void:
	if buffer.size() < 4 or buffer[0] != 75 or buffer[1] != 67 or buffer[2] != 1:
		return
	if channel == 1 and buffer[3] == POSITION and buffer.size() == 17 and online() and not _remote_down:
		var x = buffer.decode_float(4)
		var y = buffer.decode_float(8)
		var a = buffer.decode_float(12)
		if not is_finite(x) or not is_finite(y) or not is_finite(a):
			return
		if x < 0 or x > 10000000 or y < -50 or y > 200000 or absf(a) > TAU or buffer[16] > 101:
			return
		_target = {"x": x, "y": maxf(0.0,y), "angle": a, "fuel": int(buffer[16])}
		return
	if channel != 0 or buffer.size() != 4:
		return
	match buffer[3]:
		HELLO:
			if _host and _mode == HANDSHAKE and _emit(WELCOME):
				_lobby()
		WELCOME:
			if not _host and _mode == HANDSHAKE:
				_lobby()
		GO:
			if not _host and _mode == LOBBY:
				_begin()
		LAND:
			if online():
				_remote_down = true
		RESUPPLY:
			var now = Time.get_ticks_msec()
			if online() and _view.page == "flight" and not _local_down and not _remote_down and now >= _next_rx:
				_next_rx = now + RESUPPLY_MS
				_help = true

func _lobby() -> void:
	_expires_at = 0
	_mode = LOBBY
	_refresh()

func _host_start() -> void:
	if _host and _mode == LOBBY and _emit(GO):
		_begin()

func _begin() -> void:
	if not is_instance_valid(_view) or _view.page != "team":
		leave()
		return
	_mode = IN_FLIGHT
	_view.duo = 0
	_view.go("flight")

func _landed() -> void:
	if not _local_down:
		_local_down = true
		_emit(LAND)

func flight_ui(u) -> void:
	if not online():
		return
	var root = ColorRect.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.color = Color("#fff9e6d9")
	root.size = Vector2(422, 55)
	root.position = Vector2(420, 731)
	root.rotation_degrees = -0.8
	u.add_child(root)
	_hud = u.txt(root, "F     Pomóż partnerowi", Rect2(3, 0, 416, 55), 23, "body", "#273d50", "center")

func _flash(text: String) -> void:
	_message = text
	_message_until = Time.get_ticks_msec() + 1500

func _input(event: InputEvent) -> void:
	if not online() or _local_down or not is_instance_valid(_view) or _view.page != "flight":
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F:
		_send_help()

func _send_help() -> void:
	if not online() or _remote_down or _target.is_empty() or _local_down:
		return
	var now = Time.get_ticks_msec()
	if now < _next_tx:
		return
	if _target.fuel == 101:
		_flash("Partner leci bez dopalacza.")
	elif _target.fuel >= 100:
		_flash("Partner ma pełny bak.")
	elif _emit(RESUPPLY):
		_next_tx = now + RESUPPLY_MS
		_flash("Wysłano paliwo!")

func tick(_u, f: Dictionary, dt: float) -> void:
	if not online():
		if not f.companions.is_empty():
			f.companions.clear()
		return
	if f.over:
		_landed()
	if _help and not _local_down:
		_help = false
		if f.mode != 0:
			var previous = float(f.fuel)
			f.fuel = minf(1.0, previous + 0.20)
			if f.mode == 3:
				f.charges = ceili(f.fuel * f.max_charges - 0.0001)
			_flash("Paliwo od partnera!  +%d%%" % roundi((f.fuel - previous) * 100.0))
	if _remote_down:
		f.companions.clear()
	elif not _target.is_empty():
		if _replica.is_empty():
			_replica = {"x": _target.x, "y": _target.y, "angle": _target.angle, "name": "Partner"}
		var factor = 1.0 - exp(-32.0 * dt)
		_replica.x = lerpf(_replica.x, _target.x, factor)
		_replica.y = lerpf(_replica.y, _target.y, factor)
		_replica.angle = lerp_angle(_replica.angle, _target.angle, factor)
		f.companions = [_replica]
	var now = Time.get_ticks_msec()
	if is_instance_valid(_hud):
		var message = "F     Prześlij 20% paliwa"
		if not _target.is_empty() and _target.fuel < 101:
			message += "      Partner  %d%%" % _target.fuel
		if _remote_down:
			message = "Partner wylądował. Dokończ lot!"
		elif now < _message_until:
			message = _message
		elif now < _next_tx:
			message = "Kolejny kanister za %d s" % ceili((_next_tx - now) / 1000.0)
		elif not _target.is_empty() and _target.fuel == 101:
			message = "Partner leci bez dopalacza."
		_hud.text = message
	_sent_time += dt
	if _sent_time < INTERVAL or _local_down:
		return
	_sent_time = fmod(_sent_time, INTERVAL)
	var packet = PackedByteArray([75, 67, 1, POSITION])
	packet.resize(17)
	packet.encode_float(4, maxf(float(f.x), 0.0))
	packet.encode_float(8, float(f.y))
	packet.encode_float(12, float(f.angle))
	packet[16] = clampi(roundi(f.fuel*100),0,100) if f.mode != 0 else 101
	_peer.send(1, packet, 0)
