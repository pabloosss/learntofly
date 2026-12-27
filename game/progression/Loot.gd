extends RefCounted

## Magazyn offline. Nie przyjmuje identyfikatorów instancji Steam.
## Jeden wpis na rzadkość w każdym zestawie. Wagi podano w setnych procenta.
const RARITY=["Pospolity","Niepospolity","Rzadki","Epicki","Legendarny","Mityczny"]
const COLORS=[Color("#a3abb4"),Color("#57c85b"),Color("#4a9eff"),Color("#b076f5"),Color("#ff962e"),Color("#f4474b")]
const WEIGHTS=[5000,3000,1400,500,90,10]
const STANDARD=["wood","silver","gold"]
const SEASON="festive"
const TYPES=["wood","silver","gold","festive"]
const TITLES=["Drewniana","Srebrna","Złota","Sezonowa"]
const SILVER=[3000,3400,2400,1000,180,20]
const GOLD=[1500,2500,3500,2000,450,50]
const EXTRA=[60,30,9,1]
const BOXES=["Skrzynia farmera","Skrzynia piracka","Skrzynia Krakena","Skarb Faraona","Skrzynia tropikalna","Skrzynia arktyczna","Skrzynia kosmiczna","Skrzynia sezonowa"]
const THEME=["Farma","Piraci","Kraken","Faraon","Tropiki","Arktyka","Kosmos","Sezon"]
const BADGES=["spring","flag","fan","star","umbrella","polar","rocket","light"]
const OUTFITS=[
	"Farmer","Pilot","Złoty żniwiarz","Słoneczny kogut",
	"Pirat","Korsarz","Admirał","Widmo oceanu",
	"Nurek","Bosman","Kraken","Władca głębin",
	"Strażnik Nilu","Kapłan","Faraon","Bóg słońca",
	"Surfer","Tropiciel","Wulkan","Feniks",
	"Polarnik","Wiking","Lodowy kogut","Zorza",
	"Astronauta","Kosmonauta","Gwiezdny pilot","Galaktyczny kogut",
	"Ogrodnik","Samuraj","Król zimy","Duch świąt"
]
const CLASSIC=["Śnieżny","Cytrynowy","Miętowy","Wrzosowy","Błękitny","Malinowy"]
const LEGACY=["r04","r13","r23","r33","r42"]
const BONUS={
	"fuel":["paliwa","tank"],"speed":["prędkości","car"],"lift":["nośności","kite"],
	"power":["siły uderzenia","spring"],"pay":["zarobków z lotu","star"],
	"drag":["oporu powietrza","glider"],"thrust":["ciągu","jet"],"bounce":["","soda"],
	"gravity":["grawitacji","plane"],"alt":["za każde 100 m wysokości","route"],
	"flip":["za pełny obrót","fan"],"hit":["za zniszczony cel","cup"],
	"dry":["za lot 500 m bez dopalania","flag"],"reserve":["za 1 km z napędem i min. 25% paliwa","soda"],
	"skip":["za odbicie od wody","board"],"record":["za nowy rekord dystansu","cup"]
}
const SETS=[
	[["Skrzydlate ziarno","lift",2],["Smar sołtysa","drag",3],["Kasa z jarmarku","pay",7],["Trybik kombajnu","speed",7],["Korek z beczki","fuel",25],["Turbozapałka","thrust",22]],
	[["Srebrny grosz","pay",3],["Trójząb","power",6],["Bociania bandera","dry",90],["Pióro bociana","speed",8],["Sakiewka kapitana","hit",240],["Wiatr w żaglach","lift",23]],
	[["Łuska dorsza","skip",15],["Worek powietrza","fuel",6],["Płaski kamyk","bounce",1],["Latawiec dziadka","lift",10],["Macka giganta","power",21],["Perła głębin","skip",300]],
	[["Cegła piramidy","power",4],["Pustynny wiatr","speed",4],["Papirus","alt",12],["Sprężyna z traktora","power",12],["Waga Anubisa","gravity",7],["Korona Nilu","pay",28]],
	[["Skorupa kokosa","fuel",4],["Liść bananowca","lift",5],["Złote jajo","pay",15],["Koralowa dysza","thrust",10],["Wir tropików","flip",170],["Oko cyklonu","drag",20]],
	[["Lodowy wosk","drag",2],["Ząb morsa","hit",55],["Płetwa foki","speed",6],["Biały szkwał","drag",9],["Polarna rezerwa","reserve",300],["Serce lodowca","power",30]],
	[["Księżycowy pył","gravity",1],["Kometa","thrust",5],["Gwiezdny licznik","flip",60],["Sonda","record",200],["Pióro satelity","lift",16],["Odłamek meteoru","speed",19]],
	[["Zimny ogień","thrust",3],["Marchewka bałwana","dry",55],["Wiosenny podmuch","lift",8],["Bilet na festyn","reserve",175],["Lampion","alt",32],["Puchar roku","record",850]]
]
static var catalog={}
static var groups=[[],[],[],[],[]]
static var ranks=[[],[],[],[],[],[]]

