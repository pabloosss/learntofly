extends RefCounted

const Gear = preload("res://progression/PolarGear.gd")
const Equipment = preload("res://progression/Equipment.gd")
const Acts = preload("res://progression/Acts.gd")

const Tech = preload("res://progression/Technology.gd")

func offer(s: Dictionary, slot: int, index: int) -> Dictionary:
	return Tech.part(s, Tech.model(slot,index))

func act(u,slot: int,index: int,n: int) -> String:
	if u.s.act!=2 or slot < 0 or slot >= Gear.KIT.size() or index < 0 or index >= Gear.KIT[slot].size() or n< -1 or n>=Gear.MODULE_COUNT:
		return "Wybierz dostępny projekt w przystani."
	var spec = Tech.model(slot,index)
	var s: Dictionary = u.s
	var lab: Dictionary = s.lab
	var id: String = spec.id
	var action = spec if n<0 else spec.nodes[n]
	var status = Tech.status(s,spec,n)
	var key = id if n<0 else action.key
	match status:
		"blocked":return "Najpierw zbadaj poprzednią technologię i kup konstrukcję."
		"research":
			var source = spec.parent_id if n<0 else id
			var own = mini(lab.pn.get(source,0),action.cost)
			var delta = action.cost-own
			if delta > lab.free:
				return "Brakuje %d PN. Wykonaj lot ze sprzętem „%s”." % [delta-lab.free,Gear.KIT[slot][maxi(0,spec.parent) if n<0 else index].name]
			lab.pn[source] = lab.pn.get(source,0)-own
			lab.free -= delta
			lab.plans.append(key)
		"buy","owned":
			if status=="buy" and action.price>s.cash:
				return "Brakuje %s." % u.money(action.price-s.cash)
			if n<0:
				Equipment.equip(s,slot,index,false)
				u.pending_pose="equip%d"%slot
			elif status=="buy":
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
	var nodes = Tech.model(slot,index).nodes
	for i in nodes.size():
		if (bits & (1<<i))==0:continue
		var stat = nodes[i].stat
		var bonus = nodes[i].bonus / 100.0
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
