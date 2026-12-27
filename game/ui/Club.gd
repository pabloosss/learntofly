extends Control

const UI=preload("res://ui/FarmUI.gd")
const Outfit=preload("res://render/Costumes.gd")
const Loot=preload("res://progression/Loot.gd")
const FIELD=preload("res://ui/farm/Field.svg")
const GREEN=Color("#10665f")
const TABS=["Znajomi","Świat","Znajomi • wyniki","Tydzień","Statystyki"]
var game
var tab:int
var rows:Array
var selected=0
var board:Control

static func avatar(parent,row,box:Rect2):
	var tex=row.get("avatar")
	if not tex is Texture2D:return
	var a=TextureRect.new()
	a.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	a.mouse_filter=Control.MOUSE_FILTER_IGNORE
	a.position=box.position
	a.size=box.size
	a.texture=tex
	parent.add_child(a)

func _draw():
	draw_texture_rect(FIELD,Rect2(0,0,1600,900),false)
	draw_rect(Rect2(0,0,1600,900),Color("#30183872"))

func setup(u,section:int):
	game=u
	UI.panel(self,Rect2(43,38,1514,816),Color("#ad582f"),28,8,7)
	UI.panel(self,Rect2(54,50,1492,792),Color("#edab62"),23,3,0)
	UI.button(u,self,Rect2(83,73,170,72),u.hub_back,"Wróć",34,UI.HONEY)
	UI.label(u,self,"Znajomi i rankingi",Rect2(305,62,983,96),62,UI.INK,"marker")
	UI.label(u,self,"Akt II" if u.s.act==2 else "Akt I",Rect2(1315,71,200,76),40,GREEN,"marker")
	_show(section)

func _show(section):
	var u=game
	tab=section
	rows=[]
	if tab!=4:
		rows=u.platform.friends(u.s.act) if tab==0 else u.platform.ranking(tab,u.s.act)
	_choose(0)

