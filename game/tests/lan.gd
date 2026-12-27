extends SceneTree

const Team = preload("res://net/Team.gd")
const World = preload("res://world/World.gd")
const Packet = preload("res://net/FlightPacket.gd")
const DT = 1.0 / 144
var failures = 0

class Player extends Node:
	var page = "team"
	var duo = 0

	func go(screen):
		page = screen

func check(ok: bool, message: String):
	if not ok:
		push_error(message)
		failures += 1

func state(m: float, rate: float):
	return {"x":World.map_m(m, rate), "scale_dist":rate, "y":14.0, "angle":.21,
		"fuel":.5, "mode":1, "over":false, "companions":[]}

func _initialize():
	run.call_deferred()

func run():
	for sending in [1.0, 4.0, 1201.0]:
		for receiving in [1.0, 4.0, 1201.0]:
			for meters in [5998.0, 6000.0, 6002.0, 7050.0]:
				var sample = Packet.decode(Packet.encode(state(meters, sending)))
				var guest = Packet.follow({}, sample, receiving, DT)
				check(guest.x == World.map_m(meters, receiving), "Pozycja zależy od mnożnika partnera")
				var moved = Packet.follow(guest, Packet.decode(Packet.encode(state(meters + 5, sending))), receiving, DT)
				check(guest.m == meters and moved.m > meters and moved.m < meters + 5, "Skok lub zmiana poprzedniej próbki")
	if "--loopback" in OS.get_cmdline_user_args():
		await loopback()
	if failures == 0:
		print("PASS  •  pozycje LAN, 9 par mnożników i przekroczenie oazy")
	quit(1 if failures else 0)

func loopback():
	var host = Team.new()
	var guest = Team.new()
	var pair = [host, guest]
	for team in pair:
		var player = Player.new()
		root.add_child(player)
		player.add_child(team)
		team._view = player
	host._open(true, "127.0.0.1")
	guest._open(false, "127.0.0.1")
	var first = state(6357, 1.0)
	var second = state(6400, 9.0)
	var sent = false
	for i in 300:
		await process_frame
		OS.delay_msec(2)
		if host._mode == Team.LOBBY and guest._mode == Team.LOBBY:
			host._host_start()
		if host.online() and guest.online():
			host.tick(null, first, DT)
			guest.tick(null, second, DT)
			if not first.companions.is_empty() and not sent:
				host._send_help()
				sent = true
			if second.fuel > .5 and not second.companions.is_empty():
				break
	check(host.online() and guest.online(), "Połączenie ENet na 127.0.0.1")
	check(not first.companions.is_empty() and first.companions[0].x == 6400, "Pozycja gościa")
	check(not second.companions.is_empty() and second.companions[0].x == World.map_m(6357, 9.0), "Pozycja gospodarza")
	check(is_equal_approx(second.fuel, .7) and first.fuel == .5, "Przesłanie paliwa")
	for team in pair:
		team.get_parent().free()
