extends "res://ui/Desk.gd"

const World = preload("res://world/World.gd")
const Catalog = preload("res://progression/Catalog.gd")
const Enemies = preload("res://enemies/Enemies.gd")
const EnemyRoster = preload("res://enemies/EnemyRoster.gd")
const Sim = preload("res://flight/FlightSession.gd")
const FlightView = preload("res://view/FlightView.gd")
const FlightSettlement = preload("res://progression/FlightSettlement.gd")
const Equipment = preload("res://progression/Equipment.gd")
const SaveSlots = preload("res://saves/SaveSlots.gd")
const Acts = preload("res://progression/Acts.gd")
const Polar = preload("res://progression/PolarGear.gd")
const PilotMemory = preload("res://progression/PilotMemory.gd")
const Loot = preload("res://progression/Loot.gd")
const Markers = preload("res://ui/RecordMarkers.gd")
const DropToast = preload("res://ui/DropToast.gd")
const Report = preload("res://ui/Report.gd")
const HAUL = 50

# Profil i zapis
var save_store = SaveSlots.new()
var save_slot = -1
var default_slot = -1
var saving = true
var load_issue = false
var new_only = false
var slots_origin = ["title",0]

# Ekrany i historia przejść
var router = preload("res://ui/ScreenRouter.gd").new()
var video = preload("res://ui/VideoOptions.gd").new()
var menus = preload("res://ui/Menus.gd").new()
var workshop = preload("res://ui/Workshop.gd").new()
var nav = preload("res://ui/MenuNav.gd").new(self)
var shell # Pasek zakładek, gdy bieżąca strona go używa.
var screen # Treść bieżącej strony.
var settings_origin = ["title",0]
var help_origin = ["title",0]
var team_origin = ["work",0]
var arg_now = 0
var barn_scene
var pending_pose = ""
var pilot_day = ""

# Postęp i wyposażenie
var modes = preload("res://progression/Modes.gd").new()
var progress = preload("res://progression/Progression.gd").new()
var meta = preload("res://progression/Expeditions.gd").new()
var research = preload("res://progression/Research.gd").new()
var study_node = -2
var study_index = 0
var kit: Array:
	get:
		return Polar.KIT if s.get("act",1)==2 and modes.mode in ["","series"] else Catalog.KIT
var foes = Enemies.FOES

# Lot i raport
var team = preload("res://net/Team.gd").new()
var controls = preload("res://flight/FlightControls.gd").new()
var sim
var view
var settlement: FlightSettlement
var result = {}
var duo = 0
var first = {}
var pause_layer
var flight_button
var arrival_note = ""

# Ekwipunek i skrzynki
var drops = preload("res://progression/DailyDrops.gd").new()
var platform = preload("res://platform/Services.gd").new()
var offered = ""
var offer_set = 0
var trade_id = ""
var trade_instance = ""
var remote_box = ""
var outcome = {}
var cargo_choice = ""
var haul = [] # Wyniki ostatniego otwarcia kilku skrzynek naraz.
var locker_focus = ""
var locker_swap = false
var locker_views = {}

func initial() -> Dictionary:
	var data = SaveSlots.initial()
	Acts.setup(data,SaveSlots.initial())
	return data

# Godot uwzględnia rozmiar okna, ale układ kartek ma jeszcze własną skalę.
# Zapewnij zapas na obroty i ogranicz liczbę rozmiarów glifów podczas zmiany okna.
func _text_resolution():
	var vp=get_viewport()
	var pixels=scale.x
	if video.resolution==0:pixels*=vp.get_stretch_transform().get_scale().x
	vp.oversampling_override=clampf(ceilf(pixels*1.25*2.0)*.5,1.0,4.0)

func _fullscreen():
	if OS.has_feature("web"):return
	video.change(self,"fullscreen",not video.fullscreen)
	if page=="settings":go("settings",arg_now)

func _ready():
	get_viewport().size_changed.connect(_text_resolution)
	_text_resolution()
	team.name="Team"
	get_tree().root.add_child.call_deferred(team)
	saving=not ("--test-profile" in OS.get_cmdline_user_args())
	s=initial()
	video.read_settings(self)
	go("title")

