extends RefCounted

## Nawigacja nie przechowuje obiektów ekranów. Po powrocie budujemy je ze
## stanu profilu oraz numeru poprzedniej zakładki, także po otwarciu nagrody.
const FarmUI = preload("res://ui/FarmUI.gd")
const FarmTitle = preload("res://ui/FarmTitle.gd")
const OptionsPanel = preload("res://ui/OptionsPanel.gd")
const ResearchPage = preload("res://ui/ResearchPage.gd")
const ResearchTree = preload("res://ui/ResearchTree.gd")
const DropToast = preload("res://ui/DropToast.gd")
const Store = preload("res://ui/Store.gd")
const BarnArt = preload("res://ui/BarnArt.gd")
const HUB_SCREENS = {
	"hub": preload("res://ui/Coop.gd"),
	"locker": preload("res://ui/Locker.gd"),
	"cargo": preload("res://ui/Cargo.gd"),
	"prize": preload("res://ui/Reveal.gd"),
	"club": preload("res://ui/Club.gd"),
	"shop": Store, "offer": Store, "market": Store
}

const INVENTORY = ["locker", "cargo", "shop"]

var _origin := "work"
var _trail := []

func return_name(u) -> String:
	var previous = _origin if _trail.is_empty() else _trail[-1][0]
	match previous:
		"work":return "Przystań" if u.s.act==2 else "Warsztat"
		"results":return "Wyniki"
		"player":return "Profil"
		"hub":return "Kurnik"
		"cargo":return "Skrzynki"
		"locker":return "Ekwipunek"
		"shop":return "Sklep"
		"title":return "Menu"
	return "Wróć"

func back(u) -> void:
	if _trail.is_empty():
		go(u, _origin)
		return
	var last = _trail.pop_back()
	show(u, last[0], last[1])

func push(u, screen: String, arg: int = 0) -> void:
	# Okno potwierdzenia i wynik otwarcia skrzynki są jednorazowe.
	if screen != u.page and u.page in HUB_SCREENS and u.page not in ["offer", "prize"]:
		_trail.append([u.page, u.arg_now])
	show(u, screen, arg)

func go(u, screen: String, arg: int = 0) -> void:
	# Skrzynki stanowią jedną zakładkę, również ze starych skrótów profilu.
	if screen=="locker" and arg==2:
		screen="cargo"
		arg=0
	if screen in INVENTORY:
		if u.page in INVENTORY or u.page in ["prize","offer"]:
			# Pomiń ekran jednorazowy i jego zakładkę źródłową.
			while not _trail.is_empty() and _trail[-1][0] in INVENTORY:
				_trail.pop_back()
			show(u,screen,arg)
			return
		if screen=="cargo" and u.page!="results":u.cargo_choice=u.Loot.preferred_box(u.s)
	if screen == "market":
		u.remote_box = ""
		u.trade_id = ""
		u.trade_instance = ""
	if screen in ["work", "title"]:
		_origin = screen
		_trail.clear()
		u.sub_from_hub = false
	if u.page in ["title", "work"] and screen in HUB_SCREENS:
		_origin = u.page
		_trail.clear()
	elif u.page == "results" and screen == "cargo":
		_origin = "results"
		_trail.clear()
	elif u.page == "player" and screen in INVENTORY:
		_trail = [["player", 0]]
	if u.page == "hub" and screen not in HUB_SCREENS and screen not in ["work", "title"]:
		u.sub_from_hub = true
	if screen == "hub":
		if u.page == "team":u.team.leave()
		_trail.clear()
		u.sub_from_hub = false
		arg = u.hub_tab
	elif screen in HUB_SCREENS:
		# Skrót do otwartego wcześniej ekranu nie tworzy pętli w historii.
		var previous = _trail.find_custom(func(entry):return entry[0] == screen)
		if previous == -1:
			push(u, screen, arg)
			return
		_trail.resize(previous)
	show(u, screen, arg)

