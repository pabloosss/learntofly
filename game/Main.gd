extends "res://Desk.gd"

const Data = preload("res://Data.gd")
const Sim = preload("res://Sim.gd")
const FlightView = preload("res://FlightView.gd")
const SAVE = "user://kurczak-v1.sav"
const KEYS = ["distance","altitude","duration","speed"]
const BADGES = [
	["Próba generalna","Ukończ pierwszy lot",5],
	["Żegnaj, stodoło","Przeleć 100 m",5],
	["Szybki drób","Rozpędź się do 150 km/h",10],
	["Ponad dachami","Wznieś się na 35 m",10],
	["Długi weekend","Utrzymaj lot przez 30 s",15],
	["Do portu!","Doleć do 1 000 m",20],
	["Nie ma fal","Przekrocz 2 200 m",25],
	["Z lotu ptaka","Wznieś się na 100 m",25],
	["Nie zatrzymasz mnie","Pokonaj Faraona Piachu",40],
	["Bilet w jedną stronę","Dotrzyj do oazy",50],
	["Łowca serc","Wygraj z polarnym bossem",50],
	["Zimny rekord","Pokonaj 10 000 m w Akcie II",75],
	["Kogut w kosmosie","Wznieś się na %s m" % Data.SPACE_HEIGHT,50]]
const BONUSES = [
	["Smar do kół","Prędkość startu i limit skrzydeł +5%","speed",0.05,15,"board"],
	["Kieszonkowy bak","Zapas paliwa +15%","fuel",0.15,30,"soda"],
	["Druga para piór","Czas szybowania +8%","lift",0.08,50,"kite"],
	["Stalowy dziób","Siła uderzenia +10%","power",0.10,75,"spring"],
	["Złota grzęda","Zarobki za parametry lotu +20%","pay",0.20,100,"star"]]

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
var queued_press=false
var queued_kick=false
var queued_level=false
var quick_turn=0
var pointer_flight=false
var air_noise
var saving=true
var load_issue=false
var engine_noise=0.0

func initial():
	return {"version":1,"act":1,"day":1,"cash":0,"xp":0,"bp":0,"cleared":0,"record":0.0,
		"polar":0.0,"best":[0,0,0,0],"levels":[0,0,0],"gear":[0,0,0,0],"bonus":[],"badges":[],
		"owned":["plank","napkin","none_boost","none_load"],"voyages":0,"motion":true,"audio":true,
		"skip":false,"assist":true,"started":false,"finished":false,"epilogue":false}

func _ready():
	team.name="Team"
	get_tree().root.add_child.call_deferred(team)
	saving=not ("--test-profile" in OS.get_cmdline_user_args())
	s=initial()
	if saving:
		load_game()
	meta.setup(self)
	go("ending" if s.epilogue else ("work" if s.started else "intro"))
	if load_issue:
		note("Nie udało się odczytać głównego zapisu. Sprawdź kopię w folderze gry.")

func _exit_tree():
	if is_instance_valid(team):
		team.leave()
		team.queue_free()

func _valid(v):
	if typeof(v)!=TYPE_DICTIONARY or v.get("version")!=1: return false
	for key in ["act","day","cash","xp","cleared","bp"]:
		if typeof(v.get(key))!=TYPE_INT or v[key]<0: return false
	if not v.act in [1,2] or v.cleared>7:return false
	for key in ["gear","levels","best","owned","badges","bonus"]:
		if typeof(v.get(key))!=TYPE_ARRAY:return false
	if v.gear.size()!=4 or v.levels.size()!=3 or v.best.size()!=4:return false
	for i in range(4):
		if not typeof(v.gear[i])==TYPE_INT or v.gear[i]<0 or v.gear[i]>=kit[i].size():return false
	for i in v.levels:
		if typeof(i)!=TYPE_INT or i<0 or i>10:return false
	for key in ["stats","skins","jobs","relics","kills"]:
		if typeof(v.get(key,[]))!=TYPE_ARRAY:return false
	for key in ["ench","calendar"]:
		if typeof(v.get(key,{}))!=TYPE_DICTIONARY:return false
	return true

func load_game():
	for file in [SAVE,SAVE+".bak"]:
		if not FileAccess.file_exists(file): continue
		var h=FileAccess.open(file,FileAccess.READ)
		if h and h.get_length()>4 and h.get_length()<4000000:
			var v=h.get_var(false)
			h.close()
			if _valid(v):
				s.merge(v,true)
				return
		load_issue=true
	if load_issue:
		saving=false