func _exit_tree():
	_close_flight()
	if is_instance_valid(team):
		team.leave()
		team.queue_free()

func _slot_info(index: int) -> Dictionary:
	if index == save_slot:
		return {"data":s, "backup":load_issue}
	return save_store.inspect(index) if saving else {}

func _last_slot() -> int:
	# Obsługuje także zapisy sprzed dodania menu i zapisy z kopii.
	for i in [save_slot, video.previous]:
		if i >= 0 and _slot_info(i).has("data"):return i
	var best = -1
	var newest = -1
	for i in SaveSlots.NAMES.size():
		var info = _slot_info(i)
		if not info.has("data"):continue
		var path = save_store.directory.path_join(SaveSlots.NAMES[i])
		var stamp = FileAccess.get_modified_time(path + (".bak" if info.backup else ""))
		if stamp > newest:
			newest = stamp
			best = i
	return best

func _free_slot() -> int:
	for i in SaveSlots.NAMES.size():
		if _slot_info(i).is_empty():return i
	return -1

func _show_slots(fresh=false):
	slots_origin = ["settings",0] if page=="settings" else ["title",0]
	new_only = fresh
	go("saves")

func _title_action(action):
	if page!="title":return
	match action:
		"continue":
			# Pierwsza gra zaczyna się od razu w wolnym miejscu.
			var slot=default_slot if default_slot>=0 else _free_slot()
			if slot>=0:_choose_slot(slot)
			else:_show_slots(true)
		"saves":_show_slots()
		"settings":go("settings")
		"team":
			# Pojedynek korzysta z ostatniego wyposażenia. Pierwsza gra
			# wieloosobowa działa gościnnie i nie zajmuje pustego zapisu.
			if default_slot>=0:
				if not _load_slot(default_slot):return
			else:
				meta.setup(self)
				progress.setup(s)
			go("team")
		"quit":_quit_game()

func _load_slot(index:int) -> bool:
	if index<0 or index>=SaveSlots.NAMES.size():return false
	if index==save_slot:return true
	var slot=_slot_info(index)
	if slot.get("damaged",false):
		note("Nie można odczytać tego zapisu ani jego kopii.")
		return false
	if save_slot>=0 and drops.checkpoint>0 and not save_game():return false
	var previous_slot = save_slot
	var previous_issue = load_issue
	var previous_state = s
	save_slot=index
	load_issue=slot.get("backup",false)
	s=SaveSlots.initial()
	s.merge(slot.get("data",{}),true)
	video.apply_game(self)
	meta.setup(self)
	progress.setup(s)
	Acts.setup(s,SaveSlots.initial())
	if slot.is_empty() and not _commit_change(previous_state):
		save_slot = previous_slot
		load_issue = previous_issue
		return false
	drops.checkpoint=0
	cargo_choice=""
	locker_focus=""
	locker_swap=false
	locker_views.clear()
	pilot_day=""
	result={}
	modes.mode=""
	modes.slot=0
	video.previous=index
	video.save(self)
	return true

func _choose_slot(index):
	if page not in ["saves","title"] or index<0 or index>=SaveSlots.NAMES.size():return
	if page=="saves" and new_only and not _slot_info(index).is_empty():return
	if not _load_slot(index):return
	go("ending" if s.epilogue else ("work" if s.started else "intro"))
	if load_issue:note("Wczytano kopię zapasową gry nr %d."%(index+1))

func save_game():
	if not saving or save_slot < 0:
		return not saving
	var error = save_store.write(save_slot, s, load_issue)
	if error.is_empty():
		drops.checkpoint=0
		load_issue = false
	else:
		note(error)
	return error.is_empty()

# Zakup, badanie i podróż są jedną operacją z zapisem. Przy błędzie
# zachowujemy bieżący ekran, aby nie zgubić komunikatu z save_game().
func _commit_change(previous: Dictionary) -> bool:
	if save_game():return true
	s = previous
	return false

func level():
	return 1+floori(sqrt(s.xp/75.0))

func target():
	if duo:return {}
	var hunted = meta.boss(self)
	if not hunted.is_empty():return hunted
	return EnemyRoster.campaign_target(s)