static func _add(id:String,k:int,title:String,art:String,description:String,rank:int,set_id:int,stat="",value=0):
	catalog[id]={"id":id,"kind":["relic","skin","chest","special"][k],"name":title,"art":art,
		"desc":description,"rank":rank,"set_id":set_id,"stat":stat,"value":value}
	groups[k].append(id)
	if k==0:ranks[rank].append(id)
	if k==2 and set_id<8:groups[4].append(id)

static func _init_catalog():
	if not catalog.is_empty():return
	for i in TYPES.size():
		_add(TYPES[i],2,"Skrzynka "+TITLES[i].to_lower(),"crate","Jeden relikt i 1% szansy na dodatkowy strój. Otwierasz bez klucza.",0,i+8)
	for i in 8:
		_add("b"+str(i),2,BOXES[i],BADGES[i],"1 relikt i niezależna szansa 1% na strój. Otwierasz bez klucza.",0,i)
		for j in 6:
			var row=SETS[i][j]
			var key=row[1]
			var label=BONUS[key][0]
			var amount=row[2]
			var desc="+%d%% %s"%[amount,label]
			if key in ["drag","gravity"]:desc="−%d%% %s"%[amount,label]
			elif key=="bounce":desc="Jedno dodatkowe odbicie od wody."
			elif key in ["skip","alt","flip","hit","dry","reserve","record"]:desc="+%d $ %s"%[amount,label]
			_add("r%d%d"%[i,j],0,row[0],BONUS[key][1],desc,j,i,key,amount)
		for j in 4:
			var n=i*4+j
			_add("s%02d"%n,1,OUTFITS[n],"bird1","Strój kosmetyczny. Nie zmienia osiągów w locie.",j+2,i)
	for j in 6:
		_add("c"+str(j),1,CLASSIC[j],"bird1","Klasyczny kolor upierzenia.",0,-1)
	_add("heart",3,"Serce morsa","star","Materiał z polowań. Potrzebny po 10. ulepszeniu sprzętu w przystani.",2,-1)
	_add("rosette",3,"Rozeta wystawowa","cup","Pamiątka za ukończenie trzech zadań jednego dnia.",3,7)

static func items(tab:int) -> Array:
	_init_catalog()
	return groups[tab]

static func info(id:String) -> Dictionary:
	_init_catalog()
	return catalog.get(id,{})

static func season_active() -> bool:
	var utc=Time.get_date_dict_from_system(true)
	return (utc.month==12 and utc.day>=24) or (utc.month==1 and utc.day<=6)

static func sets_for(chest:String) -> Array:
	if chest in STANDARD:return range(7)
	if chest==SEASON:return [7]
	var row=info(chest)
	if row.get("kind")=="chest":return [row.set_id]
	return []

static func pool(chest:String) -> Array:
	var list=[]
	for i in sets_for(chest):
		for rank in 6:list.append("r%d%d"%[i,rank])
		for j in 4:list.append("s%02d"%(i*4+j))
	return list

static func weights(id:String) -> Array:
	if id=="silver":return SILVER
	if id in ["gold",SEASON]:return GOLD
	return WEIGHTS

static func odds(id:String,i:int) -> String:
	var w=weights(id)[i] if i<6 else EXTRA[i-6]
	return ("%.2f%%"%(w/100.0)).replace(".",",")

static func bound(s:Dictionary,id:String) -> int:
	return s.closet.bound.get(id,0)

static func count(s:Dictionary,id:String) -> int:
	if id=="heart":return s.hearts
	return s.closet.stock.get(id,0)

