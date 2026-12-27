extends RefCounted

## Magazyn offline. Nie przyjmuje identyfikatorów instancji Steam.
## Jeden wpis na rzadkość w każdej puli. Wagi podano w setnych procenta.
const RARITY=["Pospolity","Niepospolity","Rzadki","Epicki","Legendarny","Mityczny"]
const COLORS=[Color("#a3abb4"),Color("#57c85b"),Color("#4a9eff"),Color("#b076f5"),Color("#ff962e"),Color("#f4474b")]
const WEIGHTS=[5000,3000,1400,500,90,10]
const EXTRA=[60,30,9,1]
const BOXES=["Skrzynia farmera","Skrzynia piracka","Skrzynia Krakena","Skarb Faraona","Skrzynia tropikalna","Skrzynia arktyczna","Skrzynia kosmiczna","Skrzynia sezonowa"]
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
	if k==2:groups[4].append(id)

static func _init_catalog():
	if not catalog.is_empty():return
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

static func pool(chest:String) -> Array:
	var row=info(chest)
	if row.get("kind")!="chest":return []
	var list=[]
	for rank in 6:list.append("r%d%d"%[row.set_id,rank])
	for j in 4:list.append("s%02d"%(row.set_id*4+j))
	return list

static func odds(i:int) -> String:
	var w=WEIGHTS[i] if i<6 else EXTRA[i-6]
	return ("%.2f%%"%(w/100.0)).replace(".",",")

static func count(s:Dictionary,id:String) -> int:
	if id=="heart":return s.hearts
	return s.closet.stock.get(id,0)

static func equipped(s:Dictionary,id:String) -> bool:
	return id in s.closet.active or s.closet.wear==id

static func available(s:Dictionary,id:String) -> int:
	return maxi(0,count(s,id)-int(equipped(s,id)))

static func seen(s:Dictionary,id:String):
	s.closet.fresh.erase(id)

static func grant(s:Dictionary,id:String,n:int=1,mark=true):
	if n<=0 or info(id).is_empty() or id=="heart":return
	s.closet.stock[id]=count(s,id)+n
	if mark:
		s.closet.fresh.erase(id)
		s.closet.fresh.append(id)
		s.closet.order.erase(id)
		s.closet.order.append(id)
	if info(id).kind=="chest":s.chests+=n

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

static func _roll(weights:Array) -> int:
	var ticket=randi_range(1,10000)
	for i in weights.size():
		ticket-=weights[i]
		if ticket<=0:return i
	return -1

static func unseal(s:Dictionary,id:String) -> Dictionary:
	var choices=pool(id)
	if choices.is_empty() or count(s,id)<=0:return {}
	_consume(s,id,1)
	s.opened+=1
	var prizes=[choices[_roll(WEIGHTS)]]
	var extra=_roll(EXTRA)
	if extra>=0:prizes.append(choices[6+extra])
	for prize in prizes:grant(s,prize)
	return {"source":id,"prizes":prizes,"rank":info(prizes[0]).rank}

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
	for id in picks:_consume(s,id,picks[id])
	var prizes=[]
	if randi_range(0,1)==1:
		prizes.append(ranks[tier+1].pick_random())
		grant(s,prizes[0])
	return {"source":"forge","prizes":prizes,"rank":tier+1}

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
	if s.badges.size()>medals:grant(s,"b3")
	if s.trials.size()>challenges:grant(s,"b4")
	return int(s.badges.size()>medals)+int(s.trials.size()>challenges)

static func event(s:Dictionary,key:String,tournament=false) -> bool:
	# Bilety wyłącznie do lokalnych wydarzeń. Zewnętrzny grant obsługuje serwer.
	if key.is_empty() or key in s.closet.awards:return false
	s.closet.awards.append(key)
	grant(s,"b6" if tournament else "b7")
	return true

static func settle(s:Dictionary,r:Dictionary,rate:int) -> int:
	var before=s.chests
	if r.get("airborne",r.duration)>0 and randi_range(1,100)<=rate:grant(s,"b5" if s.act==2 else "b0")
	if r.boss:grant(s,"b2")
	elif r.get("hits",0)>0:grant(s,"b1")
	# Sezonowa dostawa w poniedziałek UTC lub po pierwszym kwalifikującym się locie w tygodniu.
	if r.distance>=1000:event(s,"week-"+str(week()))
	if r.get("new_record",false) and r.altitude>=1000:grant(s,"b6")
	return s.chests-before

static func week() -> int:
	return floori((Time.get_unix_time_from_system()+259200.0)/604800.0)
