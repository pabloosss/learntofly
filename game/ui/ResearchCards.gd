extends RefCounted

## Opisy do drzewka i karty modelu. Parametry i relacje należą do Technology.
const Tech = preload("res://progression/Technology.gd")
const Gear = preload("res://progression/PolarGear.gd")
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
const LABEL={"speed":"prędkości","power":"siły","drag":"oporu","thrust":"ciągu","lift":"nośności","fuel":"paliwa"}

static var _templates: Dictionary = {}

static func _template(slot: int, index: int, spec: Dictionary) -> Dictionary:
	if _templates.has(spec.id):
		return _templates[spec.id]
	var item = Gear.KIT[slot][index]
	var id = item.id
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
	var nodes = []
	for i in spec.nodes.size():
		var node = spec.nodes[i]
		var sign = "−" if node.stat == "drag" else "+"
		nodes.append({
			"name": names[i], "icon": names[i] if i<4 else ICONS[slot][i-4],
			"prev": node.prev, "branch": node.branch, "tier": node.tier,
			"effect": sign + "%d%% %s" % [node.bonus,LABEL[node.stat]],
			"price": node.price, "cost": node.cost
		})
	var template = {
		"tier": spec.tier, "parent": spec.parent, "required": spec.required,
		"children": spec.children, "branches": Tech.BRANCHES, "labels": labels, "nodes": nodes
	}
	_templates[id] = template
	return template

static func page(s: Dictionary, slot: int, index: int) -> Dictionary:
	var spec = Tech.model(slot,index)
	var card = _template(slot,index,spec).duplicate(true)
	card.owned = spec.id in s.owned
	card.studied = card.owned or spec.id in s.lab.plans
	card.pn = s.lab.pn.get(spec.id,0)
	card.free = s.lab.free
	card.part = Tech.part(s,spec)
	for i in spec.nodes.size():
		card.nodes[i].state = Tech.status(s,spec,i)
	return card
