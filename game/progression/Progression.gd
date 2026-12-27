extends RefCounted

const World = preload("res://world/World.gd")

# Nagrody za pojedynczy lot są wypłacane w gotówce, a medale z całej
# kariery dają PB. Kolejność identyfikatorów 0–12 pochodzi z pierwszych wydań.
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
	["Kogut w kosmosie","altitude",World.SPACE_HEIGHT,50,"Dotrzyj do granicy kosmosu na wysokości 4 000 m.","rocket"],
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
	if s.get("act",1)!=1:return s.day
	return maxi(1,s.day - int(s.perks[0])) if s.get("perks",[]).size()>0 else s.day

func omega(s):
	return s.get("act",1)==1 and s.get("perks",[]).size()>9 and s.perks[9]>0

func effects(s,mods):
	# Sklep PB, w tym zakupy sprzed wprowadzenia perków, działa tylko na farmie.
	if s.get("act",1)!=1:return
	for i in s.bonus:
		if i>=0 and i<OLD.size():mods[OLD[i][0]]+=OLD[i][1]
	var n=s.perks
	mods.pay+=0.05*n[1]
	mods.drag=mods.get("drag",1.0)*(1.0-0.1*n[2])
	mods.thrust=mods.get("thrust",1.0)+0.05*n[3]
	mods.power+=0.15*n[4]
	mods.redzone=1.0-0.10*n[5]
	mods.gravity=mods.get("gravity",1.0)*(1.0-n[6]/30.0)
	mods.fuel+=0.05*n[7]
	mods.ramp=s.ramp_angle if n[8]>0 else 0.0
	mods.hud=n[11]

func earned_points(s):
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
		j.points=earned_points(s)+r.bp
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
		s.journey.points=earned_points(s)+r.bp-earned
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
	if s.act!=1 or i<0 or i>=ITEMS.size():return
	var level=s.perks[i]
	if level>=ITEMS[i][2].size():return
	var cost=ITEMS[i][2][level]
	if s.bp<cost:
		u.note("Brakuje %d PB. Zdobądź kolejne medale."%(cost-s.bp))
		return
	var before = s.duplicate(true)
	s.bp-=cost
	s.perks[i]+=1
	if not u._commit_change(before):return
	u.sound("buy")
	u.go("shop",i)


# Medal za kliknięcie jest jedyną nagrodą przyznawaną w menu.
func claim_secret(u) -> bool:
	var before = u.s.duplicate(true)
	if not unlock_secret(u.s,49):return false
	u.Loot.reward(u.s,"silver")
	if not u._commit_change(before):return false
	u.sound("buy")
	u.go("medals",49)
	return true

func unlock_secret(state: Dictionary, index: int) -> bool:
	if index != 49 or index in state.badges:
		return false
	state.journey.secret = 1
	state.badges.append(index)
	state.bp += MEDALS[index][3]
	return true
