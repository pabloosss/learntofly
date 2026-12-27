extends SceneTree

## Gra w pamięci, z kontrolowanym błędem zapisu. Nie używa katalogu profilu.
const Locker = preload("res://ui/Locker.gd")
const Reveal = preload("res://ui/Reveal.gd")

class Pilot extends "res://Main.gd":
	var can_save = false

	func _ready() -> void:
		saving = false
		s = initial()
		s.audio = false
		s.motion = false
		meta.setup(self)
		set_physics_process(false)

	func save_game() -> bool:
		return can_save

var failures = 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var pilot = Pilot.new()
	root.add_child(pilot)
	pilot.Loot.grant(pilot.s, "r04")
	pilot.Loot.grant(pilot.s, "wood")
	pilot.go("locker")
	var expected = pilot.s.duplicate(true)
	var panel = pilot.get_child(0)
	check(panel is Locker, "Panel wyposażenia")
	panel._choose("r04")
	check(pilot.s == expected, "Nieudany zapis usuwa oznaczenie nowości")
	pilot.get_child(0)._toggle("r04")
	check(pilot.s == expected, "Nieudany zapis zmienia wyposażenie")
	pilot.can_save = true
	pilot.get_child(0)._toggle("r04")
	check(pilot.Loot.equipped(pilot.s, "r04"), "Założenie reliktu po przywróceniu zapisu")
	await process_frame
	pilot.go("shop")
	pilot.offer("wood", false)
	pilot.can_save = false
	expected = pilot.s.duplicate(true)
	pilot.unseal("wood")
	check(pilot.page == "offer" and pilot.s == expected, "Błąd zapisu zużył skrzynkę")
	pilot.can_save = true
	pilot.s.motion = true
	pilot.unseal("wood")
	expected = pilot.s.duplicate(true)
	var display = pilot.get_child(0)
	check(display is Reveal and pilot.s.opened == 1, "Uruchomienie taśmy")
	var prize = pilot.Loot.info(pilot.outcome.prizes[0])
	var labels = display.cards[Reveal.STOP].find_children("*", "Label", true, false)
	check(labels.any(func(label): return label.text == prize.name), "Niezgodność taśmy z wylosowanym przedmiotem")
	display._advance(Reveal.ROLL_SECONDS)
	check(is_equal_approx(display.offset, float(Reveal.STOP)), "Taśma nie zatrzymała się na wygranej")
	display._skip()
	display._skip()
	check(display.fired and pilot.s == expected, "Powtórne pominięcie zmieniło wynik")
	pilot.finish_prize()
	check(pilot.page == "cargo" and pilot.s.opened == 1 and pilot.s.chests == 0, "Powrót do ładowni")
	pilot.queue_free()
	await process_frame
	if not failures:
		print("PASS  •  cofanie zmian wyposażenia, historia i pomijanie taśmy")
	quit(1 if failures else 0)
