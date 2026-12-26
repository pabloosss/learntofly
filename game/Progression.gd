extends RefCounted

# Nagrody za pojedynczy lot są wypłacane w gotówce, a medale z całej
# kariery dają PB. Kolejność identyfikatorów 0–12 pochodzi z pierwszych wydań.
const DATA = preload("res://Data.gd")
const INK = "#30363b"
const BLUE = "#32566d"
const TEAL = "#285c52"
const RED = "#a23f32"
const DULL = "#687278"
const ROMAN = ["I","II","III","IV","V"]
const PRIZES = [10,25,60,150,350,600]
const TRIALS = [
	["Dystans","distance"," m",[100,350,1000,2000,4000],[0,1,2,3,4],"Przeleć przynajmniej %s w jednym locie.","plane"],
	["Wysokość","altitude"," m",[10,35,100,200,400],[0,1,2,3,4],"Osiągnij pułap %s.","kite"],
	["Prędkość","speed"," km/h",[60,100,150,240,350],[0,1,2,3,4],"Rozpędź maszynę do %s.","rocket"],
	["Czas lotu","time"," s",[10,25,40,60,90],[0,1,2,3,4],"Utrzymaj się w powietrzu przez %s. Dobieg się nie liczy.","glider"],
	["Rozbiórka","cleared","",[1,2,3,5,7],[1,2,3,4,5],"Pokonaj przeciwnika na trasie.","tank"],
	["Seria","combo","",[2,3,4,5],[2,3,4,5],"Rozbij tyle przeszkód w jednym locie. Możesz powtórzyć trasę w trybie Seria.","car"],
	["Kaczki","skips","",[1,2],[1,3],"Tyle razy odbij się od wody w jednym locie. Wyrównaj tuż nad falami.","spring"],
	["Wstecz","backwards"," m",[15,150],[1,4],"Przeleć %s w lewo w jednym locie. Odwróć dziób i włącz dopalacz.","fan"],
	["Nurkowanie","depth"," m",[2,10],[1,4],"Zanurz się w morzu na głębokość %s. Uderz w taflę pod ostrym kątem.","umbrella"]
]
# Tytuł, nazwa licznika, próg, PB, warunek, obrazek.
const MEDALS = [
	["Próba generalna","days",1,5,"Ukończ pierwszy lot.","board"],
	["Żegnaj, stodoło","distance",100,5,"Przeleć 100 m w jednym locie.","plane"],
	["Szybki drób","speed",150,10,"Rozpędź się do 150 km/h.","jet"],
	["Ponad dachami","altitude",35,10,"Wznieś się na 35 m.","kite"],
	["Długi weekend","time",30,15,"Spędź 30 sekund w powietrzu w jednym locie.","glider"],
	["Do portu!","distance",1000,20,"Pokonaj 1 km w jednym locie.","plane"],
	["Nie ma fal","distance",2200,25,"Pokonaj 2 200 m w jednym locie.","umbrella"],
	["Z lotu ptaka","altitude",100,25,"Wznieś się na 100 m.","kite"],
	["Nie zatrzymasz mnie","cleared",7,40,"Pokonaj wszystkich siedmiu przeciwników na drodze do oazy.","tank"],
	["Bilet w jedną stronę","oasis",1,50,"Dotrzyj do oazy.","flag"],
	["Łowca serc","boss",1,50,"Wygraj z polarnym bossem.","cup"],
	["Zimny rekord","polar",10000,75,"Przeleć 10 km w Akcie II.","glider"],
	["Kogut w kosmosie","altitude",DATA.SPACE_HEIGHT,50,"Dotrzyj do granicy kosmosu na wysokości 4 000 m.","rocket"],
	["Stały bywalec","days",10,10,"Ukończ 10 lotów.","board"],
	["Dyżurny pilot","days",25,20,"Ukończ 25 lotów.","board"],
	["Weteran farmy","days",75,35,"Ukończ 75 lotów.","car"],
	["Stara szkoła","classic",1,25,"Doleć do oazy w trybie klasycznym.","flag"],
	["Za płotem","metres",500,10,"Przeleć w sumie 500 m.","plane"],
	["Za wsią","metres",5000,15,"Przeleć w sumie 5 000 m.","plane"],
	["Listonosz","metres",50000,35,"Przeleć w sumie 50 000 m.","plane"],
	["Wędrowny ptak","metres",150000,50,"Przeleć w sumie 150 000 m.","plane"],
	["Minuta ciszy","seconds",60,10,"Spędź w sumie minutę w powietrzu.","fan"],
	["Przerwa na kawę","seconds",300,20,"Zbierz 300 sekund lotu.","fan"],
	["Długa zmiana","seconds",1500,35,"Zbierz 1 500 sekund lotu.","fan"],
	["Godzina w chmurach","seconds",3600,60,"Zbierz 3 600 sekund lotu.","fan"],
	["Pierwsza drzazga","kills",1,10,"Rozbij pierwszą przeszkodę.","tank"],
	["Taran","kills",10,20,"Rozbij łącznie 10 przeszkód. Powtórki w Serii też się liczą.","tank"],
	["Ekipa rozbiórkowa","kills",25,35,"Rozbij łącznie 25 przeszkód.","tank"],
	["Król salonu","arcade",12500,25,"Zbierz 12 500 pkt w Arcade. Liczy się suma rekordów z trzech budżetów.","cup"],
	["Mistrz kaczek","bounces",10,40,"Odbij się od wody łącznie 10 razy.","spring"],
	["Pięć za jednym razem","combo",5,60,"Rozbij pięć przeszkód w jednym locie.","car"],
	["Półmetek","tasks",18,25,"Zalicz 18 różnych wyzwań.","check"],
	["Komplet pieczątek","tasks",35,100,"Zalicz wszystkie 35 wyzwań.","cup"],
	["Ostatni przystanek","south",1,100,"Doleć do Antarktydy.","flag"],
	["Kieszonkowe","points",250,15,"Zdobądź łącznie 250 PB. Wydane też się liczą.","star"],
	["Na czarną godzinę","points",750,35,"Zdobądź łącznie 750 PB.","star"],
	["Skarbonka","cash",5000,20,"Miej na koncie 5 000 $ po locie.","crate"],
	["Kurzy magnat","cash",25000,40,"Miej na koncie 25 000 $ po locie.","crate"],
	["Gołąb pokoju","peace",10,15,"Zakończ 10 lotów z rzędu bez trafienia w cel.","umbrella"],
	["Pacyfista","peace",25,35,"Zakończ 25 lotów z rzędu bez trafienia w cel.","umbrella"],
	["Pod prąd","reverse",25,15,"Pokonaj łącznie 25 m w lewo.","jet"],
	["Wracam do domu","reverse",500,40,"Pokonaj łącznie 500 m w lewo.","jet"],
	["Mokre pióra","dive",10,15,"Zbierz 10 m głębokości. Liczy się najgłębsze zanurzenie z każdego lotu.","soda"],
	["Kurczak głębinowy","dive",100,40,"Zbierz 100 m głębokości z różnych lotów.","soda"],
	["Pełny obrót","turns",1,10,"Obróć maszynę o 360°. Przytrzymaj A albo D.","spring"],
	["Pralka","turns",25,40,"Wykonaj łącznie 25 pełnych obrotów.","spring"],
	["Do góry nogami","inverted",2,30,"Utrzymaj odwróconą pozycję przez 2 sekundy.","kite"],
	["Bez kropli paliwa","quiet",1000,35,"Przeleć 1 000 m bez używania dopalacza.","glider"],
	["Z kopyta","kick",1,10,"Wybij się z rampy aktywnym pojazdem. Naciśnij E na zielonym polu.","board"],
	["To się klika?","secret",1,10,"Podobno jeden medal wystarczy nacisnąć…","light"]
]
const COST = [10,35,85]
const ITEMS = [
	["Kalendarz","flag",COST,"Błąd w drukarni! Cofasz numer dnia na kartach lotu. Prawdziwy licznik lotów zostaje.","dzień"],
	["Księga zysków","crate",COST,"Zarabiasz więcej za dystans, wysokość, czas i prędkość.","zarobki"],
	["Pióro feniksa","glider",COST,"Mniejszy opór powietrza pozwala zachować rozpęd po wyłączeniu silnika.","opór"],
	["Turbina","jet",COST,"Z tej samej porcji paliwa wyciśniesz większy ciąg. Działa też na silniki impulsowe.","ciąg"],
	["Słaby punkt","tank",COST,"Uderzasz z większą siłą. Dzięki temu łatwiej przebijesz się przez przeszkody.","siła"],
	["Pasta poślizgowa","soda",COST,"Zmniejsza dodatkowy opór po przekroczeniu limitu prędkości skrzydła.","opór ponad limit"],
	["Antygrawitacja","kite",COST,"Ziemia przyciąga cię trochę słabiej. Zyskujesz czas na wyprowadzenie maszyny z nurkowania.","grawitacja"],
	["Bak na zapas","rocket",COST,"Większa pojemność zbiornika dopalacza. Liczbę impulsów zaokrąglamy do pełnych sztuk.","paliwo"],
	["Kąt rampy","board",[30],"Ustaw kąt wybicia. Możesz wystartować bardziej stromo albo od razu nabrać prędkości przy ziemi.",""],
	["Katalog Omega","star",[150],"Odblokowuje cztery dodatkowe części. Proca, Orzeł, Plazma i Kometa czekają w warsztacie.",""],
	["Kaseta VHS","player",[5],"Obejrzyj ponownie odkryte sceny z wyprawy. Możesz wracać do nich w dowolnej chwili.",""],
	["Wariometr","fan",[25],"W locie zobaczysz dodatkowe wskazania prędkości pionowej i oporu powietrza.",""]
]
const OLD = [["speed",0.05,15],["fuel",0.15,30],["lift",0.08,50],["power",0.10,75],["pay",0.20,100]]