func _choose(index):
	var u=game
	selected=index
	if is_instance_valid(board):
		remove_child(board)
		board.queue_free()
	board=Control.new()
	board.size=size
	board.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(board)
	for i in 5:
		UI.button(u,board,Rect2(83+i*289,169,276,66),_show.bind(i),TABS[i],32,GREEN if tab==i else UI.PAPER,UI.LIGHT if tab==i else UI.INK)
	var left=UI.panel(board,Rect2(83,263,812,548))
	var s=u.s
	var act=str(int(s.act))
	var records=s.closet.records
	var week=records.get("week"+act,{})
	if int(week.get("week",-1))!=Loot.week():week={}
	if tab==4:
		UI.label(u,left,"Dziennik obu aktów",Rect2(33,22,742,68),48,GREEN,"marker")
		var j=s.journey
		var summary=[["Dystans łącznie",u.num(j.metres)+" m"],["Dni kampanii",u.num(j.days)],
			["Pokonane cele",u.num(j.kills)],["Osiągnięcia",str(s.badges.size())+" / 50"],
			["Obroty o 360°",u.num(j.get("turns",0))],["Otwarte skrzynki",u.num(s.opened)],
			["Rekord tygodnia w tym akcie",u.num(week.get("distance",0))+" m"]]
		for i in summary.size():
			_line(left,30,95+i*60,750,summary[i][0],summary[i][1])
	elif rows.is_empty():
		var online=u.platform.social_ready() if tab==0 else u.platform.ready_for("leaderboards")
		u.pic(left,"cup",Rect2(316,34,180,156))
		UI.label(u,left,"Brak wyników" if online else "Steam offline",Rect2(36,198,740,78),51,GREEN,"marker")
		UI.label(u,left,"Ta lista jest jeszcze pusta." if online else "Lista znajomych i rankingi wymagają połączenia ze Steam.",Rect2(30,273,752,62),31)
		UI.label(u,left,"Twoje wyniki są dostępne lokalnie.",Rect2(33,338,744,52),29)
		UI.button(u,left,Rect2(221,423,370,76),_show.bind(4),"Statystyki",38,UI.HONEY)
	else:
		var start=floori(index/5.0)*5
		for i in range(start,mini(start+5,rows.size())):
			var r=rows[i]
			var b=UI.button(u,left,Rect2(22,18+(i-start)*88,768,78),_choose.bind(i),"",24,UI.HONEY if index==i else Color("#fffcdf"))
			UI.label(u,b,str(i+1),Rect2(5,5,61,67),27)
			avatar(b,r,Rect2(70,10,57,57))
			UI.label(u,b,r.name,Rect2(142,0,346,75),32,UI.INK,"body","left")
			UI.label(u,b,r.get("status","") if tab==0 else _metric(r,"distance"," m"),Rect2(494,0,250,75),30,GREEN,"body","right")
		if start>0:UI.button(u,left,Rect2(30,467,160,56),_choose.bind(start-5),"Wstecz",27)
		if start+5<rows.size():UI.button(u,left,Rect2(622,467,160,56),_choose.bind(start+5),"Dalej",27)
		UI.label(u,left,"%d / %d"%[index+1,rows.size()],Rect2(217,463,380,62),28)
	var mine=records.get(act,{}).duplicate() if tab!=3 else week.duplicate()
	mine.name="Twój rekord" if tab!=3 else "Twój tydzień"
	mine.status="Zapis lokalny"
	mine.merge({"days":s.day,"bosses":s.cleared+int(s.kills[0]+s.kills[1]+s.kills[2]),"distance":s.best[0] if tab!=3 else 0,"altitude":s.best[1] if tab!=3 else null,
		"speed":s.best[3] if tab!=3 else null,"skin":s.closet.wear})
	if tab!=3:
		mine.altitude=s.best[1]
		mine.speed=s.best[3]
		mine.days=s.day
		mine.bosses=s.cleared+int(s.kills[0]+s.kills[1]+s.kills[2])
	_card(mine if rows.is_empty() else rows[index])

func _metric(r,k,unit=""):
	return game.num(r[k])+unit if r.get(k)!=null else "—"

func _line(p,x,y,w,label,value):
	var line=UI.panel(p,Rect2(x,y,w,52),Color("#edd5a8"),10,0,0)
	UI.label(game,line,label,Rect2(12,0,w*.59,52),28,UI.INK,"body","left")
	UI.label(game,line,value,Rect2(w*.62,0,w*.38-13,52),29,GREEN,"body","right")

func _card(r):
	var u=game
	var p=UI.panel(board,Rect2(921,263,594,548))
	avatar(p,r,Rect2(24,22,67,67))
	UI.label(u,p,r.name,Rect2(99,10,470,59),40,UI.INK,"marker","left")
	UI.label(u,p,(r.get("status","")+"   "+r.get("activity","")).strip_edges(),Rect2(99,65,473,42),26,GREEN,"body","left")
	if r.has("skin"):Outfit.preview(u,p,Rect2(18,134,208,222),r.skin)
	else:u.pic(p,"cup",Rect2(46,156,147,160))
	var desc=["Dystans","Wysokość","Prędkość","Dni","Bossowie"]
	var fields=["distance","altitude","speed","days","bosses"]
	for i in 5:
		_line(p,227,117+57*i,343,desc[i],_metric(r,fields[i],[" m"," m"," km/h","",""][i]))
	UI.label(u,p,"Sprzęt z rekordowego lotu",Rect2(15,406,564,48),31,GREEN)
	var gear=r.get("gear",[])
	if gear.is_empty():UI.label(u,p,"Brak danych o zestawie",Rect2(20,461,554,59),26)
	for i in mini(4,gear.size()):
		UI.label(u,p,str(gear[i]),Rect2(23+(i%2)*276,454+floori(i*.5)*35,271,35),25)
