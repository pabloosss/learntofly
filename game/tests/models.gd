extends SceneTree

const Catalog = preload("res://progression/Catalog.gd")

const Models=preload("res://render/GearModel.gd")
const Workshop=preload("res://ui/Workshop.gd")

# Kolejność listy na farmie, niezależna od indeksów zapisu.
const LOAD_PAGES = [
	["none_load", "parasol", "spring"],
	["can"],
	["cornbag", "potato", "brick"],
	["anvil", "diesel", "meteor"],
	["omega_load"],
	["pow", "bomb"]
]

class Pilot extends "res://Main.gd":
	func _ready():
		saving=false
		s=initial()
		meta.setup(self)
		progress.setup(s)
		s.motion=false
		s.audio=false
		set_physics_process(false)
		go("work")

var errors=0
var checks=0

func check(passed,why):
	checks+=1
	if not passed:
		errors+=1
		if errors<=8:push_error(why)

func _initialize():
	run.call_deferred()

func get_models(n):
	var found=[]
	if n is Models:found.append(n)
	for child in n.get_children():
		found.append_array(get_models(child))
	return found

func run():
	Models.prepare()
	var ids=[]
	for slot in 4:
		var texture=Models.ATLASES[slot]
		var bounds=Rect2(Vector2.ZERO,texture.get_size())
		var items=Catalog.KIT[slot]
		for index in items.size():
			var item=items[index]
			check(item.id not in ids,item.id+" – powtórzone ID")
			ids.append(item.id)
			check(Models.cells.get(item.id)==Vector2i(slot,index),item.id+" – inna karta")
			if slot == 0:
				var density = texture.get_width() / 1760.0
				for part in Models.Vehicles.Layout.PARTS[item.id]:
					var src: Rect2 = part[1]
					check(bounds.encloses(Rect2(src.position*density,src.size*density)),item.id+" – warstwa poza atlasem")
			else:
				check(bounds.encloses(Models.region(index)),item.id+" – poza atlasem")
			check(Models.FOOT_Y.has(item.id)==(slot==0),item.id+" – mocowanie na torze")
			check(Models.ENDS.has(item.id)==(item.art=="fan"),item.id+" – brak lub zbędna oś śmigła")
	check(ids.size()==67 and Models.cells.size()==68,"Katalog oraz złożona parasolka")
	check(Models.cells.get("parasol_folded")==Vector2i(3,13),"Parasolka po złożeniu")
	var u=Pilot.new()
	root.add_child(u)
	await process_frame
	var before=u.s.duplicate(true)
	var hovered=0
	for slot in 4:
		u.go("catalog",slot)
		var rows=u.find_children("Model*","Button",true,false)
		check(rows.size()==Catalog.KIT[slot].size(),"Liczba pozycji na liście, sekcja %d"%slot)
		var order=[]
		for row in rows:order.append(Catalog.KIT[slot][int(row.name.trim_prefix("Model"))].id)
		if slot==1:
			var ranks=order.map(func(id):
				var item=Catalog.KIT[1].filter(func(row):return row.id==id)[0]
				return [Workshop.group(1,item),item.price]
			)
			var sorted=ranks.duplicate()
			sorted.sort()
			check(ranks==sorted and order[0]=="napkin","Skrzydła według grup i ceny")
		if slot==3:check(order==LOAD_PAGES.reduce(func(all,page):return all+page,[]),"Kolejność gadżetów")
		for i in rows.size():
			var card=get_models(rows[i])
			check(card.size()==1 and card[0].model_id==order[i],"Miniatura "+order[i])
			rows[i].mouse_entered.emit()
			check(u.barn_scene.rig._parts()[slot]==order[i],"Przymiarka "+order[i])
			hovered+=1
	check(hovered==ids.size() and before==u.s,"Podgląd zmienił ekwipunek lub stan konta")
	u.go("work")
	check(u.barn_scene.rig._parts()==range(4).map(func(i):return u.gear(i).id),"Przymiarka została po wyjściu z listy")
	u.go("catalog",1)
	u.s.cash=5100
	var mixer=Catalog.KIT[1].find_custom(func(item):return item.id=="mixer")
	u.go("catalog",1)
	for row in u.find_children("Model%d"%mixer,"Button",true,false):row.get_meta("accept").call()
	check(u.gear(1).id=="mixer" and u.s.cash==0 and u.page=="catalog","Zakup śmigłowca wprost z listy")
	u.go("work")
	var icons=get_models(u)
	check(icons.size()==4,"Warsztat – cztery miejsca")
	for i in mini(4,icons.size()):check(icons[i].model_id==u.gear(i).id,"Warsztat – część na swoim miejscu")
	u.free()
	await process_frame
	print("Modele • %d podglądów • %d kontroli • %d błędów" % [hovered,checks,errors])
	quit(1 if errors else 0)