func setup(s):
	s.merge({"trials":[],"journey":{},"perks":[],"ramp_angle":0.0})
	while s.perks.size()<ITEMS.size():
		s.perks.append(0)
	for i in range(ITEMS.size()):
		s.perks[i]=clampi(int(s.perks[i]),0,ITEMS[i][2].size())
	s.ramp_angle=clampf(float(s.ramp_angle),-10.0,30.0)
	var j=s.journey
	# Stare zapisy przechowywały rekordy, lecz nie sumy. Wykorzystaj
	# znane minimum, bez zgadywania pozostałych wyników.
	j.merge({"days":maxi(0,s.day-1),"metres":s.best[0],"distance":s.best[0],"altitude":s.best[1],
		"speed":s.best[3],"kills":s.cleared,"cleared":s.cleared,"polar":s.polar,
		"oasis":int(s.act==2),"south":int(s.finished),"cash":s.cash,"boss":int(10 in s.badges)})

func day(s):
	return s.day - int(s.perks[0]) if s.get("perks",[]).size()>0 else s.day

func omega(s):
	return s.get("perks",[]).size()>9 and s.perks[9]>0

func effects(s,mods):
	# Dawne zakupy pozostają aktywne niezależnie od nowych ulepszeń.
	for i in s.bonus:
		if i>=0 and i<OLD.size():mods[OLD[i][0]]+=OLD[i][1]
	var n=s.perks
	mods.pay+=0.05*n[1]
	mods.drag=1.0-0.1*n[2]
	mods.thrust=1.0+0.05*n[3]
	mods.power+=0.15*n[4]
	mods.redzone=1.0-0.10*n[5]
	mods.gravity=1.0-n[6]/30.0
	mods.fuel+=0.05*n[7]
	mods.ramp=s.ramp_angle if n[8]>0 else 0.0
	mods.hud=n[11]

