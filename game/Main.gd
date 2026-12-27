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
var slots_origin="title"
var new_only=false
var settings_origin="title"
var team_origin="work"
var video = preload("res://ui/VideoOptions.gd").new()
const FarmUI = preload("res://ui/FarmUI.gd")
const FarmTitle = preload("res://ui/FarmTitle.gd")
const OptionsPanel = preload("res://ui/OptionsPanel.gd")
const KEYS = ["distance","altitude","duration","speed"]
var modes=preload("res://progression/Modes.gd").new()
var progress=preload("res://progression/Progression.gd").new()
const Acts = preload("res://progression/Acts.gd")
const Polar = preload("res://progression/PolarGear.gd")
var research = preload("res://progression/Research.gd").new()
const ResearchPage = preload("res://ui/ResearchPage.gd")
const ResearchTree = preload("res://ui/ResearchTree.gd")
var study_node = -2
var campaigns = preload("res://ui/CampaignPages.gd").new()
var study_index = 0
var kit: Array:
	get:
		return Polar.KIT if s.get("act",1)==2 and modes.mode in ["","series"] else Catalog.KIT
var foes=Enemies.FOES
var controls = preload("res://flight/FlightControls.gd").new()
var menus = preload("res://ui/Menus.gd").new()
var profile = preload("res://ui/Profile.gd").new()
var rewards = preload("res://ui/Rewards.gd").new()
var mode_pages = preload("res://ui/ModePages.gd").new()
var workshop=preload("res://ui/Workshop.gd").new()
var barn_scene
var pending_pose = ""
const PilotMemory=preload("res://progression/PilotMemory.gd")
var pilot_day=""
var flight_victories=[]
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
const Loot=preload("res://progression/Loot.gd")
const Hub=preload("res://ui/Coop.gd")
const Locker=preload("res://ui/Locker.gd")
const Cargo=preload("res://ui/Cargo.gd")
const Store=preload("res://ui/Store.gd")
const Reveal=preload("res://ui/Reveal.gd")
const Club=preload("res://ui/Club.gd")
const Markers=preload("res://ui/RecordMarkers.gd")
const HUB_PAGES=["hub","locker","cargo","shop","market","offer","prize","club"]
var drops=preload("res://progression/DailyDrops.gd").new()
const DropToast=preload("res://ui/DropToast.gd")
var platform=preload("res://platform/Services.gd").new()
var hub_tab=0
var hub_origin="work"
var sub_from_hub=false
var trail=[]
var offered=""
var offer_set=0
var shopping=false
var trade_id=""
var trade_instance=""
var remote_box=""
var outcome={}
var cargo_choice=""
var stock_before_flight={}
var saving=true
var load_issue=false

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

func _show_slots(fresh=false):
	slots_origin = settings_origin if page=="settings" else (page if page in ["title","hub"] else "work")
	new_only = fresh
	go("saves")

func _title_action(action):
	if page!="title":return
	match action:
		"continue":
			if default_slot>=0:_choose_slot(default_slot)
			else:_show_slots(true)
		"hub":
			if default_slot<0:
				_show_slots(true)
				note("Najpierw wybierz wolny zapis. Kurnik należy do profilu gracza.")
			elif _load_slot(default_slot):go("hub")
		"new":_show_slots(true)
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
	drops.checkpoint=0
	save_slot=index
	cargo_choice=""
	pilot_day=""
	load_issue=slot.get("backup",false)
	s=SaveSlots.initial()
	s.merge(slot.get("data",{}),true)
	video.apply_game(self)
	meta.setup(self)
	progress.setup(s)
	Acts.setup(s,SaveSlots.initial())
	hub_tab=0
	result={}
	last_page=0
	modes.mode=""
	modes.slot=0
	if slot.is_empty():save_game()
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
	var before = s.cash
	match Equipment.upgrade(s, index):
		Equipment.Purchase.MAX_LEVEL:
			note("To już najwyższy poziom.")
		Equipment.Purchase.INSUFFICIENT:
			if is_instance_valid(barn_scene):barn_scene.react("poor")
			var missing = Equipment.next_price(s, index) - s.cash
			note("Brakuje " + money(missing) + ". Następny lot to kolejna wypłata.")
		Equipment.Purchase.BOUGHT:
			save_game()
			sound("buy")
			if is_instance_valid(barn_scene):
				barn_scene.purchase(self,index,before)
			else:
				go("work")

