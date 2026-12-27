extends RefCounted

## Otwiera strony i tłumaczy czynności menu na aktualny ekran. Strona powstaje ze
## stanu profilu, więc powrót nie przechowuje obiektów poprzednich ekranów.
const FarmUI = preload("res://ui/FarmUI.gd")
const Shell = preload("res://ui/Shell.gd")
const DropToast = preload("res://ui/DropToast.gd")
const Barn = preload("res://ui/Barn.gd")
const Trip = preload("res://ui/Trip.gd")
const Pilot = preload("res://ui/PilotPage.gd")
const Store = preload("res://ui/Store.gd")

# Strona i zakładka, pod którą leży. Wszystkie dostają ten sam pasek.
const PAGES = {
	"work":[Barn,0], "catalog":[Barn,0],
	"tree":[preload("res://ui/ResearchTree.gd"),0], "research":[preload("res://ui/ResearchPage.gd"),0],
	"expeditions":[Trip,1], "tasks":[preload("res://ui/Tasks.gd"),1], "modes":[preload("res://ui/ModesPage.gd"),1], "build":[preload("res://ui/Builder.gd"),1],
	"locker":[preload("res://ui/Locker.gd"),2], "cargo":[preload("res://ui/Cargo.gd"),2],
	"shop":[preload("res://ui/Shop.gd"),3], "offer":[Store,3], "market":[Store,2],
	"player":[Pilot,4], "medals":[Pilot,4], "stats":[Pilot,4], "base":[Pilot,4],
	"team":[preload("res://ui/Crew.gd"),-1]
}
# Ekrany na cały kadr, bez paska.
const FULL = {
	"settings":preload("res://ui/OptionsPanel.gd"), "help":preload("res://ui/HelpPanel.gd"),
	"saves":preload("res://ui/SavesPanel.gd"), "results":preload("res://ui/Report.gd"),
	"ready":preload("res://ui/DuelPlan.gd"), "prize":preload("res://ui/Reveal.gd")
}
const NO_ARROW = ["offer","market","team","build"]
# Po lądowaniu gracz może jeszcze trzymać spację od dopalacza.
const LANDING_GUARD_MS = 650

var _source := ["work",0]
var _shown_at := 0

func back(u) -> void:
	go(u,_source[0],_source[1])

func go(u, screen: String, arg: int = 0) -> void:
	# Oferta i wynik otwarcia są chwilowe. Pamiętamy tylko stronę, z której przyszły.
	if screen in ["offer","market"] and u.page not in ["offer","market","prize"]:_source = [u.page,u.arg_now]
	if screen=="market":
		u.remote_box = ""
		u.trade_id = ""
		u.trade_instance = ""
	if screen=="cargo" and u.page not in ["cargo","prize","offer","results"]:u.cargo_choice = u.Loot.preferred_box(u.s)
	show(u,screen,arg)

# Zmiana widoku bez zapamiętywania miejsca powrotu.
func show(u, screen: String, arg: int) -> void:
	if u.s.act==2 and screen=="catalog":
		arg = clampi(arg,0,3)
		u.study_index = u.s.gear[arg]
		u.study_node = -2
		screen = "tree"
	if screen in ["tree","research"] and u.s.act!=2:screen = "work"
	if screen=="base" and not u.s.oasis_done:screen = "player"
	if u.page not in u.drops.PREP or screen not in u.drops.PREP:u.drops.rest()
	if screen in ["title","saves","reset"]:
		for child in u.get_children():
			if child is DropToast:child.queue_free()
	var previous = [u.page,u.arg_now]
	if screen=="settings" and (u.page=="title" or PAGES.has(u.page)):u.settings_origin = previous
	if screen=="help" and u.page!="help":u.help_origin = previous
	if screen=="team" and u.page!="team":u.team_origin = previous if u.page=="title" or PAGES.has(u.page) else ["work",0]
	if screen in ["title","work"]:_leave_team(u)
	if screen=="work" and u.team_origin[0]=="title" and u.save_slot<0 and u.saving:screen = "title"
	if screen not in ["catalog","tree","research","work","ending"]:u.pending_pose = ""
	if screen in ["work","expeditions","modes","title"]:u.modes.mode = ""
	u._clear()
	u.page = screen
	u.arg_now = arg
	_shown_at = Time.get_ticks_msec()
	_antialiasing(u)
	u.queue_redraw()
	if PAGES.has(screen):
		if screen=="work" and not u.s.started:
			u.s.started = true
			u.save_game()
		_mount(u,screen,arg)
		return
	if FULL.has(screen):
		u.screen = FULL[screen].new()
		FarmUI.mount(u,u.screen)
		u.screen.setup(u,arg)
		return
	match screen:
		"title":
			u.team_origin = ["work",0]
			u.default_slot = u._last_slot()
			u.screen = preload("res://ui/FarmTitle.gd").new()
			FarmUI.mount(u,u.screen)
			u.screen.setup(u,u.default_slot>=0)
		"intro","ending":u.menus.story(u)
		"archive":u.menus.story(u,arg)
		"flight":u._launch()
		_:push_error("Nieznany ekran "+screen)