func _points(s):
	var total=s.bp
	for i in s.bonus:
		if i>=0 and i<OLD.size():total+=OLD[i][2]
	for i in range(ITEMS.size()):
		for k in range(s.perks[i]):total+=ITEMS[i][2][k]
	return total

func _best(j,key,value):
	j[key]=maxf(j.get(key,0),value)

func _add(j,key,value):
	j[key]=j.get(key,0)+value

func _record(s,r,first):
	var j=s.journey
	var hits=maxi(r.get("hits",0),r.get("combo",0))
	var time=r.get("airborne",r.duration)
	if first:
		_add(j,"days",1)
		_add(j,"metres",r.distance)
		_add(j,"seconds",time)
		_add(j,"kills",hits)
		_add(j,"bounces",r.get("skips",0))
		_add(j,"reverse",r.get("backwards",0))
		_add(j,"dive",r.get("depth",0))
		_add(j,"turns",r.get("spins",0))
		j.streak=0 if hits>0 or r.get("impact",0)>0 else j.get("streak",0)+1
		_best(j,"peace",j.streak)
	_best(j,"time",time)
	_best(j,"combo",hits)
	_best(j,"cleared",s.cleared)
	_best(j,"kick",int(r.get("kicked",false)))
	_best(j,"boss",int(r.boss))
	_best(j,"polar",s.polar)
	if r.won and not r.get("series",false):j["oasis" if s.act==1 else "south"]=1
	if not r.get("boosted",false):_best(j,"quiet",r.distance)
	for key in ["distance","altitude","speed","skips","backwards","depth","inverted"]:
		_best(j,key,r.get(key,0))

func award(s,r):
	# Powtórne sprawdzenie tego samego wyniku może podnieść rekord,
	# ale nie dodaje drugi raz przebytej drogi, czasu ani wypłaty.
	_record(s,r,not r.has("challenge_cash"))
	var j=s.journey
	r.merge({"unlocks":[],"challenge_cash":0,"cash":0})
	var id=0
	for group in TRIALS:
		for k in range(group[3].size()):
			if id not in s.trials and j.get(group[1],0)>=group[3][k]:
				s.trials.append(id)
				r.challenge_cash+=PRIZES[group[4][k]]
				r.cash+=PRIZES[group[4][k]]
				r.unlocks.append(group[0]+" "+ROMAN[k])
			id+=1
	j.tasks=s.trials.size()
	_best(j,"cash",s.cash+r.cash)
	# Najpierw pozostałe medale, aby nagroda PB z tego lotu
	# od razu liczyła się do obu progów łącznych punktów.
	for i in range(MEDALS.size()):
		if MEDALS[i][1]!="points":_medal(s,r,i)
	for i in [34,35]:
		j.points=_points(s)+r.bp
		_medal(s,r,i)

