extends "res://ui/KitPage.gd"

## Zawartość skrzynki z pełnymi szansami oraz wymiana na Steam.
var id := ""
var pane: Control

func setup(game, _arg: int) -> void:
	u = game
	UI.button(u,self,Rect2(28,104,176,54),u.leave_offer,"‹  Wróć",28).name = "Back"
	pane = layer()
	if u.page=="market":
		UI.label(u,self,"Rynek Steam",Rect2(226,98,700,64),48,UI.HONEY,"marker","left")
		_market()
		u.shell.hints([["move","wybór"],["accept","zatwierdź"],["back","wróć"]])
		return
	id = u.offered
	UI.label(u,self,Loot.info(id).name,Rect2(226,98,700,64),48,UI.HONEY,"marker","left")
	_box()
	_items(u.offer_set)
	u.shell.hints([["accept","otwórz"],["sub","zestaw"],["back","wróć"]])

func _box() -> void:
	var p = UI.panel(self,Rect2(1184,182,389,646),UI.PAPER,18,5,5)
	Art.icon(u,p,id,Rect2(55,22,280,190))
	var remote = u.remote_box!=""
	var n = Loot.count(u.s,id) if not remote else u.platform.inventory().get(u.remote_box,{}).get("quantity",0)
	UI.label(u,p,("Steam  ×%d" if remote else "Masz  ×%d")%n,Rect2(16,220,357,52),36,UI.INK,"marker")
	var way = "Dostajesz ją za cele, medale, wyzwania i czas gry."
	if id==Loot.SEASON:way = "Dostajesz ją za pierwszy lot na 1 km w każdym tygodniu wydarzenia."
	elif id not in Loot.STANDARD:way = "Skrzynka z poprzedniej wersji gry."
	UI.text_block(u,p,way,Rect2(26,278,337,92),24,UI.TEAL,"center")
	if not remote and Loot.bound(u.s,id)>0:UI.text_block(u,p,"Nagroda zostanie na Twoim profilu. Nie wymienisz jej na Steam.",Rect2(26,374,337,70),21,UI.GREY,"center")
	if n>0:
		var b = UI.button(u,p,Rect2(26,458,337,78),u.unseal.bind(id),"Otwórz 1",36,UI.HONEY)
		b.name = "Open"
		b.set_meta("nav_start",true)
	else:UI.label(u,p,"Nie masz tej skrzynki",Rect2(16,466,357,56),27,UI.GREY)
	UI.button(u,p,Rect2(26,552,337,66),u.go.bind("cargo"),"Moje skrzynki",28).name = "Mine"

func accept() -> void:
	if u.page=="offer":u.unseal(id)

func sub_step(n: int) -> void:
	if u.page=="offer":_items(u.offer_set+n)

func _items(index: int) -> void:
	wipe(pane)
	var sets = Loot.sets_for(id)
	index = posmod(index,sets.size())
	u.offer_set = index
	var p = UI.panel(pane,Rect2(28,182,1132,646),UI.PAPER,18,5,5)
	if sets.size()>1:
		for k in sets.size():
			UI.button(u,p,Rect2(16+158*k,14,150,56),_items.bind(k),Loot.THEME[sets[k]],25,UI.HONEY if k==index else UI.SAND).name = "Set%d"%k
	else:UI.label(u,p,"Zestaw %s"%Loot.THEME[sets[0]],Rect2(20,12,1092,58),36,UI.INK,"marker")
	UI.label(u,p,"Zawsze jeden relikt",Rect2(20,74,540,44),29,UI.TEAL,"marker","left")
	UI.label(u,p,"Osobny los na strój   1%",Rect2(580,74,530,44),29,UI.TEAL,"marker","left")
	var list = Loot.pool(id).slice(index*10,index*10+10)
	for i in list.size():
		var item = Loot.info(list[i])
		var box = Rect2(16 if i<6 else 576,122+(i if i<6 else i-6)*85,540,78)
		var row = UI.panel(p,box,Loot.COLORS[item.rank].lerp(UI.LIGHT,.76),13,3,0)
		Art.icon(u,row,list[i],Rect2(8,3,76,72))
		UI.label(u,row,item.name,Rect2(92,2,300,42),27,UI.INK,"body","left")
		UI.label(u,row,Loot.RARITY[item.rank]+"   •   "+(Guide.headline(item) if i<6 else "Strój"),Rect2(92,39,330,32),21,UI.TEAL,"body","left")
		UI.label(u,row,Loot.odds(id,i,sets.size()),Rect2(398,2,130,42),23,UI.INK,"body","right")
		var n = Loot.count(u.s,list[i])
		UI.label(u,row,"Masz ×%d"%n if n else "Nie masz",Rect2(398,39,130,32),20,UI.GREY,"body","right")
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.tooltip_text = Guide.detail(item) if i<6 else item.desc
	var tip = "Każdy z %d zestawów ma równe szanse. Możesz trafić na duplikat."%sets.size() if sets.size()>1 else "Możesz trafić na duplikat."
	UI.text_block(u,p,tip+" Dziesięć duplikatów jednej rzadkości przetopisz w piecu.",Rect2(582,480,528,90),25,UI.INK,"center")

