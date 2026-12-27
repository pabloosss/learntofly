extends RefCounted

const Gear = preload("res://progression/PolarGear.gd")
const Equipment = preload("res://progression/Equipment.gd")
const Acts = preload("res://progression/Acts.gd")

# Indeksy rodziców w stałym porządku zapisu. Na przykład w skrzydłach
# od latawca można iść do wiatraczka albo parasola. Omega pozostaje opcjonalna.
const PARENT = [
	[-1,0,1,1,2,3,5,4,13,8,14,15,11,7,9,10],
	[-1,0,1,2,2,3,4,6,5,7,9,8,10,11,12,13,14,16,17],
	[-1,0,1,1,3,2,4,4,5,6,7,8,9,10,11,12,13,14,16],
	[-1,0,0,1,2,3,4,6,5,8,7,9,11]
]
const NAMES = [
	["Ślizgi", "Lekka rama", "Owiewka", "Wyrzutnik"],
	["Dźwigar", "Poszycie", "Lotki", "Profil polarny"],
	["Przewód", "Zbiornik", "Wtryskiwacz", "Dysza"],
	["Zaczep", "Wzmocnienie", "Linka", "Amortyzator"]
]
const STATS = [
	["speed","speed","drag","speed"],
	["lift","lift","drag","lift"],
	["fuel","fuel","thrust","thrust"],
	["power","power","drag","power"]
]
const LABEL = {"speed":"prędkości","power":"siły","drag":"oporu","thrust":"ciągu","lift":"nośności","fuel":"paliwa"}
const BASE = [[5,7,5,9],[7,10,8,12],[8,12,6,9],[10,14,4,15]]

func tier(slot: int,index: int) -> int:
	var level = 1
	while index > 0:
		index = PARENT[slot][index]
		level += 1
	return level

func _stat(slot: int,index: int,n: int) -> String:
	if slot==2 and index==0:return ["drag","lift","speed","power"][n]
	return STATS[slot][n]

func _value(slot: int,index: int,n: int) -> int:
	if slot==2 and index==0:return [3,4,3,7][n]
	return BASE[slot][n] + (tier(slot,index)-1) * (2 if slot==1 and n!=2 else 1)

func _state(lab: Dictionary,key: String,ready: bool,owned: bool) -> String:
	if owned:return "owned"
	if key in lab.plans:return "buy"
	return "research" if ready else "blocked"

func page(u,slot: int,index: int) -> Dictionary:
	var lab: Dictionary = u.s.lab
	var item = Gear.KIT[slot][index]
	var origin: int = PARENT[slot][index]
	var id: String = item.id
	var parent_id = Gear.KIT[slot][maxi(0,origin)].id
	var owned = id in u.s.owned
	var unlocked = origin < 0 or Gear.module_key(parent_id,1) in lab.plans
	var level = tier(slot,index)
	var cost = 6 + level * level * 2
	var part = {"pn":lab.pn.get(parent_id,0),"cost":cost,"price":item.price,
		"state":_state(lab,id,unlocked,owned)}
	var children = []
	for i in PARENT[slot].size():
		if PARENT[slot][i] == index:children.append(i)
	var nodes = []
	for i in 4:
		var key = Gear.module_key(id,i)
		var prev = Gear.module_key(id,i-1)
		var ready = owned and (i%2 == 0 or prev in lab.plans)
		var stat = _stat(slot,index,i)
		var amount = _value(slot,index,i)
		var effect = ("−" if stat=="drag" else "+") + "%d%% %s" % [amount,LABEL[stat]]
		var title = NAMES[slot][i]
		if id=="none_boost":title=["Osłona","Lekki stelaż","Prowadnica","Wzmocnienie"][i]
		if slot==0 and id not in ["plank","sled","ski"] and i==0:title="Łożyska"
		if item.has("prop"):title=["Łopaty","Przekładnia","Stabilizator","Wirnik"][i]
		var price = roundi((18 + item.price * .14) * [1.0,1.3,1.4,1.8][i])
		nodes.append({"name":title,"tier":level+1+i%2,"effect":effect,"price":price,
			"cost":roundi(cost*[.65,.85,.85,1.15][i]), "state":_state(lab,key,ready,key in lab.fitted)})
	return {"tier":level,"parent":origin,"children":children,"owned":owned,
		"locked":Equipment.locked(item,u.progress.omega(u.s)), "studied":id in lab.plans or owned,
		"pn":lab.pn.get(id,0),"free":lab.free,"nodes":nodes,"part":part}

func act(u,slot: int,index: int,n: int) -> String:
	var data = page(u,slot,index)
	if data.locked:return "Odblokuj katalog Omega w sklepie bonusowym."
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
				Equipment.equip(s,slot,index,u.progress.omega(s))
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
	for i in 4:
		if (bits & (1<<i))==0:continue
		var stat = _stat(slot,index,i)
		var bonus = _value(slot,index,i) / 100.0
		if stat=="drag":mods.drag*=1.0-bonus
		else:mods[stat]+=bonus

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