func goal():
	return World.OASIS if s.act==1 else World.POLAR_GOAL

func record():
	return s.record if s.act==1 else s.polar

func gear(i):
	return kit[i][s.gear[i]]

func upgrade(index: int) -> void:
	var before = s.duplicate(true)
	match Equipment.upgrade(s, index):
		Equipment.Purchase.MAX_LEVEL:
			note("To już najwyższy poziom.")
		Equipment.Purchase.INSUFFICIENT:
			if is_instance_valid(barn_scene):barn_scene.react("poor")
			var missing = Equipment.next_price(s, index) - s.cash
			note("Brakuje " + money(missing) + ". Następny lot to kolejna wypłata.")
		Equipment.Purchase.BOUGHT:
			if not _commit_change(before):return
			sound("buy")
			if is_instance_valid(barn_scene):
				barn_scene.purchase(self,index,before.cash)
			else:
				go("work")

func switch_act(next: int) -> void:
	if page not in ["expeditions","ending"] or not s.oasis_done or next not in [1,2]:return
	var before = s.duplicate(true)
	s.epilogue=false
	Acts.travel(s,next)
	if not _commit_change(before):return
	result={}
	go("work")

func open_tree(slot: int,index: int) -> void:
	if s.act!=2:return
	study_index=index
	go("tree",slot)

func open_research(slot: int,index: int,node: int=-2) -> void:
	if s.act!=2:return
	study_node=node
	study_index=index
	go("research",slot)

func study_action(slot: int,index: int,n: int) -> void:
	if page not in ["tree","research"] or s.act!=2 or arg_now!=slot or index!=study_index:return
	var before = s.duplicate(true)
	var pose = pending_pose
	var warning = research.act(self,slot,index,n)
	if not warning.is_empty():
		note(warning)
		return
	if not _commit_change(before):
		pending_pose = pose
		return
	study_node=n
	sound("buy")
	go(page,slot)
	if Acts.earned(s)>Acts.earned(before):note("Nowa gwiazdka! Rozbuduj bazę w zakładce Pilot.")

func equip(slot: int, index: int) -> void:
	var before = s.duplicate(true)
	var purchase = Equipment.equip(s, slot, index, progress.omega(s))
	match purchase:
		Equipment.Purchase.NEED_RESEARCH:
			open_research(slot,index)
			return
		Equipment.Purchase.LOCKED:
			note("Najpierw odblokuj Katalog Omega w Sklepie.")
			return
		Equipment.Purchase.INSUFFICIENT:
			if is_instance_valid(barn_scene):barn_scene.react("poor")
			note("Brakuje " + money(kit[slot][index].price - s.cash) + ".")
			return
	if not _commit_change(before):return
	if purchase==Equipment.Purchase.BOUGHT:sound("buy")
	if before.gear[slot]!=s.gear[slot]:pending_pose="equip%d"%slot
	if s.act==2:open_tree(slot,index)
	else:go("catalog", slot)

func start():
	go("ready" if duo else "flight")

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
	if not duo:
		pending_pose=Report.finish_pose(result)
	go("ending" if s.epilogue else "work")

func drop_notice(id:String,total:int):
	if is_instance_valid(shell):shell.refresh_boxes()
	var message=DropToast.new()
	add_child(message)
	message.show_drop(self,id,total)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and drops!=null:drops.rest()
	if what==NOTIFICATION_WM_CLOSE_REQUEST and save_slot>=0 and drops.checkpoint>0:save_game()

func _clear():
	_close_flight()
	effects.stop_loops()
	for c in get_children():
		if c is AudioStreamPlayer or c is DropToast:continue
		remove_child(c)
		c.queue_free()
	toast=null
	barn_scene=null
	shell=null
	screen=null
	pause_layer=null
	view=null
	sim=null

func leave_offer():
	router.back(self)

func toggle_team():
	if page=="team":go(team_origin[0],team_origin[1])
	else:go("team")

func trade_info(id:String):
	trade_id=id
	trade_instance=""
	router.show(self,"market",0)

