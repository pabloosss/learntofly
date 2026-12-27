extends SceneTree

## Test powiązań między interfejsem, symulacją i postępem gracza.
## Stan żyje tylko w pamięci, także przy uruchomieniu bez flag testowych.
class TestPilot extends "res://Main.gd":
	func _ready() -> void:
		saving = false
		s = initial()
		s.audio = false
		s.motion = false
		meta.setup(self)
		set_physics_process(false)

var u
var failures = 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _press(label: String) -> void:
	for item in u.find_children("*", "Button", true, false):
		if item.text == label or item.accessibility_name == label:
			item.pressed.emit()
			return
	_check(false, "Brak przycisku „%s” na ekranie %s." % [label, u.page])

func _profile() -> void:
	u.go("player")
	u.meta.allocate(u,0,1)
	_check(u.s.stats[0] == 0, "Punkt przyznany przed pierwszym awansem.")
	u.s.xp = 7500
	u.Loot.grant(u.s,"b0",10)
	u.go("player")
	_press("+5")
	_check(u.s.stats[0] == 5 and u.meta.effects(u).fuel > 1, "Nie działa premia punktów.")
	_press("Rozdaj od nowa")
	_check(u.s.stats[0] == 0 and u.meta.effects(u).fuel == 1, "Niepełny zwrot punktów.")
	u.go("cargo")
	_check(u.page=="cargo" and u.s.opened==0,"Podgląd zużył skrzynkę lub otwarto złą zakładkę.")
	u.offer("b0")
	u.unseal("b0")
	_check(u.page=="prize" and u.s.opened==1 and u.s.chests==9,"Otwarcie pierwszej skrzynki.")
	_check(u.Loot.info(u.outcome.prizes[0]).kind=="relic","Gwarantowany relikt.")
	u.Loot.grant(u.s,"r04")
	u.Loot.grant(u.s,"s00")
	u.Loot.toggle(u.s,"r04")
	u.Loot.toggle(u.s,"s00")
	_check(u.meta.effects(u).costume=="s00" and u.meta.effects(u).fuel==1.25,"Strój lub relikt.")
	_check(u.meta.effects(u,true).fuel==1.0,"Premia reliktu w turnieju.")
	u.finish_prize()
	_check(u.page=="cargo","Powrót do ładowni po otwarciu skrzynki.")
	u.go("locker",0)
	u.go("shop")
	u.go("cargo")
	u.cargo_choice="b0"
	u.open_many("b0")
	_check(u.page=="cargo" and u.s.opened==10 and u.s.chests==0,"Otwarcie wszystkich skrzynek naraz.")
	u.router.act(u,"back")
	u.router.act(u,"back")
	_check(u.page=="work","Esc zamyka listę nagród, a potem wraca do warsztatu.")
	u.meta.improve(u, 0)
	_check(u.s.ench.is_empty(), "Ulepszenie w Akcie I.")

func _expedition() -> void:
	u.s.act = 2
	u.s.levels = [10,10,10]
	u.s.cash = 1000000
	u.meta.improve(u, 2)
	u.meta.improve(u, 3)
	_check(u.s.ench.is_empty(), "Ulepszono pusty hak lub brak napędu.")
	u.s.gear = [11,17,16,11]
	for slot in range(4):
		u.s.owned.append(u.gear(slot).id)
	u.go("expeditions")
	_press("Zadania")
	_press("Przyjmij")
	_check(u.s.contract == 0, "Przyjęcie kontraktu.")
	_press("Trasa")
	_press("Wyzwij")
	_check(u.s.boss_id == 0, "Wybór bossa.")
	_press("LECIMY!")
	if u.page != "flight":
		_check(false, "Strzałka nie rozpoczyna lotu.")
		return
	for frame in range(60 * 190):
		u.sim.step(1.0 / 60.0, 0.0, true)
		if u.sim.f.over:
			break
	_check(u.sim.defeated and u.sim.f.over, "Nie udało się pokonać morsa.")
	u._land()
	_check(u.s.hearts == 1 and u.s.kills[0] == 1 and u.page == "results", "Rozliczenie bossa.")
	_check(u.s.cash == 1000000 + u.result.cash, "Saldo nie zgadza się z wynikiem.")
	u.open_research(0, u.s.gear[0], -3)
	var item: String = u.gear(0).id
	var before: int = u.s.cash
	for rank in range(1, 11):
		_press("Ulepsz na +%d" % rank)
	_check(u.s.cash == before - 220000 and u.s.hearts == 1, "Nieprawidłowy koszt +10.")
	_press("Ulepsz na +11")
	_check(u.s.ench.get(item) == 11 and u.s.hearts == 0, "Nieprawidłowe rozliczenie serca.")
	before = u.s.cash
	_press("Brakuje serca")
	_check(u.s.cash == before and u.s.ench.get(item) == 11, "Zakup +12 mimo braku serca.")
	u.go("expeditions")
	_press("Zdejmij")
	_check(u.meta.boss(u).is_empty(), "Nieprzywrócona swobodna wyprawa.")

func _rewards() -> void:
	var flight = {"distance":8100, "altitude":120, "duration":25, "fuel":0.50, "boss":false}
	for i in range(3):
		u.meta.settle(u, flight)
	_check(u.meta.completed(u.s) == 3, "Nie zaliczono wszystkich celów dziennych.")
	var before: int = u.s.cash
	u.meta.settle(u, flight)
	_check(u.s.cash == before, "Powtórna wypłata za ten sam dzień.")
	u.s.calendar.day -= 1
	u.meta.refresh_day(u.s)
	_check(u.meta.completed(u.s) == 0, "Zadania nie wyzerowały się wraz ze zmianą daty.")
	u.s.gear[2] = 0
	u.meta.settle(u, flight)
	_check(u.s.jobs[0] == 1, "Brak postępu kontraktu.")
	u.s = bytes_to_var(var_to_bytes(u.s))
	u.meta.setup(u)
	before = u.s.cash
	u.meta.settle(u, flight)
	_check(u.s.jobs[0] == 0 and u.s.contract == -1 and u.s.cash >= before + 4000, "Utracony kontrakt po wczytaniu.")
	u.duo = 1
	var old = u.s.duplicate(true)
	u.meta.settle(u, flight)
	_check(u.meta.effects(u).fuel == 1 and u.s == old, "Pojedynek zmienia kampanię lub uwzględnia bonusy.")

func _run() -> void:
	u = TestPilot.new()
	root.add_child(u)
	_profile()
	await process_frame
	_expedition()
	await process_frame
	_rewards()
	u.queue_free()
	await process_frame
	if failures == 0:
		print("PASS  •  postać, skrzynki, wyprawy, boss, ulepszenia, zadania, kontrakt i pojedynek")
	quit(0 if failures == 0 else 1)
