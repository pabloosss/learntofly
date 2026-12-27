extends "res://Desk.gd"

const Data = preload("res://Data.gd")
const Sim = preload("res://Sim.gd")
const FlightView = preload("res://FlightView.gd")
# Pierwsza karta korzysta bezpośrednio z zapisu sprzed wprowadzenia menu.
const SAVES = ["user://kurczak-v1.sav", "user://kurczak-v1-2.sav", "user://kurczak-v1-3.sav"]
var save_slot=-1
var default_slot=-1
const KEYS = ["distance","altitude","duration","speed"]
var modes=preload("res://Modes.gd").new()
var progress=preload("res://Progression.gd").new()
var kit=Data.KIT
var foes=Data.FOES
var workshop=preload("res://Workshop.gd").new()
var meta=preload("res://Meta.gd").new()
var team=preload("res://Team.gd").new()
var result={}
var duo=0
var first={}
var last_page=0
var arg_now=0
var sim
var view
var pause_layer
var flight_button
var arrival_note=""
var queued_press=false
var queued_kick=false
var queued_level=false
var quick_turn=0
var pointer_flight=false
var requested_pitch=null
var pointer_last=Vector2.ZERO
var air_noise
var saving=true
var load_issue=false
var motor_noise

func initial():
	return {"version":1,"act":1,"day":1,"cash":0,"xp":0,"bp":0,"cleared":0,"damage":0,"record":0.0,
		"polar":0.0,"best":[0,0,0,0],"levels":[0,0,0],"gear":[0,0,0,0],"bonus":[],"badges":[],
		"perks":[0,0,0,0,0,0,0,0,0,0,0,0],"journey":{},"trials":[],"ramp_angle":0.0,
		"owned":["plank","napkin","none_boost","none_load"],"voyages":0,"motion":true,"audio":true,
		"skip":false,"assist":true,"started":false,"finished":false,"epilogue":false}

# Godot uwzględnia rozmiar okna, ale układ kartek ma jeszcze własną skalę.
# Zapewnij zapas na obroty i ogranicz liczbę rozmiarów glifów podczas zmiany okna.
func _text_resolution():
	var vp=get_viewport()
	var pixels=vp.get_stretch_transform().get_scale().x*scale.x
	vp.oversampling_override=clampf(ceilf(pixels*1.25*2.0)*.5,1.0,4.0)

func _fullscreen():
	if OS.has_feature("web"):return
	var window=get_window()
	if window.mode==Window.MODE_FULLSCREEN:
		var usable=DisplayServer.screen_get_usable_rect(window.current_screen)
		var unit=mini(100,floori(.90*minf(usable.size.x/16.0,usable.size.y/9.0)))
		window.mode=Window.MODE_WINDOWED
		window.size=Vector2i(16,9)*maxi(1,unit)
		window.position=usable.position+(usable.size-window.size)/2
	else:
		window.mode=Window.MODE_FULLSCREEN

func _ready():
	get_viewport().size_changed.connect(_text_resolution)
	_text_resolution()
	team.name="Team"
	get_tree().root.add_child.call_deferred(team)
	saving=not ("--test-profile" in OS.get_cmdline_user_args())
	s=initial()
	go("saves")

func _exit_tree():
	if is_instance_valid(team):
		team.leave()
		team.queue_free()

func _valid_kit(v):
	if typeof(v.get("gear"))!=TYPE_ARRAY or typeof(v.get("levels"))!=TYPE_ARRAY:return false
	if v.gear.size()!=4 or v.levels.size()!=3:return false
	for i in 4:
		if typeof(v.gear[i])!=TYPE_INT or v.gear[i]<0 or v.gear[i]>=kit[i].size():return false
	for i in v.levels:
		if typeof(i)!=TYPE_INT or i<0 or i>10:return false
	return true