func save_game():
	if not saving: return
	var out=FileAccess.open(SAVE+".tmp",FileAccess.WRITE)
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
	var name=SAVE.get_file()
	if dir.file_exists(name):
		if load_issue:
			dir.rename(name,name+".invalid")
		else:
			if dir.file_exists(name+".bak"):dir.remove(name+".bak")
			if dir.rename(name,name+".bak")!=OK:
				note("Nie można wykonać kopii zapisu.")
				return
	load_issue=false
	if dir.rename(name+".tmp",name)!=OK:
		note("Błąd zapisu. Poprzedni stan pozostał w kopii.")

func level():
	return 1+floori(sqrt(s.xp/75.0))

func target():
	if duo:return {}
	if s.act==2:return meta.boss(self)
	return foes[s.cleared] if s.cleared<foes.size() else {}

func goal():
	return Data.OASIS if s.act==1 else 5000000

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
	if duo:
		duo=1
		first={}
	start()

func after_results():
	go("ending" if s.epilogue else "work")

func _clear():
	if is_instance_valid(air_noise):
		air_noise.stop()
		air_noise.queue_free()
		air_noise=null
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
	arg_now=arg
	queue_redraw()
	match page:
		"intro","ending": _story()
		"work":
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
		"bonus":_bonus()
		"challenges":_challenges()
		"help":_help()
		_:meta.show_page(self,page,arg)

func _story():
	var end=page=="ending"
	var polar=end and s.finished
	var p=paper(Rect2(77,131,525,494),-6.0,"photo","tape")
	pic(p,"running" if not end else ("polar" if polar else "oasis"),Rect2(17,18,491,351))
	txt(p,"Jesień na farmie" if not end else ("Biegun południowy" if polar else "Pozdrowienia z oazy!"),Rect2(12,377,500,91),54,"hand",BLUE,"center")
	var q=paper(Rect2(566,74,625,652),3.0,"plain","pin")
	txt(q,"Akt I     •     Na południe" if not end else ("Finał     •     Biegun" if polar else "Akt II     •     Antarktyda"),Rect2(30,34,565,55),35,"thin",TEAL,"center")
	var title="Jeszcze dolecę!" if not end else ("Koniec mapy!" if polar else "No i kto się śmieje?")
	txt(q,title,Rect2(16,87,593,104),73 if not end else 61,"marker",BLUE,"center")
	var copy="Bociany odleciały do ciepłych krajów. Kiedy zobaczyły mój pierwszy start, ze śmiechu pogubiły pióra.\n\nMam deskę, trzy gwoździe i całą jesień. Zbuduję maszynę i dogonię je w oazie!"
	if end:
		copy="Bocianom opadły dzioby. Jeden nawet spadł z leżaka. Na mapie zabrakło mi tylko jednego miejsca…\n\nZabieram sprzęt na plażę. Od teraz w Ekspedycjach czekają zadania, kontrakty i bossowie."
	if polar:
		copy="Docieram do Antarktydy. Ze śniegu wystaje tabliczka. „Tu kończy się mapa”.\n\nWbijam obok własną. „Kurczaki potrafią latać”. Teraz kolej na rekordy!"
	txt(q,copy,Rect2(51,195,523,267),29,"body",INK)
	pic(q,"route",Rect2(43,459,542,89))
	btn(q,"Do warsztatu!" if not end else ("Wracam na plażę" if polar else "Na Antarktydę!"),Rect2(115,538,401,87),_story_next,48,"go")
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
		txt(p,"Usunąć postępy?",Rect2(45,180,840,96),57,"hand",RED,"center")
		txt(p,"Oba akty, sprzęt i cały lokalny ekwipunek wrócą do stanu początkowego.",Rect2(126,292,680,103),32,"body",INK,"center")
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
	txt(p,"Zapis po każdym locie i zakupie.",Rect2(64,583,510,66),31,"thin",BLUE)
	if not OS.has_feature("web"):
		btn(p,"Zakończ grę",Rect2(526,587,328,62),_quit_game,36,"box")

func _quit_game():
	save_game()
	get_tree().quit()