func offer_remote(id:String,instance:String):
	if not platform.can("open",instance):return
	offered=id
	remote_box=instance
	offer_set=0
	router.go(self,"offer")

func offer(id:String,theme:int=0):
	remote_box=""
	offer_set=theme
	if id not in Loot.items(2):return
	offered=id
	router.go(self,"offer")

func _store_loot(previous:Dictionary) -> bool:
	if _commit_change(previous):return true
	_navigate(page,arg_now)
	note("Nie udało się zapisać ekwipunku. Cofnięto operację.")
	return false

func unseal(id:String):
	if page!="offer" or id!=offered:return
	if not remote_box.is_empty():
		if platform.inventory().get(remote_box,{}).get("def")==id:platform.request("open",remote_box)
		leave_offer()
		return
	_roll_local(id)

func open_owned(id:String):
	if page!="cargo" or id!=cargo_choice:return
	_roll_local(id)

# Kilka skrzynek jednym zapisem. Wyniki pokazuje zbiorcza lista w Skrzynkach.
func open_many(id:String):
	if page!="cargo" or id!=cargo_choice:return
	var previous=s.duplicate(true)
	var found=[]
	for i in mini(HAUL,Loot.count(s,id)):
		var prize=Loot.unseal(s,id)
		if prize.is_empty():break
		found.append(prize)
	if found.is_empty() or not _store_loot(previous):return
	haul=found
	sound("win")
	go("cargo")

func _roll_local(id:String):
	if id not in Loot.items(2) or Loot.count(s,id)<1:return
	var previous=s.duplicate(true)
	var prize=Loot.unseal(s,id)
	if prize.is_empty():return
	if not _store_loot(previous):return
	outcome=prize
	_navigate("prize",0)

func melt(picks:Dictionary):
	if page!="locker" or arg_now!=0:return
	var previous=s.duplicate(true)
	var prize=Loot.melt(s,picks)
	if prize.is_empty():
		note("Wybierz 10 dostępnych reliktów tej samej rzadkości.")
		return
	if not _store_loot(previous):return
	outcome=prize
	_navigate("prize",0)

func repeat_box():
	if page!="prize" or outcome.source=="forge" or Loot.count(s,outcome.source)<1:return
	_roll_local(outcome.source)

func locate_item(id:String,swap:bool=false):
	var kind=Loot.info(id).get("kind","")
	if kind not in ["skin","relic"]:return
	locker_focus=id
	locker_swap=swap
	go("locker",1 if kind=="skin" else 0)

func wear_prize(id:String) -> bool:
	if page!="prize" or id not in outcome.prizes or Loot.equipped(s,id):return false
	var previous=s.duplicate(true)
	var error=Loot.toggle(s,id)
	if error:
		note(error)
		return false
	if not _commit_change(previous):return false
	sound("buy")
	return true

func open_flight_boxes():
	if page!="results" or result.get("box_drops",{}).is_empty() or s.epilogue:return
	cargo_choice=Loot.preferred_box(s,result.box_drops)
	go("cargo")

func finish_prize():
	if outcome.source=="forge":go("locker",0)
	else:
		cargo_choice=outcome.source if Loot.count(s,outcome.source)>0 else Loot.preferred_box(s)
		go("cargo")

func go(screen: String, arg: int = 0) -> void:
	router.go(self, screen, arg)

func _navigate(screen: String, arg: int) -> void:
	router.show(self, screen, arg)

func _story_next():
	if page=="ending":
		if s.act==1:
			switch_act(2)
			return
		var before = s.duplicate(true)
		s.epilogue=false
		if not _commit_change(before):return
	go("work")

func _toggle(setting):
	s[setting]=not s[setting]
	if setting in ["audio","motion"]:
		video.config.set_value("game",setting,s[setting])
		video.save(self)
	if save_slot>=0:save_game()
	go("settings",1)

func _reset():
	if save_slot<0:return
	var before = s
	s=initial()
	video.apply_game(self)
	meta.setup(self)
	progress.setup(s)
	if not _commit_change(before):return
	go("intro")

func _quit_game():
	save_game()
	get_tree().quit()

func _award(r):
	var old_medals=s.badges.size()
	var old_tasks=s.trials.size()
	progress.award(s,r)
	r.prize_boxes=Loot.milestone(s,old_medals,old_tasks)