func mode_award(s,r):
	# Klasyczny rozlicza swój budżet, a punkty Arcade nie są walutą.
	# Medale obu trybów trafiają do wspólnej gabloty.
	r.merge({"unlocks":[],"challenge_cash":0})
	var earned=r.bp
	s.journey.classic=int(s.get("classic",{}).get("won",false))
	s.journey.arcade=0
	for slot in range(3):
		s.journey.arcade+=s.get("arcade"+str(slot),{}).get("score",0)
	for i in [16,28,34,35]:
		s.journey.points=_points(s)+r.bp-earned
		_medal(s,r,i)
	s.bp+=r.bp-earned

func _medal(s,r,i):
	var m=MEDALS[i]
	if i not in s.badges and s.journey.get(m[1],0)>=m[2]:
		s.badges.append(i)
		r.bp+=m[3]
		r.unlocks.append(m[0])

func buy(u,i):
	var s=u.s
	var level=s.perks[i]
	if level>=ITEMS[i][2].size():return
	var cost=ITEMS[i][2][level]
	if s.bp<cost:
		u.note("Brakuje %d PB. Zdobądź kolejne medale."%(cost-s.bp))
		return
	s.bp-=cost
	s.perks[i]+=1
	u.save_game()
	u.sound("buy")
	u.go("bonus",i)

