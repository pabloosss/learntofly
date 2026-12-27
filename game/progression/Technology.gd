extends RefCounted

## Stałe drzewo technologii. Pozycja modelu i klucze modułów są częścią zapisu v1.
## Pamięć podręczna przechowuje tylko definicje, nigdy dane konkretnego pilota.
const Gear = preload("res://progression/PolarGear.gd")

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
const STATS=[
	["speed","speed","drag","speed","speed","drag","power","power","power"],
	["lift","lift","drag","lift","lift","drag","speed","fuel","speed"],
	["fuel","fuel","thrust","thrust","fuel","thrust","drag","fuel","thrust"],
	["power","power","drag","power","power","lift","fuel","drag","fuel"]
]
const BASE=[[5,7,5,9,6,5,4,6,8],[7,10,8,12,7,5,3,6,5],[8,12,6,9,8,6,4,5,6],[10,14,4,15,9,6,4,3,7]]
const PRICES=[1.,1.3,1.4,1.8,2.,2.2,1.1,1.6,2.1]
const POINTS=[.65,.85,.85,1.15,1.25,1.4,.75,1.,1.3]

static func _tier(slot:int,index:int)->int:
	var level=1
	while index>0:
		index=LINK[slot][index][0]
		level+=1
	return level

static func stat(slot:int,index:int,n:int)->String:
	if slot==2 and index==0:return ["drag","lift","speed","power","lift","power","drag","speed","power"][n]
	if slot==1 and n==7 and not Gear.KIT[slot][index].has("prop"):return "drag"
	return STATS[slot][n]

static func value(slot:int,index:int,n:int)->int:
	if slot==2 and index==0:return [3,4,3,7,4,6,3,3,4][n]
	var level=_tier(slot,index)
	if n<4 and index<ORIGINAL[slot].size():level=ORIGINAL[slot][index]
	var extra=(level-1)*(2 if slot==1 and n!=2 else 1) if n<4 else floori((level-1)*.5)
	return BASE[slot][n]+extra

static var _models: Dictionary = {}

static func model(slot: int, index: int) -> Dictionary:
	var addr = Vector2i(slot,index)
	if _models.has(addr):
		return _models[addr]
	var item = Gear.KIT[slot][index]
	var origin: int = LINK[slot][index][0]
	var required: int = LINK[slot][index][1]
	var parent_id = Gear.KIT[slot][maxi(0,origin)].id
	var level = _tier(slot,index)
	var cost = 6 + level * level * 2
	var children = []
	for i in LINK[slot].size():
		if LINK[slot][i][0] == index:
			children.append(i)
	var nodes = []
	nodes.resize(Gear.MODULE_COUNT)
	for row in BRANCHES.size():
		var previous = -1
		for col in BRANCHES[row].size():
			var n = BRANCHES[row][col]
			nodes[n] = {
				"key": Gear.module_key(item.id,n), "prev": previous,
				"branch": row, "tier": level+col+1,
				"price": roundi((18+item.price*.14)*PRICES[n]),
				"cost": roundi(cost*POINTS[n]),
				"stat": stat(slot,index,n), "bonus": value(slot,index,n)
			}
			previous = n
	var definition = {
		"id": item.id, "parent": origin, "parent_id": parent_id, "required": required,
		"unlock": Gear.module_key(parent_id,required) if origin >= 0 else "",
		"tier": level, "cost": cost, "price": item.price, "nodes": nodes, "children": children
	}
	_models[addr] = definition
	return definition

## Podgląd i zakup zawsze odczytują stan z bieżącego warsztatu.
static func status(s: Dictionary, spec: Dictionary, n: int) -> String:
	var plans = s.lab.plans
	var owned = spec.id in s.owned
	if n < 0:
		if owned: return "owned"
		if spec.id in plans: return "buy"
		return "research" if spec.parent < 0 or spec.unlock in plans else "blocked"
	var node = spec.nodes[n]
	if node.key in s.lab.fitted: return "owned"
	if node.key in plans: return "buy"
	var ready = owned and (node.prev < 0 or spec.nodes[node.prev].key in plans)
	return "research" if ready else "blocked"

static func part(s: Dictionary, spec: Dictionary) -> Dictionary:
	return {
		"pn": s.lab.pn.get(spec.parent_id,0), "cost": spec.cost,
		"price": spec.price, "state": status(s,spec,-1)
	}