static func equipped(s:Dictionary,id:String) -> bool:
	return id in s.closet.active or s.closet.wear==id

static func available(s:Dictionary,id:String) -> int:
	return maxi(0,count(s,id)-int(equipped(s,id)))

static func seen(s:Dictionary,id:String):
	s.closet.fresh.erase(id)

static func grant(s:Dictionary,id:String,n:int=1,mark=true,personal=false):
	if n<=0 or info(id).is_empty() or id=="heart":return
	s.closet.stock[id]=count(s,id)+n
	if personal:s.closet.bound[id]=bound(s,id)+n
	if mark:
		s.closet.fresh.erase(id)
		s.closet.fresh.append(id)
		s.closet.order.erase(id)
		s.closet.order.append(id)
	if info(id).kind=="chest":s.chests+=n

static func reward(s:Dictionary,id:String):
	grant(s,id,1,true,true)

static func setup(s:Dictionary):
	_init_catalog()
	if not s.has("closet"):
		var remaining=s.chests
		s.chests=0
		s.closet={"stock":{},"active":[],"wear":"c"+str(s.skin),"fresh":[],"order":[],"awards":[],"records":{}}
		for n in s.relics:
			if n<0 or n>=5:continue
			grant(s,LEGACY[n],1,false)
			if not LEGACY[n] in s.closet.active:s.closet.active.append(LEGACY[n])
		for n in s.skins:grant(s,"c"+str(n),1,false)
		grant(s,"b0",remaining,false)
	# Zapis v30 nie niósł informacji o pochodzeniu przedmiotów.
	if not s.closet.has("bound"):s.closet.bound=s.closet.stock.duplicate()
	# Licznik sumaryczny dla starej tabliczki warsztatu.
	s.chests=0
	for id in items(2):s.chests+=count(s,id)
	if count(s,"c0")==0:grant(s,"c0",1,false)
	var valid=[]
	for id in s.closet.active:
		if id in groups[0] and count(s,id)>0 and id not in valid and valid.size()<5:valid.append(id)
	s.closet.active=valid
	if s.closet.wear not in groups[1] or count(s,s.closet.wear)==0:s.closet.wear="c0"
	_sync(s)

static func _sync(s:Dictionary):
	s.skin=s.closet.wear.substr(1).to_int() if s.closet.wear.begins_with("c") else 0
	s.relics=[]
	for i in LEGACY.size():
		if count(s,LEGACY[i])>0:s.relics.append(i)

static func toggle(s:Dictionary,id:String) -> String:
	if count(s,id)<=0:return "Brak przedmiotu w ekwipunku."
	var bag=s.closet
	match info(id).get("kind",""):
		"skin":bag.wear="c0" if bag.wear==id else id
		"relic":
			if id in bag.active:bag.active.erase(id)
			elif bag.active.size()>=5:return "Zdejmij jeden z pięciu aktywnych reliktów."
			else:bag.active.append(id)
		_:return "Tego przedmiotu nie można założyć."
	seen(s,id)
	_sync(s)
	return ""

static func _consume(s:Dictionary,id:String,n:int):
	# W mieszanym stosie najpierw zużywamy sztuki przypisane do profilu.
	var remaining=bound(s,id)-n
	if remaining>0:s.closet.bound[id]=remaining
	else:s.closet.bound.erase(id)
	var left=count(s,id)-n
	if left>0:s.closet.stock[id]=left
	else:
		s.closet.stock.erase(id)
		s.closet.order.erase(id)
		seen(s,id)
		s.closet.active.erase(id)
		if s.closet.wear==id:s.closet.wear="c0"
	if info(id).kind=="chest":s.chests-=n
	_sync(s)

# Osobny generator dla lokalnych nagród. Dekoracje taśmy, dźwięki
# i liczba wyrenderowanych klatek nie zużywają losów z tej puli.
static var _rewards=RandomNumberGenerator.new()
const RECENT=8

static func _roll(weights:Array) -> int:
	var ticket=_rewards.randi_range(1,10000)
	for i in weights.size():
		ticket-=weights[i]
		if ticket<=0:return i
	return -1

static func preferred_box(s:Dictionary,subset:Dictionary={}) -> String:
	for id in ["festive","gold","silver","wood"]+items(2):
		if (subset.is_empty() or subset.has(id)) and count(s,id)>0:return id
	return "wood"