# Lewa strona jest spisem. Na przypiętej kartce po prawej zmienia się
# wyłącznie opis wybranego obiektu, bez ponownego animowania strony.
func _line(u,p,text,rect,px=30,face="body",ink=INK,align="left"):
	var font=u.fonts[face]
	while px>15 and font.get_string_size(str(text),HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>rect.size.x-4:
		px-=1
	var l=u.txt(p,text,rect,px,face,ink,align)
	l.autowrap_mode=TextServer.AUTOWRAP_OFF
	return l

func _ink(p,pts,color,width=2.0):
	var line=Line2D.new()
	line.points=PackedVector2Array(pts)
	line.default_color=Color(color)
	line.width=width
	line.antialiased=true
	p.add_child(line)
	return line

func _case(u,heading,summary,style):
	var p=u.paper(Rect2(41,40,763,720),-1.0,style,"tape")
	_line(u,p,heading,Rect2(34,12,474,86),64,"hand",BLUE)
	_line(u,p,summary,Rect2(519,16,207,80),45,"marker",TEAL,"right")
	_ink(p,[Vector2(35,97),Vector2(725,94)],"#51647386")
	_ink(p,[Vector2(36,101),Vector2(316,97)],"#516473b0",1.3)
	var nav=u.paper(Rect2(821,38,426,81),1.0,"plain","")
	for a in [["Wyzwania","challenges",10,151],["Medale","medals",166,126],["Sklep","bonus",298,114]]:
		var active=u.page==a[1]
		var b=u.btn(nav,a[0],Rect2(a[2],11,a[3],58),u.go.bind(a[1]),34,"active" if active else "text")
		if active:
			_ink(b,[Vector2(12,53),Vector2(a[3]-10,50)],BLUE)
	var card=u.paper(Rect2(826,148,411,497),1.3,"yellow","pin")
	var panel=Control.new()
	panel.size=card.size
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_child(panel)
	u.btn(u,"Do warsztatu",Rect2(856,673,357,78),u.go.bind("work"),42,"back").rotation_degrees=-1.5
	return [p,panel]

func _clear(panel):
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()

func _detail(u,p,name,art,desc):
	_clear(p)
	_line(u,p,name,Rect2(22,34,367,62),44,"hand",BLUE,"center")
	u.pic(p,art,Rect2(115,100,181,114)).rotation_degrees=-5
	u.txt(p,desc,Rect2(27,218,357,111),24,"body",INK,"center")

func _goal(u,p,value,goal,done,reward,unit=""):
	var amount=clampf(float(value)/goal,0.0,1.0)
	var label="Zaliczone!" if done else "Postęp   %s / %s%s"%[u.num(floorf(value*10.0)/10.0),u.num(goal),unit]
	_line(u,p,label,Rect2(32,329,347,45),31,"hand",TEAL if done else BLUE,"center")
	u.bar(p,Rect2(43,373,325,35),10.0 if done else 10.0*amount)
	if done:u.pic(p,"check",Rect2(24,422,51,43))
	_line(u,p,("Zdobyto  " if done else "Nagroda  ")+reward,Rect2(57,410,305,65),36,"hand",TEAL if done else RED,"center")

func _preview(b,cb):
	b.mouse_entered.connect(cb)
	b.pressed.connect(cb)

func _trial_info(u,p,idx,row,k):
	var t=TRIALS[row]
	var goal=t[3][k]
	var desc=t[5]
	if row==4:
		var enemy=DATA.FOES[int(goal)-1]
		desc="%s   •   %s m\nRozbij cel na wysokości do %d m. Wymagana siła wynosi %d."%[enemy.name,u.num(enemy.x),enemy.h,enemy.power]
	elif row==5:
		desc="Rozbij %d przeszkody w jednym locie. Możesz powtórzyć trasę w trybie Seria."%goal if goal<5 else "Rozbij 5 przeszkód w jednym locie. Możesz powtórzyć trasę w trybie Seria."
	elif row==6:
		desc="Odbij się od wody %s w jednym locie. Wyrównaj tuż nad falami."%("raz" if goal==1 else "dwa razy")
	else:
		desc=desc%(u.num(goal)+t[2])
	_detail(u,p,t[0]+" "+ROMAN[k],t[6],desc)
	_goal(u,p,u.s.journey.get(t[1],0),goal,idx in u.s.trials,u.money(PRIZES[t[4][k]]),t[2])

func _trials(u):
	var sheets=_case(u,"Wyzwania","%d / 35"%u.s.trials.size(),"plain")
	var p=sheets[0]
	var box=sheets[1]
	var id=0
	var first=true
	for row in range(TRIALS.size()):
		var t=TRIALS[row]
		var y=114+row*58
		_line(u,p,t[0],Rect2(32,y,178,51),31,"body",INK)
		var count=t[3].size()
		var tick=514.0/count
		for k in range(count):
			var done=id in u.s.trials
			var goal=t[3][k]
			var label=u.num(goal)+t[2]
			if row==4:label="%s m"%u.num(DATA.FOES[int(goal)-1].x)
			if row in [5,6]:label="%d×"%goal
			var b=u.btn(p,"",Rect2(212+k*tick,y,tick-6,50),func():pass,28,"buy" if done else "tab")
			var c=TEAL if done else BLUE
			_line(u,b,label,Rect2(2,0,tick-10,48),26,"body",c,"center")
			if done:
				u.pic(b,"check",Rect2(tick-25,-4,23,20)).rotation_degrees=-9
			var cb=_trial_info.bind(u,box,id,row,k)
			_preview(b,cb)
			if first and (not done or id==34):
				cb.call()
				first=false
			id+=1
	_ink(p,[Vector2(35,648),Vector2(723,650)],"#51647386")
	_line(u,p,"Każde wyzwanie daje jednorazową premię po locie.",Rect2(34,650,690,59),29,"hand",TEAL,"center")

func _medallion(canvas,rank,done,scale_factor=1.0):
	var ribbon=Color(["#ca5942","#387c9c","#418b79","#996491","#476b9c"][rank%5]) if done else Color("#abb8b6")
	var edge=Color("#874918" if done else "#718586")
	var outside=Color("#efa83a" if done else "#bac8c5")
	var inside=Color("#ffe393" if done else "#e6ede8")
	if done and rank==4:
		inside=Color("#f9e4bc")
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale_factor)
	for side in [-1,1]:
		var pts=PackedVector2Array([Vector2(0,-10),Vector2(12*side,-37),Vector2(29*side,-37),Vector2(11*side,-3)])
		canvas.draw_colored_polygon(pts,ribbon)
		canvas.draw_line(Vector2(19*side,-36),Vector2(6*side,-9),Color("#fff9d6c5"),3,true)
	canvas.draw_circle(Vector2(1,3),28,Color("#263b4a32"),true,-1,true)
	canvas.draw_circle(Vector2.ZERO,27.5,edge,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,25.9,outside,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,21.3,inside,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,21.3,edge,false,1.1,true)
	canvas.draw_arc(Vector2.ZERO,24,-2.8,-1.7,19,Color("#ffffffcd"),2,true)
	canvas.draw_arc(Vector2.ZERO,24,0.2,1.1,19,Color("#54312647"),2,true)
	canvas.draw_set_transform(Vector2.ZERO)

func _coin(u,p,i,x,y,scale_factor=1.0):
	var done=i in u.s.badges
	var circle=Node2D.new()
	circle.position=Vector2(x,y)
	circle.draw.connect(_medallion.bind(circle,i/10,done,scale_factor))
	p.add_child(circle)
	var w=34*scale_factor
	var image=u.pic(p,MEDALS[i][5],Rect2(x-w/2,y-w/2,w,w))
	if not done:
		image.modulate=Color("#536574ab")
	image.rotation_degrees=-6+3*(i%5)