func _help():
	var p=_card("Szkoła latania")
	var lines=[
		["Cel","Rozbij po kolei siedem przeszkód i doleć do oazy. Pokonane cele znikają na stałe."],
		["A / D    S","A podnosi dziób, D opuszcza. Wystarczy lekki ruch. Puść, by utrzymać kąt. S go wyrównuje. Działają też strzałki."],
		["Mysz","Przytrzymaj lewy przycisk i wskaż kierunek przed dziobem. Puść, by utrzymać kąt. Prawy przycisk wyrównuje."],
		["Spacja","Dopalacz dozowany przytrzymaj, ciągły odpal raz. Przy impulsowym naciskaj osobno dla każdego ładunku."],
		["E","W aktywnych pojazdach wciśnij na końcu rampy, gdy pojawi się zielone pole."],
		["Siła","Obok portretu sprawdź siłę i wysokość. Zielony pierścień oznacza, że oba warunki trafienia są spełnione."],
		["Esc","Pauza w locie solo. W LAN czas płynie dalej. F wysyła partnerowi porcję paliwa."]]
	for i in range(lines.size()):
		var y=111+i*78
		txt(p,lines[i][0],Rect2(51,y,167,76),33,"hand",RED)
		txt(p,lines[i][1],Rect2(237,y,649,76),24,"body",INK)

func _award(r):
	var flags=[true,r.distance>=100,r.speed>=150,r.altitude>=35,r.duration>=30,r.distance>=1000,
		r.distance>=2200,r.altitude>=100,s.cleared>=7,s.act==1 and r.won,r.boss,s.act==2 and r.distance>=10000,
		r.altitude>=Data.SPACE_HEIGHT]
	for i in range(flags.size()):
		if flags[i] and not i in s.badges:
			r.bp+=BADGES[i][2]
			s.badges.append(i)

func _challenges():
	var p=_card("Wyzwania")
	for i in range(BADGES.size()):
		var x=44+436*(i/7)
		var y=111+68*(i%7)
		var done=i in s.badges
		var entry=BADGES[i]
		pic(p,"check" if done else "cup",Rect2(x,y+15,39,39)).modulate=Color.WHITE if done else Color("#ffffff60")
		txt(p,entry[0],Rect2(x+52,y,317,36),30,"hand",TEAL if done else INK)
		txt(p,entry[1],Rect2(x+52,y+34,330,33),22)
		txt(p,"+%d"%entry[2],Rect2(x+344,y,65,41),28,"hand",BLUE,"right")
	txt(p,"Punkty bonusowe przyznaję od razu. Masz %d PB."%s.bp,Rect2(51,598,552,65),27,"body",TEAL)
	btn(p,"Sklep bonusowy",Rect2(609,598,279,62),go.bind("bonus"),36,"go")

func _buy(i):
	var e=BONUSES[i]
	if i in s.bonus:return
	if s.bp<e[4]:
		note("Brakuje %d PB. Sprawdź wyzwania."%(e[4]-s.bp))
		return
	s.bonus.append(i)
	s.bp-=e[4]
	save_game()
	go("bonus")
	sound("buy")

func _bonus():
	var p=_card("Sklep bonusowy")
	txt(p,"%d PB"%s.bp,Rect2(550,31,189,72),44,"marker",TEAL,"right")
	for i in range(BONUSES.size()):
		var e=BONUSES[i]
		var y=131+i*95
		pic(p,e[5],Rect2(53,y,94,83))
		txt(p,e[0],Rect2(173,y,437,43),35,"hand",BLUE)
		txt(p,e[1],Rect2(173,y+42,480,43),25)
		btn(p,"Kupiono" if i in s.bonus else "%d PB"%e[4],Rect2(662,y+8,205,64),_buy.bind(i),36,"active" if i in s.bonus else "buy")
	btn(p,"Wyzwania",Rect2(54,605,240,56),go.bind("challenges"),35,"box")
	txt(p,"Premie działają na stałe poza pojedynkiem.",Rect2(335,596,533,68),30,"thin",TEAL,"right")

func _launch():
	var mods=meta.effects(self)
	if not duo:
		for idx in s.bonus:
			var b=BONUSES[idx]
			mods[b[2]]+=b[3]
	sim=Sim.new(s,mods,meta.boss(self),duo!=0)
	sim.f.lan=team.online()
	view=FlightView.new()
	view.f=sim.f
	view.size=Vector2(1280,800)
	add_child(view)
	queued_press=false
	queued_kick=false
	queued_level=false
	quick_turn=0
	pointer_flight=false
	engine_noise=0.0
	if s.audio:
		air_noise=wind_player()
	btn(self,"Esc",Rect2(1176,15,85,49),_pause,29,"tab")
	team.flight_ui(self)
	sound("start")

func _pause():
	if page!="flight" or sim.f.over:return
	pointer_flight=false
	queued_level=false
	quick_turn=0
	if is_instance_valid(air_noise) and not team.online():
		air_noise.stream_paused=not is_instance_valid(pause_layer)
	if is_instance_valid(pause_layer):
		pause_layer.queue_free()
		pause_layer=null
		return
	var p=paper(Rect2(375,219,530,362),-2.2,"plain","pin")
	pause_layer=p
	txt(p,"Lot trwa • LAN" if team.online() else "Pauza",Rect2(19,31,490,85),55,"hand",BLUE,"center")
	btn(p,"Leć dalej",Rect2(91,127,344,79),_pause,44,"go")
	btn(p,"Przerwij lot",Rect2(91,231,344,65),go.bind("work"),36,"warn")

