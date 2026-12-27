extends SceneTree

## Przejście przez wszystkie ekrany bez myszy. Każdy widoczny przycisk musi być
## osiągalny strzałkami, a Esc z każdego miejsca prowadzi do warsztatu.
class Pilot extends "res://Main.gd":
	func _ready():
		saving = false
		s = initial()
		meta.setup(self)
		progress.setup(s)
		s.motion = false
		s.audio = false
		s.started = true
		set_physics_process(false)

const PAGES = [["work",0],["catalog",0],["catalog",1],["catalog",2],["catalog",3],["expeditions",0],["tasks",0],["tasks",1],
	["modes",0],["locker",0],["locker",1],["locker",2],["cargo",0],["shop",0],["shop",8],["player",0],["medals",0],
	["stats",0],["base",0],["team",0],["team",1],["team",2],["team",3],["settings",0],["settings",1],["settings",2],
	["settings",3],["settings",4],["saves",0],["help",0]]
var u
var failures := 0
var seen := 0

func check(ok: bool, message: String):
	if not ok:
		failures += 1
		push_error(message)

func _initialize():
	run.call_deferred()

func tap(key: Key):
	var ev = InputEventKey.new()
	ev.keycode = key
	ev.pressed = true
	u._unhandled_key_input(ev)

func pad(index: JoyButton):
	var ev = InputEventJoypadButton.new()
	ev.button_index = index
	ev.pressed = true
	u.nav.device(ev)
	u._unhandled_input(ev)

func reach(label: String):
	var nav = u.nav
	nav.current = null
	var list = nav._targets()
	if list.is_empty():return
	var open = [nav._start(list)]
	var found = {open[0]:true}
	while not open.is_empty():
		var node = open.pop_back()
		# Wejście na listę odsłania także jej przewinięte pozycje.
		nav.current = node
		var near = nav._targets()
		for dir in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			var next = nav._next(node,dir,near)
			if next!=null and not found.has(next):
				found[next] = true
				open.append(next)
	nav.current = null
	for node in list:
		seen += 1
		check(found.has(node),"%s: strzałki nie dochodzą do „%s”"%[label,node.accessibility_name if node is Button else node.name])

func tour(act: String):
	for entry in PAGES:
		u.go(entry[0],entry[1])
		await process_frame
		await process_frame
		var label = "%s %s/%d"%[act,entry[0],entry[1]]
		check(is_instance_valid(u.screen),label+": brak ekranu")
		reach(label)
		# Kursor włącza się pierwszym naciśnięciem i zawsze wskazuje istniejące pole.
		for key in [KEY_DOWN,KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_UP]:tap(key)
		check(not u.nav.shown or u.nav._targets().is_empty() or is_instance_valid(u.nav.current),label+": zgubiony kursor")
		for i in 4:
			if u.page in ["work","title"]:break
			tap(KEY_ESCAPE)
		check(u.page in ["work","title"],label+": Esc zatrzymał się na „%s”"%u.page)

func windows():
	for i in 12:u.Loot.grant(u.s,"r04")
	for id in ["r10","r20","r30","r40","r50"]:u.Loot.grant(u.s,id)
	u.s.closet.active = ["r10","r20","r30","r40","r50"]
	u.go("locker",0)
	tap(KEY_R)
	check(u.nav.modal()!=null,"R otwiera piec")
	var before = u.s.duplicate(true)
	tap(KEY_ENTER)
	tap(KEY_ENTER)
	check(u.nav.modal()==null and u.s==before,"Podwójny Enter w piecu nie może przetopić reliktów")
	u.locate_item("r04",true)
	check(u.nav.modal()!=null,"Wybór reliktu do zamiany")
	tap(KEY_ESCAPE)
	check(u.nav.modal()==null and u.page=="locker","Esc zamyka samo okno")
	u.go("settings",1)
	u.settings_origin = ["work",0]
	u.go("settings",1)
	before = u.s.duplicate(true)
	u.find_child("Reset",true,false).pressed.emit()
	tap(KEY_ENTER)
	tap(KEY_ENTER)
	check(u.page=="settings" and u.s==before,"Podwójny Enter nie zeruje zapisu")
	u.go("work")

func gamepad():
	u.go("work")
	pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(u.page=="expeditions" and u.controls.pad,"RB przechodzi do Wyprawy")
	pad(JOY_BUTTON_LEFT_SHOULDER)
	pad(JOY_BUTTON_BACK)
	check(u.page=="team","View otwiera Ekipę")
	pad(JOY_BUTTON_B)
	check(u.page=="work","B wraca")
	pad(JOY_BUTTON_Y)
	check(u.page=="flight","Y rozpoczyna lot")
	pad(JOY_BUTTON_START)
	check(is_instance_valid(u.pause_layer),"Start zatrzymuje lot")
	reach("pauza")
	pad(JOY_BUTTON_B)
	check(not is_instance_valid(u.pause_layer) and u.page=="flight","B wznawia lot")
	u.go("work")

func results():
	for mode in ["","series","classic","arcade"]:
		u.modes.mode = mode
		u.go("flight")
		for i in 60*180:
			u.sim.step(1./60,0.,true)
			if u.sim.f.over:break
		u.sim.f.arrival = false
		u._land()
		await process_frame
		check(u.page=="results","Wyniki trybu „%s”"%mode)
		reach("wyniki "+mode)
		tap(KEY_SPACE)
		check(u.page=="results","Spacja przytrzymana przy lądowaniu nie zaczyna lotu")
		tap(KEY_ESCAPE)
		check(u.page==("work" if mode=="" else "modes" if mode=="series" else "build"),"Powrót z wyników „%s”"%mode)
		if u.page=="build":reach("zestaw "+mode)
		u.go("work")

func run():
	u = Pilot.new()
	root.add_child(u)
	u.s.cash = 100000
	u.s.xp = 9000
	u.s.bp = 400
	u.progress.buy(u,8)
	for id in ["wood","silver","wood"]:u.Loot.grant(u.s,id)
	await tour("Akt I")
	windows()
	gamepad()
	await results()
	u.s.oasis_done = true
	u.go("expeditions")
	u.switch_act(2)
	u.s.lab.free = 500
	u.s.cash = 100000
	await tour("Akt II")
	for i in 4:
		u.open_research(i,1)
		await process_frame
		reach("badania %d"%i)
	u.go("title")
	await process_frame
	reach("tytuł")
	u.queue_free()
	await process_frame
	print("Menu bez myszy • %d przycisków • %d błędów"%[seen,failures])
	quit(1 if failures else 0)