func _medal_info(u,p,i,pressed=false):
	var m=MEDALS[i]
	if i==49 and pressed and i not in u.s.badges:
		u.s.journey.secret=1
		u.s.badges.append(i)
		u.s.bp+=m[3]
		u.save_game()
		u.go("medals",49)
		u.sound("buy")
		return
	_clear(p)
	_line(u,p,m[0],Rect2(25,36,361,65),43,"hand",BLUE,"center")
	_coin(u,p,i,206,171,1.8)
	var desc="Wystarczyło kliknąć ten medal!" if i==49 and i in u.s.badges else m[4]
	u.txt(p,desc,Rect2(31,225,349,100),25,"body",INK,"center")
	var value=u.s.journey.get(m[1],0)
	if m[1]=="points":value=_points(u.s)
	_goal(u,p,value,m[2],i in u.s.badges,"%d PB"%m[3])

func _medals(u,index):
	var sheets=_case(u,"Medale","%d / 50"%u.s.badges.size(),"plain")
	var p=sheets[0]
	var box=sheets[1]
	for i in range(MEDALS.size()):
		var y=118+105*(i/10)
		var b=u.btn(p,"",Rect2(28+71*(i%10),y,69,101),_medal_info.bind(u,box,i,true))
		_coin(u,b,i,34,42)
		_line(u,b,"%02d"%(i+1),Rect2(7,70,55,26),21,"body",TEAL if i in u.s.badges else DULL,"center")
		b.mouse_entered.connect(_medal_info.bind(u,box,i))
	_ink(p,[Vector2(34,648),Vector2(725,650)],"#51647386")
	_line(u,p,"Najedź na medal, żeby sprawdzić warunek.",Rect2(35,647,496,65),28,"hand",BLUE)
	_line(u,p,"%d PB"%u.s.bp,Rect2(536,648,180,60),37,"marker",TEAL,"right")
	_medal_info(u,box,clampi(index,0,49))


