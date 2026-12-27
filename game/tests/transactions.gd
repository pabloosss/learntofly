extends SceneTree

## Pełny dysk jest symulowany przez save_game. Próby nie otwierają plików użytkownika.
class Pilot extends "res://Main.gd":
	var attempts := 0
	func _ready():
		saving = false
		s = initial()
		meta.setup(self)
		progress.setup(s)
		s.motion = false
		s.audio = false
		set_physics_process(false)
	func save_game():
		attempts += 1
		return false

var failures := 0
var pilot: Pilot

func reject(action: Callable, label: String):
	var before = pilot.s.duplicate(true)
	var attempts = pilot.attempts
	var current = pilot.page
	action.call()
	if pilot.attempts != attempts + 1 or pilot.s != before or pilot.page != current:
		push_error("Utrata spójności po odmowie zapisu • " + label)
		failures += 1
		pilot.s = before
		pilot.page = current

func _initialize():
	run.call_deferred()

func run():
	pilot = Pilot.new()
	root.add_child(pilot)
	var u = pilot
	u.s.oasis_done = true
	u.s.xp = 800
	u.s.bp = 100
	u.page = "base"
	reject(u.Acts.expand.bind(u, 1), "gwiazdka w bazie")
	reject(u.progress.buy.bind(u, 0), "kalendarz")
	reject(u.rewards._medal_info.bind(u,null,49,true), "ukryty medal")
	reject(u.meta.allocate.bind(u,1,1), "punkt postaci")
	u.s.stats[1] = 1
	reject(u.meta.refund.bind(u), "zwrot punktów")
	u.modes.mode = "arcade"
	var sheet = u.modes.sheet(u.s)
	sheet.levels[0] = 1
	reject(u.modes.change_part.bind(u,4,-1), "zmiana rampy Arcade")
	reject(u.modes.reset_parts.bind(u), "reset Arcade")
	u.modes.mode = ""
	u.Acts.travel(u.s,2)
	u.s.cash = 100000
	u.s.hearts = 1
	u.s.ench.plank = 10
	reject(u.meta.improve.bind(u,0), "serce i ulepszenie")
	reject(u.meta.toggle_selection.bind(u,"boss_id",0,"bosses"), "wybór bossa")
	reject(u.meta.toggle_selection.bind(u,"contract",0,"contracts"), "przyjęcie kontraktu")
	u.free()
	await process_frame
	print("Odmowa zapisu • 10 operacji • błędy ", failures)
	quit(1 if failures else 0)