func _valid(v):
	if typeof(v)!=TYPE_DICTIONARY or v.get("version")!=1: return false
	for key in ["act","day","cash","xp","cleared","bp"]:
		if typeof(v.get(key))!=TYPE_INT or v[key]<0: return false
	if not v.act in [1,2] or v.cleared>7:return false
	for key in ["gear","levels","best","owned","badges","bonus"]:
		if typeof(v.get(key))!=TYPE_ARRAY:return false
	if v.best.size()!=4 or not _valid_kit(v):return false
	var damage=v.get("damage",0)
	if typeof(damage)!=TYPE_INT or damage<0:return false
	if damage>0 and (v.cleared>=foes.size() or damage>=foes[v.cleared].power):return false
	for key in ["classic","arcade0","arcade1","arcade2"]:
		if not v.has(key):continue
		var slot=v[key]
		if typeof(slot)!=TYPE_DICTIONARY or not _valid_kit(slot):return false
		if slot.get("act")!=1 or slot.get("cleared")!=foes.size() or typeof(slot.get("won"))!=TYPE_BOOL:return false
		for field in ["record","budget","score","day"]:
			if typeof(slot.get(field))!=TYPE_INT or slot[field]<0:return false
	for key in ["stats","skins","jobs","relics","kills","perks","trials"]:
		if typeof(v.get(key,[]))!=TYPE_ARRAY:return false
	for key in ["ench","calendar","journey"]:
		if typeof(v.get(key,{}))!=TYPE_DICTIONARY:return false
	return true

# Odczyt podglądu nie zmienia bieżącej gry ani jej ścieżki zapisu.
func _slot_info(index):
	if index==save_slot:return {"data":s,"backup":load_issue}
	if not saving:return {}
	var path=SAVES[index]
	var found=false
	for file in [path,path+".bak"]:
		if not FileAccess.file_exists(file):continue
		found=true
		var h=FileAccess.open(file,FileAccess.READ)
		if h and h.get_length()>4 and h.get_length()<4000000:
			var v=h.get_var(false)
			h.close()
			if _valid(v):return {"data":v,"backup":file!=path}
	return {"damaged":true} if found else {}

func _choose_slot(index):
	if page!="saves" or index<0 or index>=SAVES.size():return
	if index==save_slot:
		go("work")
		return
	var slot=_slot_info(index)
	if slot.get("damaged",false):
		note("Nie można odczytać tego zapisu ani jego kopii.")
		return
	save_slot=index
	load_issue=slot.get("backup",false)
	s=initial()
	s.merge(slot.get("data",{}),true)
	meta.setup(self)
	progress.setup(s)
	result={}
	last_page=0
	modes.mode=""
	modes.slot=0
	go("ending" if s.epilogue else ("work" if s.started else "intro"))
	if slot.is_empty():save_game()
	elif load_issue:note("Wczytano kopię zapasową gry nr %d."%(index+1))

func save_game():
	if not saving or save_slot<0:return
	var path=SAVES[save_slot]
	var out=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not out:
		note("Zapis nie powiódł się. Sprawdź miejsce na dysku.")
		return
	out.store_var(s,false)
	out.flush()
	var err=out.get_error()
	out.close()
	if err!=OK:
		note("Nie udało się ukończyć zapisu.")
		return
	var dir=DirAccess.open("user://")
	var name=path.get_file()
	if dir.file_exists(name):
		if load_issue:
			if dir.rename(name,name+".invalid")!=OK:
				note("Nie udało się zabezpieczyć uszkodzonego zapisu.")
				return
		else:
			if dir.file_exists(name+".bak"):dir.remove(name+".bak")
			if dir.rename(name,name+".bak")!=OK:
				note("Nie można wykonać kopii zapisu.")
				return
	if dir.rename(name+".tmp",name)!=OK:
		load_issue=true
		note("Błąd zapisu. Poprzedni stan pozostał w kopii.")
		return
	load_issue=false

func level():
	return 1+floori(sqrt(s.xp/75.0))

func target():
	if duo:return {}
	if s.act==2:return meta.boss(self)
	if s.cleared>=foes.size():return {}
	var foe=foes[s.cleared].duplicate()
	foe.power=maxi(1,foe.power-s.get("damage",0))
	return foe

func goal():
	return Data.OASIS if s.act==1 else Data.POLAR_GOAL

func record():
	return s.record if s.act==1 else s.polar