func _input(ev):
	if page!="flight" or is_instance_valid(pause_layer) or sim.f.over:return
	if ev is InputEventMouseButton:
		if ev.button_index==MOUSE_BUTTON_LEFT:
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
	var boost=Input.is_key_pressed(KEY_SPACE)
	var step_before=sim.hits
	var was_over=sim.f.over
	var ramp=sim.f.ramp
	var steer=float(up)-float(down)
	if not up and not down and quick_turn!=0:
		steer=quick_turn*1.0
	var level_now=queued_level or Input.is_key_pressed(KEY_S)
	sim.mouse_pitch=null
	if pointer_flight and not level_now and ramp>=1.0 and not sim.sliding:
		var offset=get_local_mouse_position()-view.actor
		sim.mouse_pitch=clampf(atan2(-offset.y,maxf(170.0,offset.x)),sim.min_pitch,sim.max_pitch)
		if absf(sim.mouse_pitch)<deg_to_rad(1.0):sim.mouse_pitch=0.0
	sim.f.pointer=sim.mouse_pitch
	var old_skip=sim.skip_count
	var was_soft=sim.f.soft
	sim.step(dt,steer,boost or queued_press,queued_press,queued_kick,level_now)
	queued_level=false
	quick_turn=0
	if sim.skip_count>old_skip:sound("water")
	if sim.f.soft and not was_soft:sound("land")
	if is_instance_valid(air_noise):
		var airspeed=Vector2(sim.f.vx,sim.f.vy).length()
		var gust=clampf((airspeed-5.0)/64.0,0.0,1.0)
		var db=-54.0 if sim.f.over or sim.sliding else lerpf(-31.0,-13.0,sqrt(gust))
		air_noise.volume_db = lerpf(air_noise.volume_db,db,1.0-exp(-dt*5.0))
		air_noise.pitch_scale = 0.81 + 0.67*gust
	if ramp>=1.0:queued_press=false
	queued_kick=false
	if ramp<1.0 and sim.f.ramp>=1.0:sound("start")
	if sim.hits>step_before:sound("smack")
	if sim.f.over and not was_over and not sim.f.soft:sound("win" if sim.finish or sim.defeated else "smack")
	engine_noise-=dt
	if sim.f.boost and engine_noise<=0:
		sound("engine")
		engine_noise=0.23
	team.tick(self,sim.f,dt)
	view.queue_redraw()
	if sim.f.over and sim.f.crash>=0.95:
		_land()

func _land():
	var r=sim.results()
	r.day=s.day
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
	var prev_level=level()
	var had_boss=not meta.boss(self).is_empty()
	if s.act==1:
		s.record=maxf(s.record,r.distance)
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
		r.message="Kup dłuższą rampę. Po wybiciu krótko stuknij A. Spróbuj utrzymać około 5°." if s.day==2 and s.cash>=25 else "Ustaw niewielki kąt, puść klawisz i szybuj. Dopalacz przedłuży lot."
		if s.act==2:
			r.message="Udane wyprawy   %s    •    Zasięg mapy   ×%.1f"%[num(s.voyages),1.0+s.voyages*0.1]
	save_game()
	go("results")
	if extra.strip_edges()!="":note(extra.strip_edges())

func _unhandled_key_input(ev):
	if not ev is InputEventKey or not ev.pressed or ev.echo:return
	match ev.keycode:
		KEY_ESCAPE:
			match page:
				"flight":_pause()
				"results":after_results()
				"ending","intro":_story_next()
				"player","bonus","settings","catalog","challenges","expeditions","team","ready":go("work")
				"relics":go("player")
				"enchant":go("catalog",arg_now)
				"tasks","contracts","bosses":go("expeditions")
				"reset","help","work":go("settings")
		KEY_SPACE,KEY_ENTER:
			match page:
				"intro","ending":_story_next()
				"work":start()
				"ready":go("flight")
				"results":after_results()
				"flight":
					if not is_instance_valid(pause_layer) and ev.keycode==KEY_SPACE:queued_press=true
		KEY_E:
			if page=="flight" and not is_instance_valid(pause_layer):queued_kick=true
		KEY_F11:
			if not OS.has_feature("web"):
				var window=get_window()
				window.mode=Window.MODE_WINDOWED if window.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