func switch_act(next: int) -> void:
	if page not in ["acts","ending"] or not s.oasis_done:return
	s.epilogue=false
	Acts.travel(s,next)
	result={}
	last_page=0
	save_game()
	go("work")

func open_tree(slot: int,index: int) -> void:
	if s.act!=2:return
	study_index=index
	go("tree",slot)

func open_research(slot: int,index: int,node: int=-2) -> void:
	study_node=node
	if s.act!=2:return
	study_index=index
	go("research",slot)

func return_catalog(slot: int,index: int) -> void:
	last_page=workshop.page_for(kit[slot],slot,index)
	go("catalog",slot)

func study_action(slot: int,index: int,n: int) -> void:
	if page!="research" or s.act!=2 or arg_now!=slot or index!=study_index:return
	var previous = Acts.earned(s)
	var warning = research.act(self,slot,index,n)
	if not warning.is_empty():
		note(warning)
		return
	study_node=n
	save_game()
	sound("buy")
	go("research",slot)
	if Acts.earned(s)>previous:note("Nowa gwiazdka! Rozbuduj bazę w menu Aktów.")

func equip(slot: int, index: int) -> void:
	var old = s.gear[slot]
	match Equipment.equip(s, slot, index, progress.omega(s)):
		Equipment.Purchase.NEED_RESEARCH:
			open_research(slot,index)
			return
		Equipment.Purchase.LOCKED:
			note("Najpierw odblokuj katalog Omega w sklepie bonusowym.")
			return
		Equipment.Purchase.INSUFFICIENT:
			get_tree().call_group("catalog_pilot","react","poor")
			note("Brakuje " + money(kit[slot][index].price - s.cash) + ".")
			return
		Equipment.Purchase.BOUGHT:
			sound("buy")
	save_game()
	if old!=s.gear[slot]:pending_pose="equip%d"%slot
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
	if not duo:
		pending_pose=workshop.finish_pose(result)
	go("ending" if s.epilogue else "work")

func drop_notice(id:String,total:int):
	if is_instance_valid(barn_scene):barn_scene.refresh_crate(self)
	var message=DropToast.new()
	add_child(message)
	message.show_drop(self,id,total)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and drops!=null:drops.rest()
	if what==NOTIFICATION_WM_CLOSE_REQUEST and save_slot>=0 and drops.checkpoint>0:save_game()

func _clear():
	effects.stop_loops()
	for c in get_children():
		if c is AudioStreamPlayer or c is DropToast:continue
		remove_child(c)
		c.queue_free()
	toast=null
	barn_scene=null
	pause_layer=null
	view=null
	sim=null

func hub_back():
	if not trail.is_empty():
		var pair=trail.pop_back()
		_navigate(pair[0],pair[1])
	else:go(hub_origin)

func leave_sheet():
	go("hub" if sub_from_hub else "work")

func trade_info(id:String):
	trade_id=id
	trade_instance=""
	_push("market",0)

func offer_remote(id:String,instance:String):
	if not platform.can("open",instance):return
	offered=id
	remote_box=instance
	offer_set=0
	shopping=false
	_push("offer",0)

func offer(id:String,buying:bool,theme:int=0):
	remote_box=""
	offer_set=theme
	if id not in Loot.items(2):return
	offered=id
	shopping=buying and id in Loot.STANDARD
	_push("offer",0)

func _store_loot(previous:Dictionary) -> bool:
	if save_game():return true
	s=previous
	_navigate(page,arg_now)
	note("Nie udało się zapisać ekwipunku. Cofnięto operację.")
	return false

func simulate_order(order:Dictionary):
	if page!="offer" or not shopping or offered!=order.get("id"):return
	var previous=s.duplicate(true)
	if not platform.simulate(s,order):return
	if not _store_loot(previous):return
	sound("buy")
	shopping=false
	_navigate("offer",0)
	note("Dodano do szafki  •  %s ×%d  •  Zapłacono 0,00 zł"%[Loot.info(offered).name,order.count])