func gear(i):
	return kit[i][s.gear[i]]

func cost(i):
	return 0 if s.levels[i]>=10 else Data.COSTS[i][s.levels[i]]

func upgrade(i):
	if s.levels[i]>=10:
		note("To już najwyższy poziom.")
		return
	if cost(i)>s.cash:
		note("Brakuje "+money(cost(i)-s.cash)+". Następny lot to kolejna wypłata.")
		return
	s.cash-=cost(i)
	s.levels[i]+=1
	save_game()
	sound("buy")
	go("work")

func equip(i,j):
	var item=kit[i][j]
	if item.id.begins_with("omega_") and not progress.omega(s):
		note("Najpierw odblokuj katalog Omega w sklepie bonusowym.")
		return
	if item.id not in s.owned:
		if s.cash<item.price:
			note("Brakuje "+money(item.price-s.cash)+".")
			return
		s.cash-=item.price
		s.owned.append(item.id)
		sound("buy")
	s.gear[i]=j
	save_game()
	go("catalog",i)

func start():
	go("flight" if s.skip and not duo else "ready")

func retry():
	team.leave()
	if modes.mode:
		go("flight")
		return
	if duo:
		duo=1
		first={}
	start()

func after_results():
	if modes.mode!="":
		go("modes" if modes.mode=="series" else "build")
		return
	go("ending" if s.epilogue else "work")

func _clear():
	for loop in [air_noise,motor_noise]:
		if is_instance_valid(loop):
			loop.stop()
			loop.queue_free()
	air_noise=null
	motor_noise=null
	for c in get_children():
		if c is AudioStreamPlayer:continue
		remove_child(c)
		c.queue_free()
	toast=null
	pause_layer=null
	view=null
	sim=null

func go(screen,arg=0):
	_clear()
	page=screen
	# Wygładzamy brzegi kartek i przycisków bez obciążania każdej klatki lotu.
	if not OS.has_feature("web"):
		var aa=Viewport.MSAA_DISABLED if page=="flight" else Viewport.MSAA_4X
		if get_viewport().msaa_2d!=aa:get_viewport().msaa_2d=aa
	arg_now=arg
	queue_redraw()
	match page:
		"saves":workshop.saves(self)
		"intro","ending": _story()
		"modes":modes.menu(self)
		"prizes":workshop.prizes(self)
		"build":modes.builder(self)
		"work":
			modes.mode=""
			team.leave()
			duo=0
			first={}
			if not s.started:
				s.started=true
				save_game()
			workshop.show_page(self,page,arg)
		"catalog","ready","results":workshop.show_page(self,page,arg)
		"team":team.show_page(self,page,arg)
		"flight":_launch()
		"settings","reset":_settings()
		"bonus","challenges","medals":progress.show_page(self,page,arg)
		"archive":_story(arg)
		"help":_help()
		_:meta.show_page(self,page,arg)

func _story(clip=-1):
	var end=page=="ending" if clip<0 else clip>0
	var polar=end and s.finished if clip<0 else clip==2
	var p=paper(Rect2(77,131,525,494),-6.0,"photo","tape")
	pic(p,"running" if not end else ("polar" if polar else "oasis"),Rect2(17,18,491,351))
	txt(p,"Jesień na farmie" if not end else ("Biegun południowy" if polar else "Pozdrowienia z oazy!"),Rect2(12,377,500,91),54,"hand",BLUE,"center")
	var q=paper(Rect2(566,74,625,652),3.0,"plain","pin")
	txt(q,"Akt I     •     Na południe" if not end else ("Finał     •     Biegun" if polar else "Akt II     •     Antarktyda"),Rect2(30,34,565,55),35,"thin",TEAL,"center")
	var title="Jeszcze dolecę!" if not end else ("Koniec mapy!" if polar else "No i kto się śmieje?")
	txt(q,title,Rect2(16,87,593,104),73 if not end else 61,"marker",BLUE,"center")
	var copy="Bociany odleciały do ciepłych krajów. Kiedy zobaczyły mój pierwszy start, ze śmiechu pogubiły pióra.\n\nMam deskę, trzy gwoździe i całą jesień. Zbuduję maszynę i dogonię je w oazie!"
	if end:
		copy="Bocianom opadły dzioby. Jeden nawet spadł z leżaka!\n\nWracam na farmę po rozbieg. Tym razem za pustynią i oazą polecę dalej, nad ocean i lądolód. Czas na Ekspedycje!"
	if polar:
		copy="Docieram na biegun południowy. Ze śniegu wystaje tabliczka. „Tu kończy się mapa”.\n\nWbijam obok własną. „Kurczaki potrafią latać”. Teraz kolej na rekordy!"
	txt(q,copy,Rect2(51,195,523,267),29,"body",INK)
	pic(q,"route",Rect2(43,459,542,89))
	if clip>=0:
		btn(q,"Wróć do sklepu",Rect2(115,538,401,87),go.bind("bonus",10),48,"go")
	else:
		btn(q,"Do warsztatu!" if not end else ("Wracam na farmę" if polar else "Na Antarktydę!"),Rect2(115,538,401,87),_story_next,48,"go")
	var slip=paper(Rect2(106,644,410,84),-2.0,"yellow")
	txt(slip,"Spacja   •   dalej",Rect2(12,3,382,76),38,"hand",INK,"center")