# Ilustracje mają ten sam obrys na półce i w zbliżeniu. Numer na
# kalendarzu i ustawienie rampy zależą od zakupów w tym zapisie.
class Drawing extends Control:
	const C=Color("#2b3a43")
	const PAPER=Color("#fffcde")
	const CORAL=Color("#ed7058")
	const GOLD=Color("#ffbe55")
	const SKY=Color("#8cd1da")
	const OCEAN=Color("#42788d")
	var item=0
	var day_number=0
	var ramp=0.0

	func ring(x,y,r,col,w=2.2):
		draw_circle(Vector2(x,y),r,col,true,-1,true)
		draw_circle(Vector2(x,y),r,C,false,w,true)

	func pen(points,color=C,w=2.0):
		var path=PackedVector2Array()
		for i in range(0,points.size(),2):
			path.append(Vector2(points[i],points[i+1]))
		draw_polyline(path,color,w,true)

	func card(points,col):
		var path=PackedVector2Array()
		for i in range(0,points.size(),2):
			path.append(Vector2(points[i],points[i+1]))
		draw_colored_polygon(path,col)
		path.append(path[0])
		draw_polyline(path,C,2.1,true)

	func _draw():
		draw_set_transform(size*0.5,0.0,Vector2.ONE*size.y/66.0)
		match item:
			0:
				card([-27,-20,26,-20,30,26,-25,28],SKY)
				card([-29,-24,24,-24,26,23,-28,25],PAPER)
				card([-29,-24,24,-24,25,-13,-28,-12],CORAL)
				for x in [-18,0,17]:
					ring(x,-18,2.6,PAPER,1.3)
					pen([x,-18,x-1,-28,x+2,-30],C,3)
				var n=day_number
				if n<0:pen([-19,5,-10,5],C,3)
				if n==0:
					draw_arc(Vector2(0,5),10,0,TAU,33,C,3,true)
				elif n==-1:pen([0,2,7,-5,7,16,0,16,14,16],C,3.5)
				else:pen([-1,1,1,-4,7,-6,13,-4,14,1,10,7,0,16,16,16],C,3.5)
			1,9:
				card([-30,-22,19,-28,30,17,28,21,-21,29,-25,27],OCEAN)
				card([-23,13,22,10,26,18,-20,25,-24,24],PAPER)
				card([-29,-23,18,-29,26,12,-21,20],GOLD if item==9 else SKY)
				pen([-22,-24,-14,18])
				if item==1:
					pen([11,-16,3,-18,-3,-15,-4,-11,0,-8,10,-7,14,-4,13,0,8,3,-1,3],C,3)
					pen([2,-22,8,8],C,2.4)
				else:
					draw_arc(Vector2(5,-9),10,2.2,7.23,31,C,3.4,true)
					pen([-6,4,0,3,-1,-1,0,3,-6,4],C,3.4)
					pen([11,-2,11,2,17,1],C,3.4)
				pen([-12,21,-10,29,-6,26,-1,28,-2,20],CORAL,3.5)
			2:
				card([-28,20,-21,3,-13,-5,-16,4,-8,-11,4,-18,0,-9,10,-21,27,-26,35,-26,32,-13,27,-5,19,-7,24,-2,13,7,1,9,5,12,-7,16,-14,15,-15,18],CORAL)
				pen([-26,18,-15,8,5,-8,26,-21],GOLD,5.4)
				pen([-37,28,-12,7,14,-13],C,2.8)
				pen([-35,27,-18,11],PAPER,1.2)
				pen([16,-18,26,-22],PAPER,1.8)
			4:
				ring(-5,1,28,PAPER)
				ring(-5,1,22,CORAL,1.3)
				ring(-5,1,15,PAPER,1.3)
				ring(-5,1,8,CORAL,1.3)
				pen([-5,1,34,-23],C,3.6)
				card([17,-13,19,-21,32,-28,30,-21,38,-20,25,-12],SKY)
			5:
				card([-31,11,14,-21,31,-1,-17,24],SKY)
				card([-34,8,-20,-2,-8,17,-22,25],CORAL)
				card([-41,15,-34,10,-25,22,-32,27],GOLD)
				pen([12,-21,20,-26,36,-4,30,0])
				pen([-11,2,9,-12],PAPER,4)
				for i in range(3):pen([17+i*3,-24+i*4,25+i*3,-28+i*4],C,1.4)
			6:
				ring(0,1,22,OCEAN)
				draw_circle(Vector2(-4,-3),16,SKY,true,-1,true)
				draw_arc(Vector2(-1,1),16,3.5,4.6,18,PAPER,3,true)
				pen([-21,-3,-33,-3,-41,1,-40,6,-34,10,-21,12,4,10,29,6,40,0,41,-5,35,-8,21,-9],C,3.1)
				pen([-38,6,-28,9,-10,10,19,7,36,1],GOLD,3.5)
				ring(29,-21,6,GOLD,1.5)
				ring(-28,22,4,CORAL,1.5)
			8:
				var tip=Vector2(35,-7-clampf(ramp*0.53,-5.3,15.9))
				card([-35,14,35,tip.y,35,18,-35,19],GOLD)
				card([-38,10,36,tip.y-5,39,tip.y+1,-36,16],SKY)
				pen([8,6,25,15,28,0])
				pen([-38,22,43,21],C,2.6)
				pen([-35,3,-14,-13,8,-21,17,-21,11,-26,18,-21,12,-15],CORAL,3)
			10:
				card([-38,-19,36,-20,38,20,-36,23],C)
				card([-34,-15,32,-16,33,6,-32,8],PAPER)
				for x in [-21,20]:
					ring(x,-5,9,OCEAN)
					ring(x,-5,4,PAPER,1.5)
				card([-10,-12,9,-12,9,3,-10,3],CORAL)
				pen([-23,14,22,13],SKY,4.5)
				pen([27,13,31,13],GOLD,4.5)
			11:
				ring(0,0,29,OCEAN)
				ring(0,0,24,PAPER,1.6)
				for i in range(11):
					var ray=Vector2.from_angle(2.35+0.47*i)
					draw_line(ray*17,ray*22,C if i<8 else CORAL,2.3,true)
				pen([-6,7,12,-15],CORAL,3.7)
				ring(0,0,3.6,GOLD,1.5)
				pen([-6,14,6,14],C,3.5)

func _icon(u,p,i,r):
	if i in [3,7]:
		return u.pic(p,"jet" if i==3 else "tank",r)
	var drawing=Drawing.new()
	drawing.item=i
	drawing.day_number=-mini(2,u.s.perks[0])
	drawing.ramp=u.s.ramp_angle
	drawing.size=r.size
	drawing.pivot_offset=r.size*0.5
	drawing.position=r.position
	drawing.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_child(drawing)
	return drawing

func _effect(index,level):
	if index==0:return "Dzień %d na starcie"%(1-level)
	var percent=[0,5,-10,5,15,-10,-10.0/3.0,5][index]*level
	var value=("%.1f"%percent).replace(".",",") if index==6 and level%3!=0 else str(roundi(percent))
	return ITEMS[index][4].capitalize()+"  "+("+" if percent>0 else "")+value+"%"

