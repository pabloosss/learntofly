extends RefCounted

const Gear = preload("res://progression/PolarGear.gd")
const Equipment = preload("res://progression/Equipment.gd")
const Acts = preload("res://progression/Acts.gd")

# Każdy model ma osobne 3 linie. Numery 0–3 to istniejące klucze w pliku zapisu.
const BRANCHES=[[0,1,4],[2,3,5],[6,7,8]]
# [poprzedni model, końcowy moduł odblokowujący następcę].
# Kolejność odpowiada indeksom w katalogu, nie położeniu kafelków w drzewku.
const LINK=[
	[[-1,-1],[0,4],[1,4],[1,8],[2,5],[3,4],[5,8],[4,4],[6,8],[5,4],[13,4],[14,4],[10,5],[7,5],[9,4],[8,8]],
	[[-1,-1],[0,4],[1,4],[2,8],[2,4],[3,8],[4,4],[6,4],[5,8],[7,4],[6,5],[8,8],[9,4],[11,8],[10,5],[13,8],[12,4],[14,5],[16,5]],
	[[-1,-1],[0,4],[1,4],[1,5],[1,8],[2,4],[3,5],[4,8],[5,4],[6,5],[7,8],[8,4],[9,5],[10,8],[11,4],[12,5],[13,8],[14,4],[16,8]],
	[[-1,-1],[0,4],[0,5],[1,4],[2,4],[3,4],[0,8],[1,5],[5,4],[8,4],[7,4],[18,4],[11,4],[2,5],[13,5],[6,8],[15,8],[10,4],[9,4]]
]
# Zachowujemy siłę wcześniej kupionych części mimo skrócenia kilku linii.
const ORIGINAL=[
	[1,2,3,3,4,4,5,5,7,8,10,12,13,6,9,11],
	[1,2,3,4,4,5,5,6,6,7,8,7,9,8,10,9,11,12,13],
	[1,2,3,3,4,4,5,5,5,6,6,6,7,7,7,8,8,8,9],
	[1,2,2,3,3,4,4,5,5,6,6,7,8]
]
const LABELS=[
	["Rozpęd","Aerodynamika","Wytrzymałość"],
	["Szybowanie","Opływ","Napęd wirnika"],
	["Zapas energii","Ciąg","Chłodzenie"],
	["Uderzenie","Lot i zasięg","Zasilanie"]
]
const NAMES=[
	["Ślizgi","Lekka rama","Owiewka","Wyrzutnik","Napinacz","Dyfuzor","Zderzak","Resory","Stalowy przód"],
	["Dźwigar","Poszycie","Lotki","Profil polarny","Klapy","Końcówki","Piasta","Wał","Łożysko oporowe"],
	["Przewód","Zbiornik","Wtryskiwacz","Dysza","Ogniwo","Dopalanie","Wlot","Chłodnica","Turbosprężarka"],
	["Zaczep","Wzmocnienie","Linka","Amortyzator","Grot","Statecznik","Zawór","Filtr","Akumulator"]
]
const ICONS=[
	["Napinacz","Dyfuzor","Zderzak","Amortyzator","Wzmocnienie"],
	["Lotki","Dyfuzor","Łożyska","Przekładnia","Wirnik"],
	["Ogniwo","Dysza","Dyfuzor","Chłodnica","Przekładnia"],
	["Grot","Stabilizator","Przewód","Chłodnica","Ogniwo"]
]
const STATS=[
	["speed","speed","drag","speed","speed","drag","power","power","power"],
	["lift","lift","drag","lift","lift","drag","speed","fuel","speed"],
	["fuel","fuel","thrust","thrust","fuel","thrust","drag","fuel","thrust"],
	["power","power","drag","power","power","lift","fuel","drag","fuel"]
]
const LABEL={"speed":"prędkości","power":"siły","drag":"oporu","thrust":"ciągu","lift":"nośności","fuel":"paliwa"}
const BASE=[[5,7,5,9,6,5,4,6,8],[7,10,8,12,7,5,3,6,5],[8,12,6,9,8,6,4,5,6],[10,14,4,15,9,6,4,3,7]]
const PRICES=[1.,1.3,1.4,1.8,2.,2.2,1.1,1.6,2.1]
const POINTS=[.65,.85,.85,1.15,1.25,1.4,.75,1.,1.3]