static func unseal(s:Dictionary,id:String) -> Dictionary:
	if id not in items(2) or count(s,id)<=0:return {}
	var collections=sets_for(id)
	if collections.is_empty():return {}
	# Sto procent na jeden relikt. Drugi, niezależny los daje strój
	# w 100 przypadkach na 10 000. Motyw wybieramy osobno dla obu.
	var rank=_roll(weights(id))
	var extra=_roll(EXTRA)
	var theme=collections[_rewards.randi_range(0,collections.size()-1)]
	var prizes=["r%d%d"%[theme,rank]]
	if extra>=0:
		var skin_theme=collections[_rewards.randi_range(0,collections.size()-1)]
		prizes.append("s%02d"%(skin_theme*4+extra))
	var personal=bound(s,id)>0
	var fresh=prizes.filter(func(prize):return count(s,prize)==0)
	_consume(s,id,1)
	s.opened+=1
	for prize in prizes:grant(s,prize,1,true,personal)
	var outcome={"source":id,"prizes":prizes,"rank":rank,"bound":personal,"new_items":fresh}
	var history:Array=s.closet.get("history",[])
	history.push_front(outcome.duplicate(true))
	history.resize(mini(RECENT,history.size()))
	s.closet.history=history
	return outcome

static func melt(s:Dictionary,picks:Dictionary) -> Dictionary:
	var tier=-1
	var total=0
	for id in picks:
		var n=picks[id]
		if not id is String or id not in items(0) or not n is int or n<1 or n>10 or n>available(s,id):return {}
		var rank=info(id).rank
		if rank==5 or (tier!=-1 and tier!=rank):return {}
		tier=rank
		total+=n
	if total!=10:return {}
	var personal=picks.keys().any(func(id):return bound(s,id)>0)
	for id in picks:_consume(s,id,picks[id])
	var prizes=[]
	if randi_range(0,1)==1:
		prizes.append(ranks[tier+1].pick_random())
		grant(s,prizes[0],1,true,personal)
	return {"source":"forge","prizes":prizes,"rank":tier+1,"bound":personal}

static func effects(active:Array,out:Dictionary):
	for id in active:
		var row=info(id)
		var k=row.stat
		if k in ["lift","power","speed","fuel","pay"]:out[k]+=row.value/100.0
		elif k in ["drag","gravity"]:out[k]=out.get(k,1.0)*(1.0-row.value/100.0)
		elif k=="thrust":out[k]=out.get(k,1.0)+row.value/100.0
		elif k=="bounce":out[k]=out.get(k,0)+row.value

static func extra_pay(s:Dictionary,r:Dictionary,active:Array) -> int:
	var units={"alt":floori(r.altitude/100.0),"flip":r.get("spins",0),"skip":r.get("skips",0),
		"hit":r.get("hits",0),"record":int(r.get("new_record",false)),
		"dry":int(r.distance>=500 and not r.get("boosted",false)),
		"reserve":int(r.distance>=1000 and r.fuel>=.25 and s.gear[2]!=0)}
	var cash=0
	for id in active:
		var row=info(id)
		cash+=units.get(row.stat,0)*row.value
	return cash

static func milestone(s:Dictionary,medals:int,challenges:int) -> int:
	if s.badges.size()>medals:reward(s,"silver")
	if s.trials.size()>challenges:reward(s,"wood")
	return int(s.badges.size()>medals)+int(s.trials.size()>challenges)

static func event(s:Dictionary,key:String,tournament=false) -> bool:
	# Bilety wyłącznie do lokalnych wydarzeń. Zewnętrzny grant obsługuje serwer.
	if key.is_empty() or key in s.closet.awards:return false
	s.closet.awards.append(key)
	reward(s,"gold" if tournament else (SEASON if season_active() else "silver"))
	return true

static func settle(s:Dictionary,r:Dictionary) -> int:
	var before=s.chests
	if r.boss:reward(s,"gold")
	elif r.get("hits",0)>0:reward(s,"silver")
	if r.distance>=1000:event(s,"week-"+str(week()))
	if r.get("new_record",false) and r.altitude>=1000:reward(s,"gold")
	return s.chests-before

static func week() -> int:
	return floori((Time.get_unix_time_from_system()+259200.0)/604800.0)