# Zmiana widoku bez dodawania nowej pozycji do historii.
func show(u, screen: String, arg: int) -> void:
	if screen in ["bonus", "archive"] and u.s.act != 1:screen = "work"
	if u.s.act==2 and screen in ["catalog","enchant"]:
		arg=clampi(arg,0,3)
		u.study_index=u.s.gear[arg]
		u.study_node=-3 if screen=="enchant" else -2
		screen="research" if screen=="enchant" else "tree"
	if u.page not in u.drops.PREP or screen not in u.drops.PREP:u.drops.rest()
	if screen in ["title", "saves", "reset"]:
		for child in u.get_children():
			if child is DropToast:child.queue_free()
	if screen == "settings" and u.page in ["title", "work", "hub"]:
		u.settings_origin = u.page
	if screen == "team" and u.page != "team":
		u.team_origin = u.page if u.page in ["title", "hub"] else "work"
	if screen == "work" and u.team_origin == "title":screen = "title"
	if screen not in ["catalog", "enchant", "bonus", "archive", "challenges", "medals", "work", "ending"]:
		u.pending_pose = ""
	u._clear()
	u.page = screen
	u.arg_now = arg
	_antialiasing(u)
	u.queue_redraw()
	if screen in HUB_SCREENS:
		_mount_hub(u, screen, arg)
		return
	match screen:
		"title":
			_leave_team(u)
			u.team_origin = "work"
			u.default_slot = u._last_slot()
			var title = FarmTitle.new()
			FarmUI.mount(u, title)
			title.setup(u, u.default_slot >= 0)
		"saves":u.workshop.saves(u)
		"settings":
			var panel = OptionsPanel.new()
			FarmUI.mount(u, panel)
			panel.setup(u, arg)
		"intro", "ending":u.menus.story(u)
		"acts":u.campaigns.acts(u)
		"base":u.campaigns.base(u)
		"tree", "research":
			if u.s.act != 2:
				go(u, "work")
				return
			var screen_ui = ResearchTree.new() if screen == "tree" else ResearchPage.new()
			FarmUI.mount(u, screen_ui)
			screen_ui.show_page(u, arg)
		"modes":u.mode_pages.menu(u)
		"prizes":u.workshop.prizes(u)
		"build":u.mode_pages.builder(u)
		"work":
			u.modes.mode = ""
			_leave_team(u)
			if not u.s.started:
				u.s.started = true
				u.save_game()
			u.workshop.show_page(u, screen, arg)
		"catalog", "ready", "results":u.workshop.show_page(u, screen, arg)
		"team":u.team.show_page(u, screen, arg)
		"flight":u._launch()
		"reset":u.menus.reset(u)
		"bonus", "challenges", "medals":u.rewards.show_page(u, screen, arg)
		"archive":u.menus.story(u, arg)
		"help":u.menus.help(u)
		_:u.profile.show_page(u, screen, arg)

func _leave_team(u) -> void:
	u.team.leave()
	u.duo = 0
	u.first = {}

func _mount_hub(u, screen: String, arg: int) -> void:
	var panel = HUB_SCREENS[screen].new()
	FarmUI.mount(u, panel)
	if screen not in ["locker", "club", "cargo", "shop"]:
		var room = BarnArt.new()
		room._polar = u.s.act == 2
		room.size = panel.size
		room.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.show_behind_parent = true
		panel.add_child(room)
	panel.setup(u, arg)

func _antialiasing(u) -> void:
	# Wygładzamy brzegi kartek bez obciążania każdej klatki lotu.
	if OS.has_feature("web"):return
	var high_res = u.video.resolution == 2160 or (u.video.resolution == 0 and u.get_window().size.x >= 3200)
	var aa = Viewport.MSAA_2X if high_res else Viewport.MSAA_4X
	if u.page == "flight" or not u.video.smooth:aa = Viewport.MSAA_DISABLED
	var viewport = u.get_viewport()
	if viewport.msaa_2d != aa:viewport.msaa_2d = aa

func shortcut(u, key: Key) -> void:
	if u.page == "saves":
		match key:
			KEY_ESCAPE:go(u, u.slots_origin)
			KEY_1, KEY_2, KEY_3:u._choose_slot(key - KEY_1)
			KEY_SPACE, KEY_ENTER:u._choose_slot(u.default_slot)
		return
	if key == KEY_ESCAPE:
		_escape(u)
	elif key in [KEY_SPACE, KEY_ENTER]:
		match u.page:
			"intro", "ending":u._story_next()
			"archive":go(u, "bonus", 10)
			"work":u.start()
			"ready", "build":go(u, "flight")
			"prizes":go(u, "results")
			"results":u.after_results()

func _escape(u) -> void:
	if u.page in HUB_SCREENS:
		if u.page == "prize":u.finish_prize()
		else:back(u)
		return
	match u.page:
		"results":u.after_results()
		"ending":
			if u.s.act == 1:u.switch_act(1)
			else:u._story_next()
		"intro":u._story_next()
		"acts", "medals", "challenges", "bonus", "player":u.leave_sheet()
		"base":go(u, "acts")
		"research":u.open_tree(u.arg_now, u.study_index)
		"archive":go(u, "bonus", 10)
		"build":go(u, "modes")
		"prizes":go(u, "results")
		"settings":go(u, u.settings_origin)
		"team":go(u, u.team_origin)
		"catalog", "expeditions", "ready", "tree", "modes":go(u, "work")
		"enchant":go(u, "catalog", u.arg_now)
		"tasks", "contracts", "bosses":go(u, "expeditions")
		"reset", "help":go(u, "settings", 1)
		"work":go(u, "settings")