func _close_flight() -> void:
	# Także przy przerwaniu lotu, zmianie trybu i wyjściu z gry.
	if settlement == null:return
	settlement = null
	platform.end_flight()

func _launch():
	settlement = FlightSettlement.new(s)
	drops.active()
	platform.begin_flight()
	var mods=meta.effects(self,platform.official())
	if not duo:
		progress.effects(s,mods)
		if s.act==2 and not modes.mode:research.effects(s,mods)
	sim=modes.launch(self,mods) if modes.mode else Sim.new(s,mods,meta.boss(self),duo!=0)
	sim.f.lan=team.online()
	view=FlightView.new()
	view.controls=controls
	if not duo and not modes.mode:view.fear=s.get("pilot",{}).get("fear",{}).duplicate()
	view.motion=s.get("motion",true)
	view.record_step(sim.f)
	view.size=Vector2(1280,800)
	add_child(view)
	if not duo and not modes.mode and platform.social_ready():
		var marks=Markers.new()
		add_child(marks)
		marks.setup(self,platform.friends(s.act))
	controls.reset()
	if s.audio:
		effects.start_loops(self, sim.f.mode != 0)
	flight_button=btn(self,"Start" if nav.pad else "Esc",Rect2(1176,15,85,49),_pause,29,"tab")
	team.flight_ui(self)
	sound("start")

func _pause():
	drops.rest()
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

func _process(dt):
	nav.poll(dt)

func _input(ev):
	drops.input(self,ev)
	nav.device(ev)
	if page=="flight" and sim.f.arrival:
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE] or ev is InputEventJoypadButton and ev.pressed:
			get_viewport().set_input_as_handled()
			_finish_arrival()
		return
	if page!="flight" or is_instance_valid(pause_layer) or sim.f.over:return
	controls.capture(ev, self)

func _physics_process(dt):
	if page!="flight":return
	drops.flight(self)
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
	if sim.hits>step_before:
		sound("smack")
		if not sim.f.contact.is_empty():
			var name=sim.f.contact.foe.name
			settlement.victories.append(name)
			view.fear.erase(name)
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

func _land(show_arrival: bool = false) -> void:
	if settlement == null:return
	result = sim.results()
	result.day = progress.day(s)
	if duo:
		_close_flight()
		if duo == 1:
			first = result
			duo = 2
			go("ready")
		else:
			result.message = "Te same części, dwa loty. Zapis kampanii pozostaje bez zmian."
			go("results")
		return
	var extra := ""
	if modes.mode:
		settlement.mode(self, result)
	else:
		extra = settlement.campaign(self, result)
	_close_flight()
	if not save_game():extra = "Nie udało się zapisać wyniku lotu na dysku."
	if show_arrival:
		arrival_note = extra
		return
	go("results")
	if not extra.is_empty():note(extra)

func _unhandled_key_input(ev):
	if not ev is InputEventKey or not ev.pressed:return
	if page!="flight":
		if ev.keycode==KEY_F11 and not ev.echo:_fullscreen()
		elif nav.key(ev):get_viewport().set_input_as_handled()
		return
	if ev.echo:return
	if ev.keycode==KEY_F11:_fullscreen()
	elif ev.keycode==KEY_ESCAPE:_pause()
	elif is_instance_valid(pause_layer):nav.key(ev)
	else:
		_flight_press(ev.keycode==controls.keys[3],ev.keycode==controls.keys[4])

func _unhandled_input(ev):
	if not ev is InputEventJoypadButton or not ev.pressed:return
	if page!="flight":nav.button(ev)
	elif ev.button_index==JOY_BUTTON_START:_pause()
	elif is_instance_valid(pause_layer):
		if ev.button_index==JOY_BUTTON_B:_pause()
		else:nav.button(ev)
	else:
		_flight_press(ev.button_index==JOY_BUTTON_A,ev.button_index==JOY_BUTTON_X)

func _flight_press(boost:bool,kick:bool):
	if boost and sim.f.ramp>=1:controls.queued_press=true
	if kick:controls.queued_kick=true