func _story_next():
	if page=="ending":
		s.epilogue=false
		save_game()
	go("work")

func _toggle(setting):
	s[setting]=not s[setting]
	save_game()
	go("settings")

func _reset():
	s=initial()
	meta.setup(self)
	progress.setup(s)
	saving=not ("--test-profile" in OS.get_cmdline_user_args())
	save_game()
	go("intro")

func _card(title):
	var p=paper(Rect2(173,59,934,687),-1.6,"plain","tape")
	txt(p,title,Rect2(52,26,661,91),64,"hand",BLUE)
	btn(p,"Wróć",Rect2(777,22,187,69),go.bind("work"),39,"back")
	return p

func _settings():
	var p=_card("Ustawienia")
	if page=="reset":
		txt(p,"Zacząć zapis %d od nowa?"%(save_slot+1),Rect2(45,180,840,96),57,"hand",RED,"center")
		txt(p,"Postęp i sprzęt w tym zapisie zostaną wyzerowane. Pozostałe zapisy zachowasz.",Rect2(126,292,680,103),32,"body",INK,"center")
		btn(p,"Zachowaj zapis",Rect2(75,481,365,86),go.bind("settings"),40,"go")
		btn(p,"Usuń i zacznij od nowa",Rect2(470,481,393,86),_reset,34,"warn")
		return
	var rows=[["audio","Efekty dźwiękowe"],["motion","Animacje kartek"],["skip","Pomijaj plan w grze solo"],["assist","Pomoc w obniżaniu lotu przed celem"]]
	for i in range(rows.size()):
		var pair=rows[i]
		var y=138+79*i
		txt(p,pair[1],Rect2(60,y,565,61),31)
		btn(p,"Tak" if s[pair[0]] else "Nie",Rect2(669,y,185,61),_toggle.bind(pair[0]),36,"active" if s[pair[0]] else "box")
	btn(p,"Jak grać?",Rect2(65,480,328,80),go.bind("help"),47,"go")
	btn(p,"Nowa gra",Rect2(526,480,328,80),go.bind("reset"),39,"warn")
	txt(p,"Zapis %d  ·  Po każdym locie i zakupie."%(save_slot+1),Rect2(64,583,510,66),31,"thin",BLUE)
	if not OS.has_feature("web"):
		btn(p,"Zakończ grę",Rect2(526,587,328,62),_quit_game,36,"box")

func _quit_game():
	save_game()
	get_tree().quit()

