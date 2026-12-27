extends "res://ui/TripPage.gd"

## Zadania. W Akcie II pierwszy widok to dzień i kontrakt, drugi to wyzwania
## z nagrodą, wspólne dla całej kariery.
const Progression = preload("res://progression/Progression.gd")
const Enemies = preload("res://enemies/Enemies.gd")
const Meta = preload("res://progression/Expeditions.gd")
const VERBS = {"distance":"Przeleć %s m", "altitude":"Wzbij się na %s m", "speed":"Rozpędź się do %s km/h", "time":"Leć przez %s s",
	"cleared":"Pokonaj przeciwników: %s", "combo":"Seria  ×%s w jednym locie", "skips":"Odbicia od wody: %s", "backwards":"Przeleć %s m w lewo", "depth":"Zanurkuj na %s m"}
var info: Control
var chips := {}
var _picked := -1

# Najbliższe ukończenia wyzwania. Po jednym z każdego rodzaju.
static func nearest(u, count: int) -> Array:
	var out = []
	var id = 0
	for t in Progression.TRIALS:
		var open = true
		for goal in t[3]:
			if open and id not in u.s.trials:
				open = false
				var value = minf(float(u.s.journey.get(t[1],0)),goal)
				out.append({"id":id,"title":VERBS[t[1]]%u.num(goal),"goal":goal,"value":floorf(value),"ratio":value/goal})
			id += 1
	out.sort_custom(func(a,b):return a.ratio>b.ratio if a.ratio!=b.ratio else a.id<b.id)
	return out.slice(0,count)

func setup(game, arg: int) -> void:
	top(game,1)
	var daily = u.s.act==2 and arg==0
	if u.s.act==2:
		for i in 2:
			var b = UI.button(u,self,Rect2(988+296*i,104,282,54),u.go.bind("tasks",i),["Na dziś i kontrakty","Wyzwania"][i],27,UI.HONEY if i==arg else UI.PAPER)
			b.name = "Kind%d"%i
	if daily:
		u.meta.refresh_day(u.s)
		_today()
		_jobs()
		u.shell.hints([["move","kontrakt"],["accept","przyjmij / wstrzymaj"],["sub","widok"],["back","warsztat"],["fly","leć"]])
	else:
		_board()
		u.shell.hints([["move","wyzwanie"],["sub","widok"],["back","warsztat"],["fly","leć"]])

func _today() -> void:
	var p = UI.panel(self,Rect2(28,178,560,660),UI.PAPER,18,5,5)
	heading(p,"Na dziś",Vector2(22,10))
	UI.label(u,p,"%d / 3"%u.meta.completed(u.s),Rect2(400,10,136,46),32,UI.TEAL,"marker","right")
	UI.label(u,p,"Wszystkie działają od razu. Nowe o północy UTC.",Rect2(22,54,516,32),21,UI.GREY,"body","left")
	for i in 3:
		var d: Dictionary = Meta.DAYS[u.meta.daily_id(u.s,i)]
		var n: int = u.s.calendar.progress[i]
		var done = n>=d.goal
		var row = UI.panel(p,Rect2(16,94+184*i,528,174),Color("#c9f3dd") if done else UI.SAND,14,0,0)
		UI.label(u,row,d.name,Rect2(16,8,320,40),29,UI.INK,"body","left")
		UI.label(u,row,("Wypłacono " if done else "+")+u.money(d.cash),Rect2(328,8,184,40),25,UI.TEAL,"body","right")
		UI.text_block(u,row,d.text,Rect2(18,48,492,58),23,UI.INK,"left")
		UI.meter(row,Rect2(18,116,330,22),float(n)/d.goal)
		UI.label(u,row,"%s / %s%s"%[u.num(n),u.num(d.goal),d.unit],Rect2(354,108,158,38),23,UI.TEAL,"body","right")

