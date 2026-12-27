extends SceneTree

const Catalog = preload("res://progression/Catalog.gd")

const Models=preload("res://render/GearModel.gd")
const Workshop=preload("res://ui/Workshop.gd")

# Układ książki na farmie, niezależny od indeksów zapisu i sortowania w UI.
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
		var items=Catalog.KIT[slot].duplicate()
		if slot==0:
			items.sort_custom(func(a,b):return a.price<b.price)
		var order=Workshop.WING_ORDER if slot==1 else items.map(func(item):return item.id)
		var per_page=4 if slot==1 else 3
		var pages=LOAD_PAGES.size() if slot==3 else ceili(float(items.size())/per_page)
		for page in pages:
			var expected=LOAD_PAGES[page] if slot==3 else order.slice(page*per_page,(page+1)*per_page)
			u.last_page=page
			u.go("catalog",slot)
			var cards=get_models(u)
			check(cards.size()==1+expected.size(),"Liczba kart na stronie %d, sekcja %d"%[page,slot])
			if cards.size()!=1+expected.size():continue
			var chosen=cards[0]
			for i in range(1,cards.size()):
				var card=cards[i]
				var id=expected[i-1]
				check(card.model_id==id,"Identyfikator miniatury "+id)
				card.get_parent().mouse_entered.emit()
				check(chosen.model_id==id,"Podgląd "+id)
				card.get_parent().mouse_exited.emit()
				check(chosen.model_id==u.gear(slot).id,"Powrót do założonej części")
				hovered+=1
	check(hovered==ids.size() and before==u.s,"Podgląd zmienił ekwipunek lub stan konta")
	u.workshop._open_catalog(u,1)
	for button in u.find_children("*","Button",true,false):
		if button.text=="Wirniki":
			button.pressed.emit()
			break
	var rotors=get_models(u)
	check(u.last_page==3 and rotors.size()==5 and rotors[1].model_id=="mill","Skrót do wirników")
	u.s.cash=5100
	if rotors.size()==5:rotors[4].get_parent().pressed.emit()
	check(u.gear(1).id=="mixer" and u.s.cash==0 and u.last_page==3,"Zakup śmigłowca z czwartej strony")
	u.go("work")
	u.workshop._open_catalog(u,1)
	check(u.last_page==3 and get_models(u)[0].model_id=="mixer","Powrót do założonego wirnika")
	for button in u.find_children("*","Button",true,false):
		if button.text=="Szybowce":
			button.pressed.emit()
			break
	check(u.last_page==0 and get_models(u)[1].model_id=="napkin","Skrót do szybowców")
	for kind in ["ready","work"]:
		u.go(kind)
		var icons=get_models(u)
		check(icons.size()==4,kind+" – cztery miejsca")
		for i in mini(4,icons.size()):check(icons[i].model_id==u.gear(i).id,kind+" – część na swoim miejscu")
	u.free()
	await process_frame
	print("Modele • %d podglądów • %d kontroli • %d błędów" % [hovered,checks,errors])
	quit(1 if errors else 0)