func _help():
	var p=_card("Szkoła latania")
	var lines=[
		["Cel","Rozbij po kolei siedem przeszkód i doleć do oazy. Pokonane cele znikają na stałe."],
		["A / D    S","A podnosi dziób, D opuszcza. Przytrzymaj, żeby zrobić obrót o 360°. Puść, by zachować kąt. S wyrównuje."],
		["Mysz","Przytrzymaj lewy przycisk. Wskaż kierunek dookoła kurczaka. Prawy przycisk wyrównuje."],
		["Spacja","Trzymaj, żeby lecieć na rakiecie. Fajerwerki palą się do końca. Każdy impuls wymaga osobnego naciśnięcia."],
		["E","W aktywnych pojazdach wciśnij na końcu rampy, gdy pojawi się zielone pole."],
		["Siła","Portret u dołu wskazuje cel. Zielona obwódka oznacza gotowość. W kampanii słabszy cios też zostawia ślad."],
		["Esc","Pauza w locie solo. W LAN czas płynie dalej. F wysyła partnerowi porcję paliwa."]]
	for i in range(lines.size()):
		var y=111+i*78
		txt(p,lines[i][0],Rect2(51,y,167,76),33,"hand",RED)
		txt(p,lines[i][1],Rect2(237,y,649,76),24,"body",INK)

func _award(r):
	progress.award(s,r)

func _launch():
	var mods=meta.effects(self)
	if not duo:
		progress.effects(s,mods)
	sim=modes.launch(self,mods) if modes.mode else Sim.new(s,mods,meta.boss(self),duo!=0)
	sim.f.lan=team.online()
	view=FlightView.new()
	view.record_step(sim.f)
	view.size=Vector2(1280,800)
	add_child(view)
	queued_press=false
	queued_kick=false
	queued_level=false
	quick_turn=0
	pointer_flight=false
	requested_pitch=null
	if s.audio:
		air_noise=flight_loop("wind")
		if sim.f.mode!=0:motor_noise=flight_loop("motor")
	flight_button=btn(self,"Esc",Rect2(1176,15,85,49),_pause,29,"tab")
	team.flight_ui(self)
	sound("start")

func _pause():
	if page!="flight" or sim.f.over:return
	pointer_flight=false
	queued_level=false
	quick_turn=0
	queued_press=false
	queued_kick=false
	if not team.online():
		for loop in [air_noise,motor_noise]:
			if is_instance_valid(loop):loop.stream_paused=not is_instance_valid(pause_layer)
	if is_instance_valid(pause_layer):
		pause_layer.queue_free()
		pause_layer=null
		return
	if not team.online():view.freeze_motion()
	var p=paper(Rect2(375,219,530,362),-2.2,"plain","pin")
	pause_layer=p
	txt(p,"Lot trwa • LAN" if team.online() else "Pauza",Rect2(19,31,490,85),55,"hand",BLUE,"center")
	btn(p,"Leć dalej",Rect2(91,127,344,79),_pause,44,"go")
	btn(p,"Przerwij lot",Rect2(91,231,344,65),go.bind("work"),36,"warn")

func _input(ev):
	if page=="flight" and sim.f.arrival:
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			_finish_arrival()
		return
	if page!="flight" or is_instance_valid(pause_layer) or sim.f.over:return
	if ev is InputEventMouseButton:
		if ev.button_index==MOUSE_BUTTON_LEFT:
			requested_pitch=null
			pointer_flight=ev.pressed and not Rect2(1156,0,124,85).has_point(get_local_mouse_position())
		elif ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed:
			queued_level=true
			pointer_flight=false
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_S: queued_level=true
			KEY_LEFT,KEY_UP,KEY_A,KEY_W: quick_turn=1
			KEY_RIGHT,KEY_DOWN,KEY_D: quick_turn=-1
			_: return
		pointer_flight=false

