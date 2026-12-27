extends "res://ui/Desk.gd"

const World = preload("res://world/World.gd")
const Catalog = preload("res://progression/Catalog.gd")
const Enemies = preload("res://enemies/Enemies.gd")

const EnemyRoster = preload("res://enemies/EnemyRoster.gd")
const Sim = preload("res://flight/FlightSession.gd")
const FlightView = preload("res://view/FlightView.gd")
const Equipment = preload("res://progression/Equipment.gd")
const SaveSlots = preload("res://saves/SaveSlots.gd")
var save_store = SaveSlots.new()
var save_slot=-1
var default_slot=-1
const KEYS = ["distance","altitude","duration","speed"]
var modes=preload("res://progression/Modes.gd").new()
var progress=preload("res://progression/Progression.gd").new()
var kit=Catalog.KIT
var foes=Enemies.FOES
var controls = preload("res://flight/FlightControls.gd").new()
var menus = preload("res://ui/Menus.gd").new()
var profile = preload("res://ui/Profile.gd").new()
var rewards = preload("res://ui/Rewards.gd").new()
var mode_pages = preload("res://ui/ModePages.gd").new()
var workshop=preload("res://ui/Workshop.gd").new()
var meta=preload("res://progression/Expeditions.gd").new()
var team=preload("res://net/Team.gd").new()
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
var saving=true
var load_issue=false

func initial() -> Dictionary:
	return SaveSlots.initial()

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

func _valid(data) -> bool:
	return SaveSlots.valid(data)

func _slot_info(index: int) -> Dictionary:
	if index == save_slot:
		return {"data":s, "backup":load_issue}
	return save_store.inspect(index) if saving else {}

func _choose_slot(index):
	if page!="saves" or index<0 or index>=SaveSlots.NAMES.size():return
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
	if not saving or save_slot < 0:
		return
	var error = save_store.write(save_slot, s, load_issue)
	if error.is_empty():
		load_issue = false
	else:
		note(error)

func level():
	return 1+floori(sqrt(s.xp/75.0))

func target():
	if duo:return {}
	if s.act==2:return meta.boss(self)
	return EnemyRoster.campaign_target(s)

func goal():
	return World.OASIS if s.act==1 else World.POLAR_GOAL

func record():
	return s.record if s.act==1 else s.polar

func gear(i):
	return kit[i][s.gear[i]]

func upgrade(index: int) -> void:
	match Equipment.upgrade(s, index):
		Equipment.Purchase.MAX_LEVEL:
			note("To już najwyższy poziom.")
		Equipment.Purchase.INSUFFICIENT:
			var missing = Equipment.next_price(s, index) - s.cash
			note("Brakuje " + money(missing) + ". Następny lot to kolejna wypłata.")
		Equipment.Purchase.BOUGHT:
			save_game()
			sound("buy")
			go("work")

func equip(slot: int, index: int) -> void:
	match Equipment.equip(s, slot, index, progress.omega(s)):
		Equipment.Purchase.LOCKED:
			note("Najpierw odblokuj katalog Omega w sklepie bonusowym.")
			return
		Equipment.Purchase.INSUFFICIENT:
			note("Brakuje " + money(kit[slot][index].price - s.cash) + ".")
			return
		Equipment.Purchase.BOUGHT:
			sound("buy")
	save_game()
	go("catalog", slot)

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
	effects.stop_loops()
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
		"intro","ending": menus.story(self)
		"modes":mode_pages.menu(self)
		"prizes":workshop.prizes(self)
		"build":mode_pages.builder(self)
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
		"settings","reset":menus.settings(self)
		"bonus","challenges","medals":rewards.show_page(self,page,arg)
		"archive":menus.story(self, arg)
		"help":menus.help(self)
		_:profile.show_page(self,page,arg)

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
	save_game()
	go("intro")

func _quit_game():
	save_game()
	get_tree().quit()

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
	controls.reset()
	if s.audio:
		effects.start_loops(self, sim.f.mode != 0)
	flight_button=btn(self,"Esc",Rect2(1176,15,85,49),_pause,29,"tab")
	team.flight_ui(self)
	sound("start")

func _pause():
	if page!="flight" or sim.f.over:return
	controls.reset()
	if not team.online():
		effects.pause_loops(not is_instance_valid(pause_layer))
	if is_instance_valid(pause_layer):
		pause_layer.queue_free()
		pause_layer=null
		return
	if not team.online():view.freeze_motion()
	pause_layer = menus.pause(self)

func _input(ev):
	if page=="flight" and sim.f.arrival:
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			_finish_arrival()
		return
	if page!="flight" or is_instance_valid(pause_layer) or sim.f.over:return
	controls.capture(ev, self)

func _physics_process(dt):
	if page!="flight":return
	if is_instance_valid(pause_layer) and not team.online():return
	var step_before=sim.hits
	var was_over=sim.f.over
	var previous_crash=sim.f.crash
	var ramp=sim.f.ramp
	var old_skip=sim.skip_count
	var was_diving=sim.submerged
	var old_spins=sim.f.spins
	var was_soft=sim.f.soft
	controls.step(sim, dt, is_instance_valid(pause_layer), self, view.actor)
	if modes.mode or duo:sim.f.arrival=false
	if sim.skip_count>old_skip or sim.submerged and not was_diving:sound("water")
	if sim.f.spins>old_spins:sound("buy")
	if sim.f.soft and not was_soft:sound("land")
	if s.audio:effects.update_loops(sim, dt)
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
		s.cleared=mini(foes.size(),s.cleared+r.hits)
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
	if r.altitude>=World.SPACE_HEIGHT and not r.message:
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
					if not is_instance_valid(pause_layer) and ev.keycode==KEY_SPACE and sim.f.ramp>=1:controls.queued_press=true
		KEY_E:
			if page=="flight" and not is_instance_valid(pause_layer):controls.queued_kick=true
