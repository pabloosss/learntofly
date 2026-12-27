extends Control

## Dziennik w kurniku. Po lewej zdjęcie pilota, po prawej trzy zakładki.
const Guide=preload("res://ui/RelicGuide.gd")
const UI=preload("res://ui/FarmUI.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Bird=preload("res://render/Costumes.gd")
const Loot=preload("res://progression/Loot.gd")
const TEAL=Color("#145b62")
const WOOD=Color("#9a482b")
const TABS=["Ekwipunek","Kampania","Załoga"]
var u
var page_rows
var pins=[]

func _draw():
	draw_rect(Rect2(0,0,1600,900),Color("#35173196"))
	for x in [171,479,798,1354]:
		draw_line(Vector2(x,0),Vector2(x,119),UI.INK,21,true)
		draw_line(Vector2(x,0),Vector2(x,119),Color("#ffb950"),10,true)

func setup(game,section:int):
	u=game
	UI.button(u,self,Rect2(38,33,157,66),u.hub_back,"Wróć",34,UI.HONEY)
	var slip=UI.panel(self,Rect2(69,131,479,699),UI.PAPER,21,7,9)
	slip.rotation_degrees=-2
	UI.label(u,slip,"Kurnik",Rect2(21,8,437,98),79,UI.INK,"marker")
	var photo=UI.panel(slip,Rect2(24,103,431,342),Color("#a3e6ee"),19,5,0)
	photo.draw.connect(func():
		for i in 12:
			var p=Vector2(215,166)
			var v=Vector2.from_angle(i*TAU/12)*161
			photo.draw_colored_polygon(PackedVector2Array([p,p+v,p+v.rotated(.23)]),Color("#fffce550"))
	)
	Bird.preview(u,photo,Rect2(44,0,340,330),u.s.closet.wear)
	var pin=UI.panel(photo,Rect2(51,286,329,61),UI.HONEY,11,4,4)
	pin.rotation_degrees=3
	UI.label(u,pin,Loot.info(u.s.closet.wear).name,Rect2(8,0,313,57),34,UI.INK,"marker")
	UI.label(u,slip,"Zapis %d    •    Poziom %d    •    Akt %s"%[u.save_slot+1,u.level(),"I" if u.s.act==1 else "II"],Rect2(23,466,433,49),30,TEAL)
	for i in 5:
		var action=u.locate_item.bind(u.s.closet.active[i]) if i<u.s.closet.active.size() else u.go.bind("locker",0)
		var b=UI.button(u,slip,Rect2(25+i*87,530,80,74),action,"",20,Color("#ebcca0"))
		if i<u.s.closet.active.size():
			var id=u.s.closet.active[i]
			Art.icon(u,b,id,Rect2(6,4,68,66))
			b.tooltip_text=Loot.info(id).name+"  •  "+Guide.headline(Loot.info(id))
		else:UI.label(u,b,"+",Rect2(0,0,80,74),46,WOOD)
	UI.button(u,slip,Rect2(70,622,339,57),u.go.bind("player"),"Karta pilota",31,UI.HONEY)
	UI.panel(self,Rect2(599,77,939,753),WOOD,25,8,10)
	UI.panel(self,Rect2(611,89,915,729),Color("#e9954d"),21,3,1)
	for i in 3:
		pins.append(UI.button(u,self,Rect2(637+292*i,115,278,75),_tab.bind(i),TABS[i],38))
	_tab(section)
	if u.s.motion:
		slip.rotation_degrees=-5
		slip.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(slip,"rotation_degrees",-2.,.32)

func _tab(section:int):
	u.hub_tab=section
	for k in 3:
		pins[k].add_theme_stylebox_override("normal",UI.plate(UI.HONEY if k==section else UI.PAPER))
	if is_instance_valid(page_rows):
		remove_child(page_rows)
		page_rows.queue_free()
	page_rows=Control.new()
	page_rows.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(page_rows)
	var s=u.s
	var rows=[
		[["Relikty","W locie   %d / 5   •   Przetapianie reliktów"%s.closet.active.size(),"r42","locker",0],
		["Garderoba","Przymierz stroje i kolory upierzenia","photo","locker",1],
		["Skrzynki","Do otwarcia   %d   •   Bez kluczy"%s.chests,"wood","cargo",0],
		["Kolekcje","Album znalezisk i pamiątek","cup","locker",4],
		["Sklep","Skrzynki i pakiety   •   Tryb testowy","shop","shop",0]],
		[["Akty i baza","Wybór wyprawy" if s.oasis_done else "Odblokuj po dotarciu do oazy","route","acts",0],
		["Osiągnięcia","Zdobyte medale   %d / 50"%s.badges.size(),"cup","medals",0],
		["Wyzwania","Zdobyte nagrody   %d"%s.trials.size(),"flag","challenges",0],
		["Statystyki","Rekordy i wyposażenie z najlepszego lotu","board","club",4],
		["Zmień zapis","Wybierz inną kampanię","player","saves",0]],
		[["Multiplayer","Pojedynek lub sieć lokalna","team","team",0],
		["Znajomi","Profile i rekordy graczy Steam","photo","club",0],
		["Rankingi","Świat, znajomi i tydzień","cup","club",1],
		["Rynek Steam","Dostępność handlu i wymiany","crate","market",0],
		["Ustawienia","Ekran, dźwięk, sterowanie i język","cog","settings",0]]
	][section]
	for i in rows.size():
		var a=rows[i]
		var b=UI.button(u,page_rows,Rect2(637,218+i*116,862,103),_open.bind(a[3],a[4]),"",30,UI.LIGHT)
		if a[2] in ["r42","wood"]:Art.icon(u,b,Loot.preferred_box(s) if a[2]=="wood" else a[2],Rect2(13,5,106,92))
		else:u.pic(b,a[2],Rect2(22,12,86,79))
		UI.label(u,b,a[0],Rect2(131,2,622,59),39,UI.INK,"marker","left")
		UI.label(u,b,a[1],Rect2(131,55,631,40),27,TEAL,"body","left")
		UI.label(u,b,"›",Rect2(767,0,78,94),61,WOOD)
		if u.s.motion:
			var x=b.position.x
			b.position.x+=13
			b.create_tween().set_trans(Tween.TRANS_SINE).tween_property(b,"position:x",x,.13+i*.025)

func _open(target:String,arg:int):
	if target=="acts" and not u.s.oasis_done:
		u.note("Pokonaj Faraona i doleć do oazy, żeby otworzyć wybór aktu.")
	elif target=="saves":u._show_slots()
	else:u.go(target,arg)