func _physics_process(dt):
	if page!="flight":return
	if is_instance_valid(pause_layer) and not team.online():return
	var up=Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)
	var down=Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_DOWN)
	var boost=Input.is_key_pressed(KEY_SPACE) and not is_instance_valid(pause_layer)
	var step_before=sim.hits
	var was_over=sim.f.over
	var previous_crash=sim.f.crash
	var ramp=sim.f.ramp
	var steer=float(up)-float(down)
	if not up and not down and quick_turn!=0:
		steer=quick_turn*1.0
	var level_now=queued_level or Input.is_key_pressed(KEY_S)
	sim.mouse_pitch=null
	if pointer_flight and not level_now and ramp>=1.0 and not sim.submerged:
		# Nieruchomy kursor trzyma wybrany kąt, nawet gdy przesuwa się kamera.
		var cursor=get_local_mouse_position()
		if requested_pitch==null or cursor.distance_squared_to(pointer_last)>1:
			var offset=cursor-view.actor
			if offset.length_squared()>32.0*32.0:
				requested_pitch=atan2(-offset.y,offset.x)
				if absf(requested_pitch)<deg_to_rad(1.0):requested_pitch=0.0
			else:
				requested_pitch=null
			pointer_last=cursor
		sim.mouse_pitch=requested_pitch
	sim.f.pointer=sim.mouse_pitch
	var old_skip=sim.skip_count
	var was_diving=sim.submerged
	var old_spins=sim.f.spins
	var was_soft=sim.f.soft
	sim.step(dt,steer,boost,queued_press,queued_kick,level_now)
	if modes.mode or duo:sim.f.arrival=false
	queued_level=false
	quick_turn=0
	if sim.skip_count>old_skip or sim.submerged and not was_diving:sound("water")
	if sim.f.spins>old_spins:sound("buy")
	if sim.f.soft and not was_soft:sound("land")
	if is_instance_valid(air_noise):
		var airspeed=Vector2(sim.f.vx,sim.f.vy).length()
		# Wiatr buduje się już na papierze. Przy rosnącym kącie natarcia
		# dochodzi krótki szum, który gaśnie wraz z odzyskaniem prędkości.
		var gust=clampf((airspeed-2.0)/74.0,0.0,1.0)
		var dive=smoothstep(1.2,25,-sim.f.vy)
		var slip=angle_difference(sim.f.angle,atan2(sim.f.vy,sim.f.vx))
		var buffet=smoothstep(.19,1.1,absf(slip))*smoothstep(3,14,airspeed) if sim.f.ramp>=1 else 0.0
		var db=lerpf(-37.0,-14.5,pow(gust,.37))+2.6*dive+3.0*buffet
		if sim.f.over or sim.sliding or sim.submerged:db=-63.0
		var pitch=.68+.78*sqrt(gust)+.13*dive-.10*buffet
		air_noise.volume_db = lerpf(air_noise.volume_db,db,1.0-exp(-dt*6.0))
		air_noise.pitch_scale = lerpf(air_noise.pitch_scale,pitch,1.0-exp(-dt*7))
		if is_instance_valid(motor_noise):
			var active=sim.f.boost and not sim.f.over and not sim.submerged
			var base=[1.0,.88,1.48,1.13][sim.f.mode]
			motor_noise.pitch_scale=base+.23*gust
			motor_noise.volume_db=lerpf(motor_noise.volume_db,-12.0 if active else -70.0,1.0-exp(-dt*(49 if active else 68)))
	queued_press=false
	queued_kick=false
	if ramp<1.0 and sim.f.ramp>=1.0:sound("start")
	if sim.hits>step_before:sound("smack")
	if sim.f.over and not was_over and not sim.f.soft and not sim.f.arrival:sound("win" if sim.finish or sim.defeated else "smack")
	team.tick(self,sim.f,dt)
	view.record_step(sim.f)
	if not sim.f.over:return
	if sim.f.arrival:
		if not was_over:
			# Zapis w chwili dotarcia do oazy, przed pierwszą klatką scenki.
			_land(true)
			flight_button.hide()
			flight_button=btn(self,"Pomiń  [Spacja]",Rect2(1045,18,211,52),_finish_arrival,27,"tab")
		# Dźwięki są przypisane do akcji, więc pominięcie nie zostawia
		# w tle spóźnionych efektów z animacji.
		if previous_crash<view.arrival.TOUCH and sim.f.crash>=view.arrival.TOUCH:sound("land")
		if previous_crash<view.arrival.STORK_FALL and sim.f.crash>=view.arrival.STORK_FALL:sound("smack")
		if previous_crash<view.arrival.TITLE and sim.f.crash>=view.arrival.TITLE:sound("win")
		if sim.f.crash>=view.arrival.DURATION:_finish_arrival()
	elif sim.f.crash>=(1.24 if not sim.f.contact.is_empty() and not sim.f.contact.broken else .95):
		_land()