func unseal(id:String):
	if page!="offer" or shopping or id!=offered:return
	if not remote_box.is_empty():
		if platform.inventory().get(remote_box,{}).get("def")==id:platform.request("open",remote_box)
		hub_back()
		return
	var previous=s.duplicate(true)
	var prize=Loot.unseal(s,id)
	if prize.is_empty():return
	if not _store_loot(previous):return
	outcome=prize
	_navigate("prize",0)

func melt(picks:Dictionary):
	if page!="locker" or arg_now!=5:return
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
	offer(outcome.source,false,offer_set)

func wear_prize(id:String) -> bool:
	if page!="prize" or id not in outcome.prizes or Loot.equipped(s,id):return false
	var previous=s.duplicate(true)
	var error=Loot.toggle(s,id)
	if error:
		note(error)
		return false
	if not save_game():
		s=previous
		return false
	sound("buy")
	return true

func open_flight_boxes():
	if page!="results" or result.get("box_drops",{}).is_empty() or s.epilogue:return
	hub_origin="results"
	trail.clear()
	cargo_choice=Loot.preferred_box(s,result.box_drops)
	go("cargo")

func finish_prize():
	if outcome.source=="forge":go("locker",5)
	else:
		cargo_choice=outcome.source if Loot.count(s,outcome.source)>0 else Loot.preferred_box(s)
		go("cargo")

func _push(screen,arg):
	if screen!=page and page in HUB_PAGES and page not in ["offer","prize"]:
		trail.append([page,arg_now])
	_navigate(screen,arg)

func go(screen,arg=0):
	if screen=="relics":screen="locker"
	if screen=="market":
		remote_box=""
		trade_id=""
		trade_instance=""
	if screen in ["work","title"]:
		hub_origin=screen
		trail.clear()
		sub_from_hub=false
	if page in ["title","work"] and screen in HUB_PAGES:
		if screen=="cargo":cargo_choice=Loot.preferred_box(s)
		hub_origin=page
		trail.clear()
	if page=="player" and screen=="locker":trail=[["player",0]]
	if page=="hub" and screen not in HUB_PAGES and screen not in ["work","title"]:
		sub_from_hub=true
	if screen=="hub":
		if page=="team":team.leave()
		trail.clear()
		sub_from_hub=false
		arg=hub_tab
	if screen in HUB_PAGES and screen!="hub":
		for i in trail.size():
			if trail[i][0]==screen:
				trail.resize(i)
				_navigate(screen,arg)
				return
		_push(screen,arg)
		return
	_navigate(screen,arg)

