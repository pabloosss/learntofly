extends Control

## Panel Ekipa nad warsztatem. Lobby czeka na Steam, a pojedynek i LAN działają
## bez połączenia z siecią. Panel otwarty z ekranu tytułowego nie potrzebuje zapisu.
const UI = preload("res://ui/FarmUI.gd")
const Loot = preload("res://progression/Loot.gd")
const Costumes = preload("res://render/Costumes.gd")
const PilotRig = preload("res://ui/PilotRig.gd")
const Shell = preload("res://ui/Shell.gd")
const TABS = ["Lobby","Rankingi","Pojedynek","LAN"]
const SCOPES = ["Świat","Znajomi","Tydzień"]
var u
var tab := 0
var body: Panel
var scope := 0
var chosen := 0
var board: Control

func setup(game, arg: int) -> void:
	u = game
	tab = clampi(arg,0,3)
	u.duo = 0
	u.first = {}
	var rig = PilotRig.new()
	rig.position = Vector2(8,268)
	rig.scale = Vector2.ONE*.84
	add_child(rig)
	rig.setup(u)
	body = UI.panel(self,Rect2(623,104,950,634),UI.PAPER,20,6,7)
	var head = UI.panel(body,Rect2(6,6,938,76),UI.ORANGE,14,0,0)
	UI.label(u,head,"Ekipa",Rect2(20,0,150,76),46,UI.INK,"marker","left")
	var x = 176.
	for i in 4:
		var w = [128.,152.,172.,108.][i]
		var b = UI.button(u,head,Rect2(x,11,w,54),u.go.bind("team",i),TABS[i],27,UI.HONEY if i==tab else UI.PAPER)
		b.name = "Crew%d"%i
		x += w+12
	var close = UI.button(u,head,Rect2(868,11,54,54),u.toggle_team,"×",38)
	close.name = "Close"
	close.accessibility_name = "Zamknij"
	var rows = [["sub","zakładka"],["back","wróć"]]
	match tab:
		0:_lobby()
		1:_rankings()
		2:
			_duel()
			rows = [["fly","graj"]]+rows
		3:u.team.show_room(u,body)
	if tab!=1:u.shell.hints([["move","wybór"],["accept","zatwierdź"]]+rows)
	else:u.shell.hints([["move","gracz"]]+rows)

func sub_step(n: int) -> void:
	u.go("team",posmod(tab+n,4))

func fly() -> void:
	if tab==2:duel()
	elif tab==3:u.team.host_start()

func duel() -> void:
	u.team.leave()
	u.duo = 1
	u.go("ready")

static func avatar(parent, row: Dictionary, box: Rect2) -> bool:
	var tex = row.get("avatar")
	if not tex is Texture2D:return false
	var a = TextureRect.new()
	a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = box.position
	a.size = box.size
	a.texture = tex
	parent.add_child(a)
	return true

func _lobby() -> void:
	var online = u.platform.social_ready()
	var friends = u.platform.friends(u.s.act) if online else []
	var info = UI.panel(body,Rect2(22,98,906,150),UI.SAND,14,0,0)
	u.pic(info,"team",Rect2(20,14,150,122))
	UI.label(u,info,"Znajomi Steam" if online else "Steam jest offline",Rect2(194,14,690,52),37,UI.INK,"marker","left")
	UI.text_block(u,info,"Tu widzisz, kto teraz gra." if online else "Lista znajomych i lobby pojawią się tutaj po połączeniu gry ze Steam. Możecie za to od razu zagrać na jednym komputerze albo w jednej sieci.",Rect2(196,66,690,76),23,UI.TEAL,"left")
	if not friends.is_empty():
		for i in mini(4,friends.size()):
			var row = UI.panel(body,Rect2(22,262+i*70,906,62),Color("#f9e8c6"),12,0,0)
			avatar(row,friends[i],Rect2(10,6,50,50))
			UI.label(u,row,friends[i].name,Rect2(76,0,420,62),28,UI.INK,"body","left")
			UI.label(u,row,friends[i].get("status",""),Rect2(500,0,390,62),25,UI.TEAL,"body","right")
	else:
		for i in 2:
			var card = UI.button(u,body,Rect2(22+i*460,264,446,264),u.go.bind("team",2+i),"",30,UI.PAPER)
			card.name = "Offline%d"%i
			card.accessibility_name = ["Pojedynek","LAN"][i]
			if i==0:card.set_meta("nav_start",true)
			u.pic(card,["photo","plane"][i],Rect2(133,14,180,126))
			UI.label(u,card,["Pojedynek","Wspólny lot"][i],Rect2(12,142,422,54),39,UI.INK,"marker")
			UI.label(u,card,["Na zmianę, jeden komputer","Dwa komputery w jednej sieci LAN"][i],Rect2(12,196,422,42),24,UI.TEAL)
	UI.label(u,body,"Kampania działa cały czas bez połączenia z internetem.",Rect2(22,556,906,44),24,UI.GREY)

func _duel() -> void:
	u.pic(body,"photo",Rect2(100,112,260,196)).rotation_degrees = -4
	u.pic(body,"running",Rect2(590,112,260,196)).rotation_degrees = 4
	UI.label(u,body,"VS",Rect2(380,140,190,130),88,UI.RED,"marker")
	UI.label(u,body,"Dwa loty na zmianę",Rect2(30,324,890,62),46,UI.INK,"marker")
	UI.text_block(u,body,"Lecicie tym samym sprzętem na jednym komputerze. Wygrywa dłuższy dystans. Relikty i punkty pilota nie działają, a wynik nie zmienia kampanii.",Rect2(110,392,730,112),27,UI.TEAL,"center")
	UI.label(u,body,"Sprzęt:  "+"  •  ".join(range(3).map(func(i):return u.gear(i).name)),Rect2(30,520,890,50),25,UI.GREY)
	var go = Shell.arrow(u,self,"GRAMY!","Zaczyna gracz 1",duel)
	go.set_meta("nav_start",true)