func _angle(u,p,sketch):
	var slider=HSlider.new()
	slider.min_value=-10
	slider.max_value=30
	slider.step=1
	slider.size=Vector2(311,31)
	slider.position=Vector2(50,380)
	slider.value=u.s.ramp_angle
	slider.tick_count=9
	slider.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	p.add_child(slider)
	var angle=_line(u,p,"Korekta   %+d°"%int(slider.value),Rect2(24,323,363,52),36,"hand",TEAL,"center")
	slider.value_changed.connect(func(v):
		u.s.ramp_angle=v
		sketch.ramp=v
		sketch.queue_redraw()
		angle.text="Korekta   %+d°"%int(v)
	)
	slider.drag_ended.connect(func(changed):
		if changed:u.save_game()
	)
	slider.focus_exited.connect(u.save_game)
	u.btn(p,"Przywróć 0°",Rect2(93,424,225,50),func():
		slider.value=0.0
		u.save_game()
	,30,"box")

func _shop_info(u,p,i,marks):
	var item=ITEMS[i]
	var level=u.s.perks[i]
	var full=level==item[2].size()
	for k in range(marks.size()):marks[k].visible=k==i
	_clear(p)
	_line(u,p,item[0],Rect2(22,34,367,62),44,"hand",BLUE,"center")
	var sketch=_icon(u,p,i,Rect2(115,100,181,114))
	sketch.rotation_degrees=-5
	u.txt(p,item[3],Rect2(27,218,357,111),24,"body",INK,"center")
	if i<8:
		var effect=_effect(i,level if full else level+1)
		_line(u,p,effect if full else "Po zakupie   •   "+effect,Rect2(21,324,369,62),32,"hand",TEAL,"center")
	if full:
		if i==8:
			_angle(u,p,sketch)
		elif i==10:
			var choices=["Jesień","Oaza","Biegun"]
			var count=1+int(u.s.act==2)+int(u.s.finished)
			_line(u,p,"Odkryte sceny   %d / 3"%count,Rect2(27,324,355,56),32,"hand",BLUE,"center")
			for k in range(count):
				u.btn(p,choices[k],Rect2(25+k*(364.0/count),390,357.0/count,69),u.go.bind("archive",k),30,"go")
		else:
			u.pic(p,"check",Rect2(67,404,58,51))
			_line(u,p,"Pełny poziom" if i<8 else "Odblokowano",Rect2(139,391,231,71),35,"hand",TEAL)
		return
	var cost=item[2][level]
	var can=u.s.bp>=cost
	var title="Kup za %d PB"%cost if can else "Brakuje %d PB"%(cost-u.s.bp)
	var action=u.btn(p,title,Rect2(43,389,325,72),buy.bind(u,i),38,"go" if can else "box")
	if not can:
		action.disabled=true
		action.mouse_default_cursor_shape=Control.CURSOR_ARROW
		action.add_theme_color_override("font_disabled_color",Color(RED))

func _shop(u,index):
	var sheets=_case(u,"Sklep bonusowy","%d PB"%u.s.bp,"grid")
	var p=sheets[0]
	var box=sheets[1]
	var marks=[]
	for i in range(ITEMS.size()):
		var item=ITEMS[i]
		var level=u.s.perks[i]
		var full=level==item[2].size()
		var pos=Vector2(29+(i%4)*178,117+(i/4)*176)
		var b=u.btn(p,"",Rect2(pos,Vector2(169,165)),_shop_info.bind(u,box,i,marks))
		var mark=Polygon2D.new()
		mark.polygon=PackedVector2Array([Vector2(1,3),Vector2(168,0),Vector2(166,165),Vector2(3,163)])
		mark.color=Color("#ffdd72aa")
		b.add_child(mark)
		marks.append(mark)
		_line(u,b,item[0],Rect2(3,0,163,43),29,"hand",BLUE,"center")
		_icon(u,b,i,Rect2(27,44,115,69)).rotation_degrees=-5+3*(i%4)
		_line(u,b,"Kupiono" if full else "%d PB"%item[2][level],Rect2(7,117,155,44),27,"body",TEAL if full or u.s.bp>=item[2][level] else DULL,"center")
		if item[2].size()==3:
			for k in range(3):
				var x=44+k*29
				_ink(b,[Vector2(x,116),Vector2(x+22,115)],TEAL if k<level else "#465a6e44",4.0)
		if full:u.pic(b,"check",Rect2(131,89,29,26))
		if i%4!=3:_ink(p,[pos+Vector2(173,6),pos+Vector2(172,159)],"#35454c42",1.5)
		if i%4==0:_ink(p,[pos+Vector2(3,170),pos+Vector2(699,168)],"#35454c5c",1.5)
	var copy="Zdobywaj PB za medale, trafienia i rekordy w Arcade."
	if u.s.bonus.size()>0:copy="Zachowujesz też bonusy z poprzedniej wersji gry."
	_line(u,p,copy,Rect2(29,649,704,60),29,"hand",TEAL,"center")
	_shop_info(u,box,clampi(index,0,ITEMS.size()-1),marks)

func show_page(u,page,arg):
	match page:
		"challenges":_trials(u)
		"medals":_medals(u,arg)
		"bonus":_shop(u,arg)