func tier(slot:int,index:int)->int:
	var level=1
	while index>0:
		index=LINK[slot][index][0]
		level+=1
	return level

func _stat(slot:int,index:int,n:int)->String:
	if slot==2 and index==0:return ["drag","lift","speed","power","lift","power","drag","speed","power"][n]
	if slot==1 and n==7 and not Gear.KIT[slot][index].has("prop"):return "drag"
	return STATS[slot][n]

func _value(slot:int,index:int,n:int)->int:
	if slot==2 and index==0:return [3,4,3,7,4,6,3,3,4][n]
	var level=tier(slot,index)
	if n<4 and index<ORIGINAL[slot].size():level=ORIGINAL[slot][index]
	var extra=(level-1)*(2 if slot==1 and n!=2 else 1) if n<4 else floori((level-1)*.5)
	return BASE[slot][n]+extra

func _state(lab:Dictionary,key:String,ready:bool,owned:bool)->String:
	if owned:return "owned"
	if key in lab.plans:return "buy"
	return "research" if ready else "blocked"

func page(u,slot:int,index:int)->Dictionary:
	var lab:Dictionary=u.s.lab
	var item=Gear.KIT[slot][index]
	var origin:int=LINK[slot][index][0]
	var required:int=LINK[slot][index][1]
	var id:String=item.id
	var parent_id=Gear.KIT[slot][maxi(0,origin)].id
	var owned=id in u.s.owned
	var unlocked=origin<0 or Gear.module_key(parent_id,required) in lab.plans
	var level=tier(slot,index)
	var cost=6+level*level*2
	var part={"pn":lab.pn.get(parent_id,0),"cost":cost,"price":item.price,
		"state":_state(lab,id,unlocked,owned)}
	var children=[]
	for i in LINK[slot].size():
		if LINK[slot][i][0]==index:children.append(i)
	var names=NAMES[slot].duplicate()
	var labels=LABELS[slot].duplicate()
	if id=="none_boost":
		names=["Osłona","Lekki stelaż","Prowadnica","Wzmocnienie","Statecznik","Zderzak","Wlot","Radiator","Pancerz"]
		labels=["Lekka konstrukcja","Prowadzenie","Osłony"]
	if slot==0 and id not in ["plank","sled","ski"]:names[0]="Łożyska"
	if slot==1:
		if item.has("prop"):
			names=["Łopaty","Przekładnia","Stabilizator","Wirnik","Skok łopat","Końcówki","Piasta","Przewód","Łożysko oporowe"]
			labels[0]="Czas pracy"
		else:
			names[6]="Usztywnienie"
			names[7]="Żebra"
			names[8]="Ster wysokości"
			labels[2]="Prędkość"
	if slot==3:
		if item.id=="cornbag":labels[1]="Ładunki jednorazowe"
		if item.id in ["can","dewar","nitro"]:names[8]="Pompa paliwa"
		if item.id in ["parasol","spring","thermal","winglets"]:names[4]="Odbój"
	var nodes=[]
	nodes.resize(Gear.MODULE_COUNT)
	for row in BRANCHES.size():
		var prev=-1
		for col in BRANCHES[row].size():
			var i:int=BRANCHES[row][col]
			var key=Gear.module_key(id,i)
			var ready=owned and (prev<0 or Gear.module_key(id,prev) in lab.plans)
			var stat=_stat(slot,index,i)
			var effect=("−" if stat=="drag" else "+")+"%d%% %s"%[_value(slot,index,i),LABEL[stat]]
			var icon=names[i] if i<4 else ICONS[slot][i-4]
			nodes[i]={"name":names[i],"icon":icon,"prev":prev,"branch":row,"tier":level+col+1,
				"effect":effect,"price":roundi((18+item.price*.14)*PRICES[i]),
				"cost":roundi(cost*POINTS[i]),"state":_state(lab,key,ready,key in lab.fitted)}
			prev=i
	return {"tier":level,"parent":origin,"required":required,"children":children,"owned":owned,
		"locked":false,"studied":id in lab.plans or owned,"branches":BRANCHES,"labels":labels,
		"pn":lab.pn.get(id,0),"free":lab.free,"nodes":nodes,"part":part}