func _rankings() -> void:
	var online = u.platform.ready_for("leaderboards")
	for i in 3:UI.button(u,body,Rect2(22+i*206,96,196,54),_scope.bind(i),SCOPES[i],26).name = "Scope%d"%i
	UI.label(u,body,"Akt II" if u.s.act==2 else "Akt I",Rect2(690,96,238,54),30,UI.TEAL,"marker","right")
	board = Control.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.size = body.size
	body.add_child(board)
	_scope(0 if online else 1)

func _scope(i: int) -> void:
	scope = i
	chosen = 0
	for k in 3:UI.select(body.get_node("Scope%d"%k),k==i)
	_paint_board()

func _own() -> Dictionary:
	var s = u.s
	var act = str(int(s.act))
	var week = s.closet.records.get("week"+act,{})
	if int(week.get("week",-1))!=Loot.week():week = {}
	var mine = week.duplicate() if scope==2 else s.closet.records.get(act,{}).duplicate()
	mine.name = "Twój tydzień" if scope==2 else "Twój rekord"
	mine.status = "Zapisany na tym komputerze"
	if scope==2:mine.distance = week.get("distance",0)
	else:mine.merge({"distance":s.best[0],"altitude":s.best[1],"speed":s.best[3]},true)
	mine.days = s.day
	mine.bosses = s.cleared+s.get("south",0)+int(s.kills[0]+s.kills[1]+s.kills[2])
	mine.skin = s.closet.wear
	return mine

func _metric(r: Dictionary, key: String, unit := "") -> String:
	return u.num(r[key])+unit if r.get(key)!=null else "—"

func _paint_board() -> void:
	for child in board.get_children():
		board.remove_child(child)
		child.queue_free()
	var rows = u.platform.ranking(scope+1,u.s.act)
	if rows.is_empty():
		UI.panel(board,Rect2(22,164,500,448),UI.SAND,14,0,0)
		u.pic(board,"cup",Rect2(192,190,160,140))
		UI.label(u,board,"Brak wyników" if u.platform.ready_for("leaderboards") else "Steam jest offline",Rect2(32,338,480,56),38,UI.INK,"marker")
		UI.text_block(u,board,"Tabele innych graczy pobierzemy po połączeniu ze Steam. Twoje rekordy zapisują się zawsze.",Rect2(52,400,440,110),24,UI.TEAL,"center")
		UI.button(u,board,Rect2(122,530,300,62),u.go.bind("stats"),"Moje statystyki",27).visible = not u.shell.guest
	else:
		var start = floori(chosen/6.)*6
		for i in range(start,mini(start+6,rows.size())):
			var b = UI.button(u,board,Rect2(22,164+(i-start)*66,500,60),_pick.bind(i),"",24,UI.HONEY if i==chosen else UI.PAPER)
			b.name = "Row%d"%i
			UI.label(u,b,str(i+1),Rect2(6,0,50,56),25)
			avatar(b,rows[i],Rect2(58,7,44,44))
			UI.label(u,b,rows[i].name,Rect2(112,0,220,56),26,UI.INK,"body","left")
			UI.label(u,b,_metric(rows[i],"distance"," m"),Rect2(336,0,150,56),25,UI.TEAL,"body","right")
		if start>0:UI.button(u,board,Rect2(22,566,150,48),_pick.bind(start-6),"Wstecz",24)
		if start+6<rows.size():UI.button(u,board,Rect2(372,566,150,48),_pick.bind(start+6),"Dalej",24)
	var r = _own() if rows.is_empty() else rows[chosen]
	var card = UI.panel(board,Rect2(540,164,388,448),UI.SAND,14,0,0)
	var shift = 74 if avatar(card,r,Rect2(16,14,58,58)) else 0
	UI.label(u,card,r.name,Rect2(18+shift,8,352-shift,46),32,UI.INK,"marker","left")
	UI.label(u,card,(r.get("status","")+"  "+r.get("activity","")).strip_edges(),Rect2(18+shift,50,352-shift,32),20,UI.TEAL,"body","left")
	if r.has("skin"):Costumes.preview(u,card,Rect2(16,92,130,150),r.skin)
	var names = ["Dystans","Wysokość","Prędkość","Loty","Pokonane cele"]
	var keys = ["distance","altitude","speed","days","bosses"]
	for i in 5:
		var y = 92+i*44
		UI.label(u,card,names[i],Rect2(154,y,120,40),21,UI.GREY,"body","left")
		UI.label(u,card,_metric(r,keys[i],[" m"," m"," km/h","",""][i]),Rect2(258,y,116,40),24,UI.TEAL,"body","right")
	UI.label(u,card,"Zestaw z rekordowego lotu",Rect2(16,318,356,34),23,UI.INK)
	var gear = r.get("gear",[])
	if gear.is_empty():UI.label(u,card,"Brak danych",Rect2(16,354,356,34),22,UI.GREY)
	for i in mini(4,gear.size()):UI.label(u,card,str(gear[i]),Rect2(12+(i%2)*184,354+floori(i/2.)*40,180,36),20,UI.TEAL)

func _pick(i: int) -> void:
	chosen = i
	_paint_board()
