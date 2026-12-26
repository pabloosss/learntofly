extends SceneTree

# Kontrola lotu bez renderowania, profilu gracza i zapisu na dysk.
const Sim = preload("res://Sim.gd")
const Workshop = preload("res://Workshop.gd")
const DT = 1.0 / 60.0
var failures = 0

func check(ok, detail):
	if not ok:
		push_error(detail)
		failures += 1

func launch(wing=0):
	var run = Sim.new({"act":1,"gear":[0,wing,0,0],"levels":[0,0,0],"record":0,"cleared":0})
	for i in 100:
		if run.f.ramp >= 1.0:
			break
		run.step(DT)
	check(run.f.ramp == 1 and run.f.x == 0.0, "Start z rampy")
	return run

func fly(run, frames, steer=0.0):
	for i in frames:
		if run.f.over:
			break
		run.step(DT, steer)

func _initialize():
	var idle = launch()
	fly(idle, 1000)
	var base = idle.results()
	check(idle.f.over and idle.f.soft, "Swobodny lot kończy się miękkim lądowaniem")
	check(base.airborne > 7.0 and base.airborne < 9.0, "Czas szybowania na starcie")
	check(base.duration - base.airborne > 0.8, "Osobny czas ślizgu")
	check(base.distance >= 115 and base.distance <= 135, "Dystans pierwszego lotu")
	check(base.distance < idle.f.foes[0].x - Workshop.DISCOVERY_RANGE, "Zbyt wczesne odkrycie przeciwnika")

	var up = launch()
	var down = launch()
	fly(up, 12, 1.0)
	fly(down, 12, -1.0)
	var selected = up.f.trim
	fly(up, 50)
	fly(down, 50)
	check(is_equal_approx(selected, up.f.trim) and absf(rad_to_deg(selected)-5.0)<0.4, "Utrzymanie kąta po puszczeniu A")
	check(up.f.y > down.f.y and up.f.vx < down.f.vx, "Wymiana wysokości na prędkość")
	fly(up, 1000)
	fly(down, 1000)
	check(up.f.over and up.results().distance > base.distance + 10, "Delikatne wznoszenie wydłuża lot")
	check(down.results().distance < base.distance, "Nurkowanie skraca pierwszy lot")
	var tap = launch()
	fly(tap, 1, 1.0)
	fly(tap, 1)
	check(tap.f.trim > deg_to_rad(0.5), "Bardzo krótki ruch ginie pomiędzy klatkami")

	var aim = launch()
	aim.mouse_pitch = deg_to_rad(11.0)
	fly(aim, 30)
	aim.mouse_pitch = null
	fly(aim, 12)
	check(is_equal_approx(rad_to_deg(aim.f.trim), 11.0), "Kąt wybrany myszą")
	aim.step(DT, 0.0, false, false, false, true)
	check(is_zero_approx(aim.f.trim), "S lub prawy przycisk wyrównuje lot")
	var begin = launch()
	fly(begin, 1000, -1.0)
	check(begin.results().airborne > 4.0 and begin.f.soft, "D na papierowym skrzydle kończy lot zbyt wcześnie")
	var hard = launch(1)
	fly(hard, 45, -1.0)
	fly(hard, 180)
	check(hard.f.over and not hard.f.soft and not hard.report.is_empty(), "Strome uderzenie")
	var recovery = launch(1)
	fly(recovery, 120, 1.0)
	check(recovery.f.stall, "Przeciągnięcie po długim wznoszeniu")
	recovery.step(DT, 0.0, false, false, false, true)
	fly(recovery, 120)
	check(not recovery.f.stall and recovery.f.vx > recovery.stall_speed, "Odzyskanie prędkości po wyrównaniu")

	var near = launch()
	near.f.x = 340.0
	near.f.y = 25.0
	fly(near, 20)
	check(near.f.guided, "Asysta w pobliżu przeszkody")
	fly(near, 12, 1.0)
	fly(near, 90)
	check(not near.f.guided and is_zero_approx(near.guidance), "Asysta nadpisuje ręczny ster")
	var rotor = launch(3)
	fly(rotor, 12, 1.0)
	check(rotor.f.trim > selected, "Reakcja wirnika na ster")
	var skip = launch()
	skip.f.x = 2300.0
	for i in 3:
		skip.f.y = 0.01
		skip.f.vx = 30.0
		skip.free_climb = -2.0
		skip.step(DT, 0.0, false, false, false, true)
		if i<2:
			check(skip.f.vy>0 and not skip.sliding and skip.f.splash>0, "Odbicie od wody")
	check(skip.skip_count == 2 and skip.sliding, "Maksymalnie dwa odbicia")
	print("Próba lotu • bez sterowania %d m / %.2f s • krótko A %d m / %.2f s • krótko D %d m • błędy %d" % [base.distance,base.airborne,up.results().distance,up.results().airborne,down.results().distance,failures])
	quit(1 if failures else 0)