func _navigate(screen,arg):
	if screen in ["bonus","archive"] and s.act!=1:screen="work"
	if page not in drops.PREP or screen not in drops.PREP:drops.rest()
	if screen in ["title","saves","reset"]:
		for child in get_children():
			if child is DropToast:child.queue_free()

	if screen=="settings" and page in ["title","work","hub"]:
		settings_origin=page
	if screen=="team" and page!="team":team_origin=page if page in ["title","hub"] else "work"
	if screen=="work" and team_origin=="title":
		screen="title"
	if screen not in ["catalog","enchant","bonus","archive","challenges","medals","work","ending"]:
		pending_pose=""
	_clear()
	page=screen
	# Wygładzamy brzegi kartek i przycisków bez obciążania każdej klatki lotu.
	if not OS.has_feature("web"):
		var high_res = video.resolution==2160 or (video.resolution==0 and get_window().size.x>=3200)
		var aa=Viewport.MSAA_2X if high_res else Viewport.MSAA_4X
		if page=="flight" or not video.smooth:aa=Viewport.MSAA_DISABLED
		if get_viewport().msaa_2d!=aa:get_viewport().msaa_2d=aa
	arg_now=arg
	queue_redraw()
	match page:
		"title":
			team.leave()
			team_origin="work"
			duo=0
			first={}
			default_slot=_last_slot()
			var title=FarmTitle.new()
			FarmUI.mount(self,title)
			title.setup(self,default_slot>=0)
		"hub","locker","cargo","shop","offer","market","prize","club":
			var panel
			match page:
				"hub":panel=Hub.new()
				"locker":panel=Locker.new()
				"cargo":panel=Cargo.new()
				"club":panel=Club.new()
				"prize":panel=Reveal.new()
				_:panel=Store.new()
			FarmUI.mount(self,panel)
			if page in ["hub","cargo","shop","offer","market","prize"]:
				var room=preload("res://ui/BarnArt.gd").new()
				room._polar=s.act==2
				room.size=panel.size
				room.mouse_filter=Control.MOUSE_FILTER_IGNORE
				room.show_behind_parent=true
				panel.add_child(room)
			panel.setup(self,arg)
		"saves":workshop.saves(self)
		"settings":
			var panel=OptionsPanel.new()
			FarmUI.mount(self,panel)
			panel.setup(self,arg)
		"intro","ending": menus.story(self)
		"acts":campaigns.acts(self)
		"base":campaigns.base(self)
		"tree","research":
			if s.act!=2:
				go("work")
				return
			var screen_ui=ResearchTree.new() if page=="tree" else ResearchPage.new()
			FarmUI.mount(self,screen_ui)
			screen_ui.show_page(self,arg)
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
		"reset":menus.reset(self)
		"bonus","challenges","medals":rewards.show_page(self,page,arg)
		"archive":menus.story(self, arg)
		"help":menus.help(self)
		_:profile.show_page(self,page,arg)

func _story_next():
	if page=="ending":
		if s.act==1:
			switch_act(2)
			return
		s.epilogue=false
		save_game()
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
	s=initial()
	video.apply_game(self)
	meta.setup(self)
	progress.setup(s)
	save_game()
	go("intro")

func _quit_game():
	save_game()
	get_tree().quit()

func _award(r):
	var old_medals=s.badges.size()
	var old_tasks=s.trials.size()
	progress.award(s,r)
	r.prize_boxes=Loot.milestone(s,old_medals,old_tasks)

func _remember(r):
	var equipment_names=[]
	for i in 4:equipment_names.append(gear(i).name)
	var book=s.closet.records
	var key=str(s.act)
	var weekly="week"+key
	var week=Loot.week()
	var boss_total=s.cleared+int(s.kills[0]+s.kills[1]+s.kills[2])
	var row={"distance":r.distance,"altitude":r.altitude,"speed":r.speed,"days":r.day,"bosses":boss_total,
		"skin":s.closet.wear,"week":week,"gear":equipment_names}
	if r.distance>0 and r.new_record:book[key]=row
	if r.distance>0 and (book.get(weekly,{}).get("week",-1)!=week or r.distance>book[weekly].distance):book[weekly]=row
	platform.submit(s.act,row)

func _launch():
	# Różnica obejmuje skrzynki z lotu i z rozliczenia. Podgląd wyników
	# oraz powrót z ładowni nigdy ponownie nie przyznają nagrody.
	stock_before_flight=s.closet.stock.duplicate()
	drops.active()
	platform.begin_flight()
	var mods=meta.effects(self,platform.official())
	if not duo:
		progress.effects(s,mods)
		if s.act==2 and not modes.mode:research.effects(s,mods)
	sim=modes.launch(self,mods) if modes.mode else Sim.new(s,mods,meta.boss(self),duo!=0)
	sim.f.lan=team.online()
	flight_victories.clear()
	view=FlightView.new()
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
	flight_button=btn(self,"Esc",Rect2(1176,15,85,49),_pause,29,"tab")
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

func _input(ev):
	drops.input(self,ev)
	if page=="flight" and sim.f.arrival:
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE]:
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
			flight_victories.append(name)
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

