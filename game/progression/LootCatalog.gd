extends RefCounted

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

# Wspólna skala dla liczb na kartach i progów losowania. Wagi stroju
# sumują się tylko do 100 z 10 000. Reszta oznacza brak drugiej nagrody.
const TICKETS = 10000

static func ticket_rank(table: Array, ticket: int) -> int:
	for rank in table.size():
		ticket -= table[rank]
		if ticket <= 0:
			return rank
	return -1

static func odds(id: String, i: int, collections: int = 1) -> String:
	var points = weights(id)[i] if i < RARITY.size() else EXTRA[i - RARITY.size()]
	var format = "%.2f%%" if points % collections == 0 else "≈ %.5f%%"
	return (format % (points * 100.0 / (TICKETS * collections))).replace(".", ",")
