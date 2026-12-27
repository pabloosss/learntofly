extends SceneTree

## Korzystamy z publicznych operacji przystani, bez modyfikacji zapisu gracza.
const Gear = preload("res://progression/PolarGear.gd")
const Slots = preload("res://saves/SaveSlots.gd")
const Acts = preload("res://progression/Acts.gd")
const Cards = preload("res://ui/ResearchCards.gd")
const Lab = preload("res://progression/Research.gd")
const Equipment = preload("res://progression/Equipment.gd")
var s := Slots.initial()
var pending_pose := ""
var lab := Lab.new()
var failures := 0
var count := 0

func money(value):
	return str(value)

func check(ok, reason: String):
	if not ok:
		push_error(reason)
		failures += 1

func _initialize():
	Acts.setup(s,Slots.initial())
	s.day = 19
	s.cash = 123
	s.kills = [0,0,0]
	var farm = Acts.camp(s).duplicate(true)
	Acts.travel(s,2)
	check(s.act == 1, "Przejście bez odblokowania oazy")
	s.oasis_done = true
	Acts.travel(s,2)
	check(s.day == 1 and s.cash == 0, "Pierwsza wizyta w przystani")
	check(Equipment.equip(s,0,1,false) == Equipment.Purchase.NEED_RESEARCH, "Pominięte wymagania badań")
	var r = {"raw":100, "boss":false}
	lab.settle(s,r)
	check(r.pn == 13 and r.free_pn == 2 and s.lab.pn.size() == 4, "PN za pierwszy lot")
	var unchanged = s.duplicate(true)
	for args in [[0,0,1], [0,1,-1], [-1,0,0], [3,0,9], [0,99,-1]]:
		check(not lab.act(self,args[0],args[1],args[2]).is_empty(), "Dostęp do zablokowanego węzła")
	check(s == unchanged, "Odmowa zmieniła stan")
	s.lab.pn.plank = 3
	var first = Cards.page(s,0,0).nodes[0]
	check(first.cost == 5 and first.price == 18, "Pierwszy moduł")
	check(lab.act(self,0,0,0).is_empty() and s.lab.free == 0 and s.lab.pn.plank == 0, "Własne PN przed wolnymi")
	check(not lab.act(self,0,0,0).is_empty() and s.lab.fitted.is_empty(), "Zakup bez gotówki")
	s.cash = 100000000
	s.lab.free = 10000000
	for slot in Gear.KIT.size():
		var seen := {}
		visit(slot,0,seen)
		check(seen.size() == Gear.KIT[slot].size(), "Nieosiągalna konstrukcja w grupie %d" % slot)
	check(count == 73 and s.lab.fitted.size() == 657, "Niepełny katalog przystani")
	var port = Acts.camp(s).duplicate(true)
	Acts.travel(s,1)
	check(Acts.camp(s) == farm, "Modyfikacja farmy w przystani")
	check(not lab.act(self,0,0,0).is_empty(), "Zakup modułu w Akcie I")
	Acts.travel(s,2)
	check(Acts.camp(s) == port and Slots.valid(bytes_to_var(var_to_bytes(s))), "Powrót do przystani lub zapis")
	print("Badania • modele ", count, " • moduły ",s.lab.fitted.size()," • błędy ",failures)
	quit(1 if failures else 0)

func visit(slot:int, index:int, seen:Dictionary):
	if seen.has(index):
		check(false, "Pętla w badaniach")
		return
	seen[index] = true
	count += 1
	var d = Cards.page(s,slot,index)
	var item = Gear.KIT[slot][index]
	var before = s.cash
	if not d.owned:
		check(d.part.state == "research", "Model nie został odblokowany po zbadaniu poprzednika")
		check(lab.act(self,slot,index,-1).is_empty(), "Badanie modelu")
	check(lab.act(self,slot,index,-1).is_empty(), "Montaż modelu")
	check(s.cash == before - (0 if d.owned else item.price) and s.gear[slot] == index, "Koszt modelu")
	d = Cards.page(s,slot,index)
	for line in d.branches:
		for n in line:
			var key = Gear.module_key(item.id,n)
			var cash = s.cash
			var points = s.lab.free + s.lab.pn.get(item.id,0)
			if key not in s.lab.plans:
				check(lab.act(self,slot,index,n).is_empty(), "Badanie " + key)
				check(points - d.nodes[n].cost == s.lab.free + s.lab.pn.get(item.id,0), "Koszt PN " + key)
			check(lab.act(self,slot,index,n).is_empty(), "Montaż " + key)
			check(not lab.act(self,slot,index,n).is_empty(), "Ponowny montaż " + key)
			check(s.cash == cash - d.nodes[n].price, "Koszt montażu " + key)
	check(Gear.mask(s,item.id) == 511, "Brak jednego z dziewięciu modułów")
	for child in d.children:
		visit(slot,child,seen)