func _flight_boxes(r:Dictionary):
	r.box_drops={}
	for id in Loot.items(2):
		var gained=Loot.count(s,id)-stock_before_flight.get(id,0)
		if gained>0:r.box_drops[id]=gained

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
			var medals=s.badges.size()
			progress.mode_award(s,r)
			Loot.milestone(s,medals,s.trials.size())
		_flight_boxes(r)
		save_game()
		go("results")
		return
	var prev_level=level()
	var old_stars=Acts.earned(s)
	var prestige=Acts.prestige(s)
	var had_boss=not meta.boss(self).is_empty()
	if s.act==1:
		s.record=maxf(s.record,r.distance)
		if r.hits>0:s.damage=0
		s.damage+=r.damage
		s.cleared=mini(foes.size(),s.cleared+r.hits)
	else:
		s.polar=maxf(s.polar,r.distance)
		research.settle(s,r)
		if s.finished and r.won:
			r.won=false
	for i in range(4):
		s.best[i]=maxf(s.best[i],r[KEYS[i]])
	_award(r)
	PilotMemory.record(s,r,sim.f.contact,flight_victories)
	s.day+=1
	s.cash+=r.cash
	s.xp+=r.xp
	s.bp+=r.bp
	var before=s.cash
	var extra=meta.settle(self,r)
	if platform.official():
		var ticket=platform.participation_ticket()
		if ticket and Loot.event(s,"tournament-"+ticket,true):extra+="   •   Złota skrzynka za udział"
	_flight_boxes(r)
	_remember(r)
	platform.end_flight()
	r.cash+=s.cash-before
	if level()>prev_level:
		extra+="   Nowy poziom %d! Rozdaj punkty w profilu."%level()
	if r.won:
		if s.act==1:
			s.oasis_done=true
		else:
			s.finished=true
		s.epilogue=true
	var stars=Acts.earned(s)-old_stars
	if stars>0:r.unlocks.append("Gwiazdki bazy  +%d"%stars)
	if Acts.prestige(s)>prestige:r.unlocks.append("Prestiż  %d"%Acts.prestige(s))
	if r.altitude>=World.SPACE_HEIGHT and not r.message:
		r.message="W kosmosie! Najwyższy punkt lotu to %s m."%num(r.altitude)
	if not r.message:
		r.message="Kup dłuższą rampę. Krótko stuknij A, żeby unieść dziób. Przytrzymaj, żeby zrobić obrót." if s.day==2 and s.cash>=25 else "Ustaw niewielki kąt, puść klawisz i szybuj. Dopalacz przedłuży lot."
		if s.act==2:
			if had_boss:r.message="Obniż lot przed morsem. Zwiększ siłę, zakładając ładunek."
			elif s.finished:r.message="Wolny lot  •  Rekord %s m  •  Prestiż %d/3" % [num(s.polar),Acts.prestige(s)]
			else:r.message="W Badaniach wybierz moduł, zbadaj go za PN i kup za pieniądze."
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
				go(slots_origin)
			KEY_1,KEY_2,KEY_3:_choose_slot(ev.keycode-KEY_1)
			KEY_SPACE,KEY_ENTER:_choose_slot(default_slot)
		return
	match ev.keycode:
		KEY_ESCAPE:
			match page:
				"flight":_pause()
				"results":after_results()
				"ending":
					if s.act==1:switch_act(1)
					else:_story_next()
				"intro":_story_next()
				"acts","medals","challenges","bonus","player":leave_sheet()
				"hub","shop","locker","cargo","offer","market","club":hub_back()
				"prize":finish_prize()
				"base":go("acts")
				"research":open_tree(arg_now,study_index)
				"tree":go("work")
				"archive":go("bonus",10)
				"build":go("modes")
				"prizes":go("results")
				"modes":go("work")
				"settings":go(settings_origin)
				"team":go(team_origin)
				"catalog","expeditions","ready":go("work")
				"enchant":go("catalog",arg_now)
				"tasks","contracts","bosses":go("expeditions")
				"reset","help":go("settings",1)
				"work":go("settings")
		KEY_SPACE,KEY_ENTER:
			match page:
				"intro","ending":_story_next()
				"archive":go("bonus",10)
				"work":start()
				"ready","build":go("flight")
				"prizes":go("results")
				"results":after_results()
	if page=="flight" and not is_instance_valid(pause_layer):
		if ev.keycode==controls.keys[3] and sim.f.ramp>=1:controls.queued_press=true
		if ev.keycode==controls.keys[4]:controls.queued_kick=true
