extends SceneTree

const Catalog = preload("res://progression/Catalog.gd")

const Models=preload("res://render/GearModel.gd")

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
			check(bounds.encloses(Models.region(index)),item.id+" – poza atlasem")
			check(Models.FOOT_Y.has(item.id)==(slot==0),item.id+" – mocowanie na torze")
			check(Models.ENDS.has(item.id)==(item.art=="fan"),item.id+" – brak lub zbędna oś śmigła")
	check(ids.size()==64 and Models.cells.size()==65,"Katalog oraz złożona parasolka")
	check(Models.cells.get("parasol_folded")==Vector2i(3,13),"Parasolka po złożeniu")
	var u=Pilot.new()
	root.add_child(u)
	await process_frame
	var before=u.s.duplicate(true)
	var hovered=0
	for slot in 4:
		var items=Catalog.KIT[slot]
		for page in ceili(items.size()/3.0):
			u.last_page=page
			u.go("catalog",slot)
			var cards=get_models(u)
			check(cards.size()==1+mini(3,items.size()-page*3),"Liczba kart na stronie")
			var chosen=cards[0]
			for i in range(1,cards.size()):
				var card=cards[i]
				var item=items[3*page+i-1]
				check(card.model_id==item.id,"Identyfikator miniatury")
				card.get_parent().mouse_entered.emit()
				check(chosen.model_id==item.id,"Podgląd "+item.id)
				card.get_parent().mouse_exited.emit()
				check(chosen.model_id==u.gear(slot).id,"Powrót do założonej części")
				hovered+=1
	check(hovered==64 and before==u.s,"Podgląd zmienił ekwipunek lub stan konta")
	for kind in ["ready","work"]:
		u.go(kind)
		var icons=get_models(u)
		check(icons.size()==4,kind+" – cztery miejsca")
		for i in mini(4,icons.size()):check(icons[i].model_id==u.gear(i).id,kind+" – część na swoim miejscu")
	u.free()
	await process_frame
	print("Modele • %d podglądów • %d kontroli • %d błędów" % [hovered,checks,errors])
	quit(1 if errors else 0)