func _jobs() -> void:
	var p = UI.panel(self,Rect2(606,178,560,660),UI.PAPER,18,5,5)
	heading(p,"Kontrakty",Vector2(22,10))
	UI.label(u,p,"Jeden naraz. Zmiana zachowuje postęp pozostałych.",Rect2(22,54,516,32),21,UI.GREY,"body","left")
	for i in Meta.JOBS.size():
		var job: Dictionary = Meta.JOBS[i]
		var on = u.s.contract==i
		var row = UI.panel(p,Rect2(16,94+184*i,528,174),Color("#ffe58b") if on else UI.SAND,14,4 if on else 0,0)
		UI.label(u,row,job.name,Rect2(16,8,330,40),29,UI.INK,"body","left")
		UI.label(u,row,"+"+u.money(job.cash),Rect2(340,8,172,40),25,UI.TEAL,"body","right")
		UI.text_block(u,row,job.text,Rect2(18,48,492,58),23,UI.INK,"left")
		UI.meter(row,Rect2(18,124,190,22),float(u.s.jobs[i])/job.goal)
		UI.label(u,row,"%d / %d"%[u.s.jobs[i],job.goal],Rect2(214,116,90,38),24,UI.TEAL)
		var b = UI.button(u,row,Rect2(326,108,184,54),u.meta.toggle_selection.bind(u,"contract",i,"tasks"),"Wstrzymaj" if on else "Przyjmij",27,UI.LIGHT if on else UI.BUY)
		b.name = "Job%d"%i
	var side = UI.panel(self,Rect2(1184,178,391,300),UI.PAPER,18,5,5)
	heading(side,"Najbliższy lot",Vector2(22,10),340)
	var foe = "Bez polowania" if u.s.boss_id<0 else Enemies.BOSSES[u.s.boss_id].name
	var job = "Brak kontraktu" if u.s.contract<0 else Meta.JOBS[u.s.contract].name
	for row in [[66,"Zadania dnia",str(u.meta.completed(u.s))+" / 3"],[142,"Kontrakt",job],[218,"Polowanie",foe]]:
		UI.label(u,side,row[1],Rect2(22,row[0],344,32),23,UI.TEAL,"body","left")
		UI.label(u,side,row[2],Rect2(22,row[0]+27,344,40),28,UI.INK,"body","left")

func _board() -> void:
	var p = UI.panel(self,Rect2(28,178,1138,660),UI.PAPER,18,5,5)
	var side = UI.panel(self,Rect2(1184,178,391,562),UI.PAPER,18,5,5)
	info = Control.new()
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.add_child(info)
	heading(p,"Wyzwania",Vector2(22,8))
	UI.label(u,p,"%d / 35"%u.s.trials.size(),Rect2(960,8,154,44),33,UI.TEAL,"marker","right")
	UI.label(u,p,"Każde daje jednorazową premię po locie.",Rect2(300,10,560,40),24,UI.GREY)
	var id = 0
	var first = -1
	for row in Progression.TRIALS.size():
		var t = Progression.TRIALS[row]
		var y = 60+row*65
		if row%2==0:UI.panel(p,Rect2(12,y-3,1114,65),UI.SAND,12,0,0)
		u.pic(p,t[6],Rect2(20,y+4,52,50))
		UI.label(u,p,t[0],Rect2(82,y,160,58),27,UI.INK,"body","left")
		for k in t[3].size():
			var done = id in u.s.trials
			var goal = t[3][k]
			var word = u.num(goal)+t[2]
			if row==4:word = "%s m"%u.num(Enemies.FOES[int(goal)-1].x)
			if row in [5,6]:word = "%d×"%goal
			var b = UI.button(u,p,Rect2(250+k*174,y+4,164,48),_info.bind(id,row,k),word,25,Color("#aeeccb") if done else UI.LIGHT)
			b.name = "Trial%d"%id
			b.set_meta("pick",_info.bind(id,row,k))
			b.mouse_entered.connect(_info.bind(id,row,k))
			chips[id] = [b,done]
			if done:UI.tick(b,Vector2(138,15),17)
			if first<0 and (not done or id==34):
				first = id
				b.set_meta("nav_start",true)
				_info(id,row,k)
			id += 1

func _info(id: int, row: int, k: int) -> void:
	if _picked==id:return
	_picked = id
	for key in chips:UI.select(chips[key][0],key==id,Color("#aeeccb") if chips[key][1] else UI.LIGHT)
	for child in info.get_children():child.queue_free()
	var t = Progression.TRIALS[row]
	var goal = t[3][k]
	var text = t[5]
	if row==4:
		var enemy = Enemies.FOES[int(goal)-1]
		text = "%s   •   %s m\nRozbij cel na wysokości do %d m. Wymagana siła wynosi %d."%[enemy.name,u.num(enemy.x),enemy.h,enemy.power]
	elif row==5:text = "Rozbij %d %s w jednym locie. Możesz powtórzyć trasę w trybie Seria."%[goal,"przeszkody" if goal<5 else "przeszkód"]
	elif row==6:text = "Odbij się od wody %s w jednym locie. Wyrównaj tuż nad falami."%("raz" if goal==1 else "dwa razy")
	else:text = text%(u.num(goal)+t[2])
	var done = id in u.s.trials
	var value = float(u.s.journey.get(t[1],0))
	heading(info,t[0]+" "+Progression.ROMAN[k],Vector2(22,10),346)
	u.pic(info,t[6],Rect2(105,62,180,120))
	UI.text_block(u,info,text,Rect2(26,196,340,148),26,UI.INK,"center")
	UI.label(u,info,"Zaliczone!" if done else "%s / %s%s"%[u.num(minf(value,goal)),u.num(goal),t[2]],Rect2(20,360,350,44),30,UI.TEAL)
	UI.meter(info,Rect2(28,412,334,24),1. if done else value/goal)
	UI.label(u,info,("Zdobyto  " if done else "Nagroda  ")+u.money(Progression.PRIZES[t[4][k]]),Rect2(20,456,350,60),37,UI.TEAL if done else UI.WARN,"marker")
