extends SceneTree

# Droższy zakup ma wydłużać lot. Próby bez przeciwników i bez steru.
const Sim = preload("res://flight/FlightSession.gd")
const Catalog = preload("res://progression/Catalog.gd")
var failures = 0
var checks = 0

func check(ok, why):
	checks += 1
	if not ok:
		failures += 1
		push_error(why)

func fly(gear, levels, hz=60):
	var run = Sim.new({"act":1,"gear":gear,"levels":levels,"record":0,"cleared":7,"assist":false,"oasis_done":true})
	run.f.foes = []
	run.f.goal = 99999999
	for i in 400 * hz:
		run.step(1.0 / hz, 0.0, run.f.ramp >= 1.0)
		if run.f.over:
			break
	check(run.f.over, "Nieskończony lot")
	return run.f.x

# Z dopalaczem tor lotu zależy od chwili wejścia w czerwone pole, więc jeden
# krok może wypaść do 3% gorzej. Cały szereg zakupów musi wydłużać lot.
func rising(row, label, slack=0.0):
	check(row[-1] > row[0] * 1.03, label + ", brak zysku z całego szeregu")
	for i in range(1, row.size()):
		check(row[i] > row[i-1] * (1.0 - slack), "%s, krok %d: %.0f m po %.0f m" % [label, i, row[i], row[i-1]])

func _initialize():
	# Latawiec, Parasol ogrodowy, Kacze lotki i Albatros.
	for wing in [2,4,7,12]:
		var title = Catalog.KIT[1][wing].name
		rising(range(11).map(func(l): return fly([4,wing,0,0],[3,l,3])), "Rampa, " + title)
		rising([0,3,6,10].map(func(l): return fly([4,wing,3,0],[l,5,3])), "Rozbieg z dopalaczem, " + title, 0.03)
		# Pojazdy pasywne ustawione od najwolniejszego.
		rising([0,1,3,5,7,9,11].map(func(c): return fly([c,wing,3,0],[3,5,3])), "Pojazd z dopalaczem, " + title, 0.03)
	# Wirniki według ceny. Bez steru i dopalacza żaden nie może być
	# wyraźnie słabszy od podobnie wycenionego szybowca.
	var rotors = [3,5,8,11,13,15]
	var solo = rotors.map(func(w): return fly([4,w,0,0],[5,5,5]))
	rising(solo, "Wirnik bez dopalacza")
	for i in rotors.size():
		var glider = [2,4,7,10,12,12][i]
		check(solo[i] > 0.75 * fly([4,glider,0,0],[5,5,5]), "Wirnik słabszy od szybowca, " + Catalog.KIT[1][rotors[i]].name)
		var slow = fly([4,rotors[i],0,0],[5,5,5],30)
		var fast = fly([4,rotors[i],0,0],[5,5,5],144)
		check(absf(slow - fast) < 0.02 * fast, "Wirnik zależny od liczby klatek: %.0f i %.0f m" % [slow, fast])
	print("Zakupy • %d kontroli • błędy %d" % [checks, failures])
	quit(1 if failures else 0)