# --- Steam ---

func _select_remote(instance: String) -> void:
	u.trade_instance = instance
	u._navigate("market",0)

func _refresh_live() -> void:
	if is_inside_tree() and u.page=="market":u._navigate("market",0)

func _live(p: Panel, instance: String) -> void:
	var stock = u.platform.inventory()
	u.platform.refreshed.connect(_refresh_live)
	if stock.is_empty():
		UI.label(u,p,"Brak przedmiotów Steam",Rect2(20,230,1160,105),46,UI.TEAL,"marker")
		return
	var ids = stock.keys()
	var idx = maxi(0,ids.find(instance))
	var key = ids[idx]
	var item = Loot.info(stock[key].def)
	Art.icon(u,p,item.id,Rect2(80,48,339,235))
	UI.label(u,p,item.name,Rect2(20,300,460,72),41,UI.INK,"marker")
	UI.label(u,p,"Steam   •   %d / %d   •   ×%d"%[idx+1,ids.size(),stock[key].quantity],Rect2(30,385,447,52),29,UI.TEAL)
	if idx>0:UI.button(u,p,Rect2(38,470,207,67),_select_remote.bind(ids[idx-1]),"Wstecz",29)
	if idx+1<ids.size():UI.button(u,p,Rect2(259,470,207,67),_select_remote.bind(ids[idx+1]),"Dalej",29)
	var labels = {"equip":"Załóż","remove":"Zdejmij","open":"Otwórz • zobacz szanse","trade":"Wymień","list":"Wystaw na rynku Steam","market":"Zobacz na rynku Steam"}
	var y = 42
	for word in labels:
		if not u.platform.can(word,key):continue
		var cb = u.offer_remote.bind(item.id,key) if word=="open" else u.platform.request.bind(word,key)
		UI.button(u,p,Rect2(507,y,654,75),cb,labels[word],33,UI.HONEY)
		y += 98
	if y==42:UI.label(u,p,"Brak dostępnych operacji",Rect2(507,235,654,95),33,UI.TEAL)

func _market() -> void:
	var p = UI.panel(self,Rect2(200,190,1200,600),UI.PAPER,20,6,7)
	var item: String = u.trade_id
	var instance: String = u.trade_instance
	if u.platform.ready_for("inventory") and (item=="" or instance!=""):
		_live(p,instance)
		return
	var online = u.platform.ready_for("market")
	if item=="":Art.icon(u,p,"wood",Rect2(70,102,320,273))
	else:
		Art.icon(u,p,item,Rect2(61,71,333,319))
		UI.label(u,p,Loot.info(item).name,Rect2(36,408,383,79),36,UI.INK,"marker")
	UI.label(u,p,"Steam" if online else "Steam jest offline",Rect2(446,41,724,75),50,UI.INK,"marker","left")
	var reason = "To lokalny egzemplarz. Przedmioty z lokalnego zapisu nie mogą trafić na rynek."
	if online and instance!="":reason = "Wymianę i sprzedaż obsługuje wyłącznie Steam."
	elif not online:reason = "Handel w tej wersji jest wyłączony. Przedmioty z lokalnego zapisu nie mogą trafić na rynek."
	UI.text_block(u,p,reason,Rect2(446,125,712,125),29,UI.TEAL,"left")
	for i in 3:
		var word = ["trade","list","market"][i]
		var b = UI.button(u,p,Rect2(445,273+88*i,719,72),u.platform.request.bind(word,instance),["Wymień","Wystaw na rynku Steam","Zobacz na rynku Steam"][i],32,UI.HONEY)
		b.disabled = not u.platform.can(word,instance)
		if b.disabled:b.modulate = Color(1,1,1,.5)