func act(u,slot: int,index: int,n: int) -> String:
	if u.s.act!=2 or slot not in range(Gear.KIT.size()) or index not in range(Gear.KIT[slot].size()) or n< -1 or n>=Gear.MODULE_COUNT:
		return "Wybierz dostępny projekt w przystani."
	var data = page(u,slot,index)
	var s: Dictionary = u.s
	var lab: Dictionary = s.lab
	var id: String = Gear.KIT[slot][index].id
	var action = data.part if n<0 else data.nodes[n]
	var key = id if n<0 else Gear.module_key(id,n)
	match action.state:
		"blocked":return "Najpierw zbadaj poprzednią technologię i kup konstrukcję."
		"research":
			var source = Gear.KIT[slot][data.parent].id if n<0 else id
			var own = mini(lab.pn.get(source,0),action.cost)
			var delta = action.cost-own
			if delta > lab.free:
				return "Brakuje %d PN. Wykonaj lot ze sprzętem „%s”." % [delta-lab.free,Gear.KIT[slot][data.parent if n<0 else index].name]
			lab.pn[source] = lab.pn.get(source,0)-own
			lab.free -= delta
			lab.plans.append(key)
		"buy","owned":
			if action.state=="buy" and action.price>s.cash:
				return "Brakuje %s." % u.money(action.price-s.cash)
			if n<0:
				Equipment.equip(s,slot,index,false)
				u.pending_pose="equip%d"%slot
			elif action.state=="buy":
				lab.fitted.append(key)
				s.cash-=action.price
			else:return "Moduł jest już zamontowany."
	return ""

func settle(s: Dictionary,r: Dictionary) -> void:
	# Wszystkie cztery stanowiska pracują już podczas pierwszej wyprawy.
	# Puste stanowiska zbierają PN na pierwszy napęd i ładunek.
	var lab: Dictionary = s.lab
	var rate = 1.0 + s.base_levels[5]*Acts.BASE[5][3]
	var award = maxi(1,roundi((6 + sqrt(maxf(0,r.raw)) * .7 + (12 if r.boss else 0)) * rate))
	var free = maxi(1,roundi(award*.18))
	for slot in 4:
		var id = Gear.KIT[slot][s.gear[slot]].id
		lab.pn[id] = lab.pn.get(id,0)+award
	lab.free+=free
	r.pn=award
	r.free_pn=free

# Wykres porównuje same moduły danej konstrukcji. Oba widoki dostają
# te same przyrosty, także gdy opór jest zmniejszany wielokrotnie.
func _apply(slot:int,index:int,bits:int,mods:Dictionary) -> void:
	for i in Gear.MODULE_COUNT:
		if (bits & (1<<i))==0:continue
		var stat = _stat(slot,index,i)
		var bonus = _value(slot,index,i) / 100.0
		if stat=="drag":mods.drag=mods.get("drag",1.)*(1.-bonus)
		else:mods[stat]=mods.get(stat,1.)+bonus

func preview(slot:int,index:int,bits:int) -> Dictionary:
	var values = {"speed":1.0,"power":1.0,"lift":1.0,"fuel":1.0,"thrust":1.0,"drag":1.0}
	_apply(slot,index,bits,values)
	for key in values:values[key]=roundi((values[key]-1.0)*100.0)
	return values

func effects(s: Dictionary,mods: Dictionary) -> void:
	var masks = {}
	for slot in 4:
		var index: int = s.gear[slot]
		var id = Gear.KIT[slot][index].id
		var bits = Gear.mask(s,id)
		masks[id]=bits
		_apply(slot,index,bits,mods)
	mods.mounts=masks