func _mount(u, screen: String, arg: int) -> void:
	var shell = Shell.new()
	FarmUI.mount(u,shell)
	u.shell = shell
	var guest = u.save_slot<0 and u.saving
	var tab = _source_tab(u) if screen=="offer" else PAGES[screen][1]
	shell.setup(u,tab,PAGES[screen][0]!=Barn,screen not in NO_ARROW,guest)
	u.screen = PAGES[screen][0].new()
	shell.place(u.screen)
	u.screen.setup(u,arg)

func _source_tab(_u) -> int:
	return PAGES[_source[0]][1] if PAGES.has(_source[0]) else 3

func _leave_team(u) -> void:
	u.team.leave()
	u.duo = 0
	u.first = {}

func _antialiasing(u) -> void:
	# Wygładzamy brzegi kartek bez obciążania każdej klatki lotu.
	if OS.has_feature("web"):return
	var high_res = u.video.resolution == 2160 or (u.video.resolution == 0 and u.get_window().size.x >= 3200)
	var aa = Viewport.MSAA_2X if high_res else Viewport.MSAA_4X
	if u.page == "flight" or not u.video.smooth:aa = Viewport.MSAA_DISABLED
	var viewport = u.get_viewport()
	if viewport.msaa_2d != aa:viewport.msaa_2d = aa

# Wspólne czynności klawiatury i pada. Otwarte okno zatrzymuje wszystko poza
# ruchem kursora, wyborem i zamknięciem.
func act(u, action: String, value := 0) -> void:
	var window = u.nav.modal()
	if window!=null:
		match action:
			"accept":
				if not u.nav.press():u.nav.move(Vector2.ZERO)
			"back":window.get_meta("close").call()
			"fly":
				if window.has_meta("fly"):window.get_meta("fly").call()
		return
	if u.page=="saves" and action=="tab" and value<3:
		u._choose_slot(value)
		return
	var tabbed = PAGES.has(u.page) and is_instance_valid(u.shell) and not u.shell.guest
	match action:
		"tab":
			if tabbed:u.shell.open_tab(value)
		"tab-","tab+":
			if tabbed:u.shell.open_tab(posmod(maxi(0,u.shell.section)+(1 if action=="tab+" else -1),Shell.TABS.size()))
		"sub-","sub+":
			var step = 1 if action=="sub+" else -1
			if is_instance_valid(u.screen) and u.screen.has_method("sub_step"):u.screen.sub_step(step)
			elif is_instance_valid(u.shell):u.shell.step_sub(step)
		"team":
			if tabbed:u.toggle_team()
		"settings":
			if tabbed or u.page=="title":go(u,"settings")
			elif u.page=="settings":_escape(u)
		"help":
			if u.page=="help":_escape(u)
			elif tabbed or u.page in ["title","settings"]:go(u,"help")
		"accept":_accept(u)
		"alt","search":
			if is_instance_valid(u.screen) and u.screen.has_method(action):u.screen.call(action)
		"fly":_fly(u)
		"back":_escape(u)

func _accept(u) -> void:
	if u.nav.press():return
	if is_instance_valid(u.screen) and u.screen.has_method("accept"):
		u.screen.accept()
		return
	match u.page:
		"intro","ending":u._story_next()
		"archive":go(u,"shop",10)
		_:u.nav.move(Vector2.ZERO)

func _fly(u) -> void:
	match u.page:
		"intro","ending":u._story_next()
		"archive":go(u,"shop",10)
		"ready","build":go(u,"flight")
		"saves":u._choose_slot(u.default_slot)
		"results":
			if Time.get_ticks_msec()-_shown_at<LANDING_GUARD_MS:return
			if u.result.get("won",false) or u.s.epilogue:u.after_results()
			else:u.retry()
		"team","prize":
			if u.screen.has_method("fly"):u.screen.fly()
		_:
			if is_instance_valid(u.shell) and is_instance_valid(u.shell.launch):u.start()

func _escape(u) -> void:
	if is_instance_valid(u.screen) and u.screen.has_method("back") and u.screen.back():return
	match u.page:
		"title":pass
		"work":go(u,"settings")
		"results":u.after_results()
		"ending":
			if u.s.act==1:u.switch_act(1)
			else:u._story_next()
		"intro":u._story_next()
		"archive":go(u,"shop",10)
		"offer","market":back(u)
		"prize":u.finish_prize()
		"saves":go(u,u.slots_origin[0],u.slots_origin[1])
		"settings":go(u,u.settings_origin[0],u.settings_origin[1])
		"help":go(u,u.help_origin[0],u.help_origin[1])
		"team":go(u,u.team_origin[0],u.team_origin[1])
		"research":u.open_tree(u.arg_now,u.study_index)
		"build":go(u,"modes")
		"ready":go(u,"team",2)
		_:go(u,"work")