func _finish_arrival():
	if page!="flight" or not sim.f.arrival or sim.f.crash<.4:return
	go("results")
	if arrival_note!="":note(arrival_note)
	arrival_note=""

func _land(show_arrival=false):
	var r=sim.results()
	r.day=progress.day(s)
	result=r
	if duo:
		if duo==1:
			first=r
			duo=2
			go("ready")
		else:
			r.message="Te same części, dwa loty. Zapis kampanii pozostaje bez zmian."
			go("results")
		return
	if modes.mode:
		modes.settle(self,r)
		if modes.mode in ["arcade","classic"]:
			progress.mode_award(s,r)
		save_game()
		go("results")
		return
	var prev_level=level()
	var had_boss=not meta.boss(self).is_empty()
	if s.act==1:
		s.record=maxf(s.record,r.distance)
		if r.hits>0:s.damage=0
		s.damage+=r.damage
		s.cleared=mini(7,s.cleared+r.hits)
	else:
		s.polar=maxf(s.polar,r.distance)
		if not had_boss and r.raw>=3000.0:
			s.voyages+=1
		if s.finished and r.won:
			r.won=false
	for i in range(4):
		s.best[i]=maxf(s.best[i],r[KEYS[i]])
	_award(r)
	s.day+=1
	s.cash+=r.cash
	s.xp+=r.xp
	s.bp+=r.bp
	var before=s.cash
	var extra=meta.settle(self,r)
	r.cash+=s.cash-before
	if level()>prev_level:
		extra+="   Nowy poziom %d! Rozdaj punkty w profilu."%level()
	if r.won:
		if s.act==1:
			s.act=2
		else:
			s.finished=true
		s.epilogue=true
	if r.altitude>=Data.SPACE_HEIGHT and not r.message:
		r.message="W kosmosie! Najwyższy punkt lotu to %s m."%num(r.altitude)
	if not r.message:
		r.message="Kup dłuższą rampę. Krótko stuknij A, żeby unieść dziób. Przytrzymaj, żeby zrobić obrót." if s.day==2 and s.cash>=25 else "Ustaw niewielki kąt, puść klawisz i szybuj. Dopalacz przedłuży lot."
		if s.act==2:
			r.message="Wyprawy   %s    •    Za oazą   ×%.1f"%[num(s.voyages),1.0 if had_boss else 1.0+s.voyages*0.1]
	save_game()
	if show_arrival:
		arrival_note=extra.strip_edges()
		return
	go("results")
	if extra.strip_edges()!="":note(extra.strip_edges())

func _unhandled_key_input(ev):
	if not ev is InputEventKey or not ev.pressed or ev.echo:return
	if ev.keycode==KEY_F11:
		_fullscreen()
		return
	if page=="saves":
		match ev.keycode:
			KEY_ESCAPE:
				if save_slot>=0:go("work")
			KEY_1,KEY_2,KEY_3:_choose_slot(ev.keycode-KEY_1)
			KEY_SPACE,KEY_ENTER:_choose_slot(default_slot)
		return
	match ev.keycode:
		KEY_ESCAPE:
			match page:
				"flight":_pause()
				"results":after_results()
				"ending","intro":_story_next()
				"archive":go("bonus",10)
				"build":go("modes")
				"prizes":go("results")
				"modes":go("work")
				"player","bonus","settings","catalog","challenges","medals","expeditions","team","ready":go("work")
				"relics":go("player")
				"enchant":go("catalog",arg_now)
				"tasks","contracts","bosses":go("expeditions")
				"reset","help","work":go("settings")
		KEY_SPACE,KEY_ENTER:
			match page:
				"intro","ending":_story_next()
				"archive":go("bonus",10)
				"work":start()
				"ready","build":go("flight")
				"prizes":go("results")
				"results":after_results()
				"flight":
					if not is_instance_valid(pause_layer) and ev.keycode==KEY_SPACE and sim.f.ramp>=1:queued_press=true
		KEY_E:
			if page=="flight" and not is_instance_valid(pause_layer):queued_kick=true
