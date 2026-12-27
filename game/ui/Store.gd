extends Control

const UI=preload("res://ui/FarmUI.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Loot=preload("res://progression/Loot.gd")
const Services=preload("res://platform/Services.gd")
const TEAL=Color("#125b62")
const DARK=Color("#48202a")
const WOOD=Color("#a64c24")
const MINT=Color("#8ce5a9")
const SOURCES=["Lot w Akcie I • 2%","Cel lub kontrakt","Pokonanie bossa","Nowe osiągnięcie","Ukończenie wyzwania","Akt II • lot 2% lub zadanie","Rekord dystansu na wys. 1 km","Pierwszy lot 1 km w tygodniu"]
var u
var modal
var current=""
var price_panel
var locked=false

func _draw():
	draw_rect(Rect2(0,0,1600,900),Color("#30152adf"))
	draw_rect(Rect2(0,0,1600,101),DARK)
	draw_rect(Rect2(0,95,1600,6),UI.INK)

func setup(game,section:int):
	u=game
	UI.button(u,self,Rect2(31,15,162,63),u.hub_back,"Wróć",34)
	var title="Sklep" if u.page=="shop" else "Rynek Steam"
	if u.page=="offer":
		current=u.offered
		title=Loot.info(current).name
	UI.label(u,self,title,Rect2(220,0,708,93),54,UI.HONEY,"marker","left")
	if u.page=="market":
		_market()
		return
	UI.label(u,self,"Symulacja zakupów  •  Bez opłat" if u.page=="shop" or u.shopping else ("Steam • Bez kluczy" if u.remote_box else "Skrzynki lokalne  •  Bez kluczy"),Rect2(934,11,626,73),32,MINT,"body","right")
	if u.page=="shop":_shop()
	else:_odds()

func _price(cents:int) -> String:
	return ("%d,%02d zł"%[floori(cents/100.0),cents%100])

func _shop():
	for i in 8:
		var id="b"+str(i)
		var b=UI.button(u,self,Rect2(44+(i%4)*381,135+floori(i/4.0)*308,363,283),u.offer.bind(id,true),"",28,UI.PAPER)
		var trim=Color(Art.TRIM[i])
		b.draw.connect(func():
			b.draw_style_box(UI.plate(trim.lerp(Color.WHITE,.43),8,0,0),Rect2(13,10,337,131))
			for x in [25,337]:b.draw_circle(Vector2(x,21),4,UI.INK)
		)
		Art.icon(u,b,id,Rect2(64,2,235,152))
		UI.label(u,b,Loot.BOXES[i],Rect2(12,143,339,51),37,UI.INK,"marker")
		UI.label(u,b,SOURCES[i],Rect2(11,190,341,34),24,TEAL)
		var price=UI.panel(b,Rect2(37,232,289,43),UI.HONEY,10,3,2)
		UI.label(u,price,"Szanse i pakiety   •   od "+_price(Services.COST[0]),Rect2(8,0,273,42),24)
		if u.s.motion:
			b.scale=Vector2.ONE*.94
			b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(b,"scale",Vector2.ONE,.15+i*.02)
	UI.label(u,self,"Każda skrzynka zawiera relikt. Dodatkowa szansa na strój wynosi 1%.",Rect2(54,742,1090,60),32,UI.LIGHT,"body","left")
	UI.label(u,self,"Ceny przykładowe. Przedmioty zostają w tym zapisie i nie podlegają wymianie.",Rect2(54,801,1090,50),27,UI.PAPER,"body","left")
	UI.button(u,self,Rect2(1182,764,344,79),u.go.bind("locker",2),"Moje skrzynki   •   "+str(u.s.chests),33,UI.HONEY)

func _odds():
	var items=Loot.pool(current)
	var box=Loot.info(current)
	var contents=UI.panel(self,Rect2(31,122,1001,740),UI.PAPER,21,6,6)
	UI.label(u,contents,"Jeden relikt   •   100%",Rect2(25,16,500,67),39,TEAL,"marker","left")
	UI.label(u,contents,"Dodatkowy strój   •   1%",Rect2(520,16,459,67),39,TEAL,"marker","left")
	for i in items.size():
		var id=items[i]
		var item=Loot.info(id)
		var x=22 if i<6 else 516
		var y=96+(i if i<6 else i-6)*104
		var row=UI.panel(contents,Rect2(x,y,463,95),Loot.COLORS[item.rank].lerp(UI.LIGHT,.79),13,3,0)
		Art.icon(u,row,id,Rect2(6,4,91,85))
		UI.label(u,row,item.name,Rect2(101,6,239,43),29,UI.INK,"body","left")
		UI.label(u,row,Loot.odds(i),Rect2(345,5,106,43),27,TEAL,"body","right")
		var d=item.desc if i<6 else ("Masz   ×%d"%Loot.count(u.s,id) if Loot.count(u.s,id) else "Brak w szafie")
		UI.label(u,row,Loot.RARITY[item.rank]+"   •   "+d,Rect2(101,49,350,34),23,WOOD,"body","left")
	UI.label(u,contents,"Bez dodatkowego stroju    99,00%",Rect2(521,525,449,58),30,TEAL)
	u.txt(contents,"Szanse dotyczą jednej skrzynki. Każde otwarcie losuje od nowa i może dać duplikat.",Rect2(531,594,426,110),26,"body",UI.INK,"center")
	var p=UI.panel(self,Rect2(1055,122,511,740),UI.PAPER,21,6,6)
	Art.icon(u,p,current,Rect2(83,7,345,222))
	UI.label(u,p,SOURCES[box.set_id],Rect2(20,227,471,53),29,TEAL)
	var remote=not u.remote_box.is_empty()
	var n=Loot.count(u.s,current) if not remote else u.platform.inventory().get(u.remote_box,{}).get("quantity",0)
	UI.label(u,p,("Steam   ×%d" if remote else "W szafce   ×%d")%n,Rect2(23,281,465,52),36,UI.INK,"marker")
	if u.shopping:
		price_panel=p
		_packs()
	else:
		u.txt(p,"Otwarcie zużyje jedną skrzynkę. Możesz ją też zachować na później.",Rect2(44,349,423,110),29,"body",TEAL,"center")
		if n>0:UI.button(u,p,Rect2(39,501,433,81),u.unseal.bind(current),"Otwórz",43,MINT)
		else:UI.label(u,p,"Brak skrzynki w tym zapisie",Rect2(28,509,455,60),30,WOOD)
		if not remote:UI.button(u,p,Rect2(39,610,433,75),u.offer.bind(current,true),"Zobacz pakiety",33,UI.HONEY)

func _packs():
	for j in 3:
		var n=Services.PACKS[j]
		UI.button(u,price_panel,Rect2(34,354+j*78,443,65),_confirm.bind(n),("1 skrzynka    •    "+_price(Services.COST[j])) if n==1 else ("Pakiet ×%d    •    %s"%[n,_price(Services.COST[j])]),33,UI.HONEY)
	u.txt(price_panel,"Tryb testowy. Nie wydajesz pieniędzy. Przedmioty są lokalne i nie można ich sprzedać.",Rect2(43,598,425,108),26,"body",TEAL,"center")

func _confirm(n:int):
	if is_instance_valid(modal):return
	var order=u.platform.quote(current,n)
	modal=UI.panel(self,Rect2(0,0,1600,900),Color("#1a0918c9"),0,0,0)
	modal.mouse_filter=Control.MOUSE_FILTER_STOP
	var p=UI.panel(modal,Rect2(402,215,796,470),UI.PAPER,24,7,9)
	UI.label(u,p,"Zakup testowy",Rect2(30,18,736,80),59,TEAL,"marker")
	UI.label(u,p,Loot.info(current).name+"    ×%d"%n,Rect2(35,104,726,60),39)
	UI.label(u,p,"Cena przykładowa    "+_price(order.amount)+"     •     Do zapłaty    0,00 zł",Rect2(34,170,728,56),32,WOOD)
	u.txt(p,"Każda skrzynka daje jeden relikt i 1% szansy na strój. Otrzymasz zamknięte skrzynki wyłącznie w tym zapisie.",Rect2(61,234,674,97),28,"body",UI.INK,"center")
	UI.button(u,p,Rect2(41,358,308,75),_cancel,"Anuluj",33)
	UI.button(u,p,Rect2(380,358,375,75),_buy.bind(order),"Potwierdź bez opłat",36,MINT)

func _cancel():
	modal.queue_free()
	modal=null

func _buy(order):
	if locked or not is_instance_valid(modal):return
	locked=true
	u.simulate_order(order)

func _input(e):
	if is_instance_valid(modal) and e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_cancel()

func _select_remote(instance:String):
	u.trade_instance=instance
	u._navigate("market",0)

func _live(p,instance:String):
	var stock=u.platform.inventory()
	u.platform.refreshed.connect(_refresh_live)
	if stock.is_empty():
		UI.label(u,p,"Brak przedmiotów Steam",Rect2(20,242,1186,105),46,TEAL)
		return
	var ids=stock.keys()
	var idx=maxi(0,ids.find(instance))
	var key=ids[idx]
	var item=Loot.info(stock[key].def)
	Art.icon(u,p,item.id,Rect2(80,48,339,235))
	UI.label(u,p,item.name,Rect2(20,300,460,72),41,TEAL,"marker")
	UI.label(u,p,"Steam   •   %d / %d   •   ×%d"%[idx+1,ids.size(),stock[key].quantity],Rect2(30,395,447,52),30)
	if idx>0:UI.button(u,p,Rect2(38,480,207,67),_select_remote.bind(ids[idx-1]),"Wstecz",29)
	if idx+1<ids.size():UI.button(u,p,Rect2(259,480,207,67),_select_remote.bind(ids[idx+1]),"Dalej",29)
	var labels={"equip":"Załóż","remove":"Zdejmij","open":"Otwórz • zobacz szanse","trade":"Wymień","list":"Wystaw na rynku Steam","market":"Zobacz na rynku Steam"}
	var y=42
	for action in labels:
		if not u.platform.can(action,key):continue
		var cb=u.platform.request.bind(action,key)
		if action=="open":cb=u.offer_remote.bind(item.id,key)
		UI.button(u,p,Rect2(507,y,654,75),cb,labels[action],33,UI.HONEY)
		y+=98
	if y==42:UI.label(u,p,"Brak dostępnych operacji",Rect2(507,235,654,95),33)

func _refresh_live():
	if is_inside_tree() and u.page=="market":u._navigate("market",0)

func _market():
	var p=UI.panel(self,Rect2(187,157,1226,611),UI.PAPER,22,6,8)
	var id=u.trade_id
	var instance=u.trade_instance
	if u.platform.ready_for("inventory") and (id.is_empty() or not instance.is_empty()):
		_live(p,instance)
		return
	var online=u.platform.ready_for("market")
	if id.is_empty():
		u.pic(p,"crate",Rect2(70,102,320,273))
	else:
		Art.icon(u,p,id,Rect2(61,71,333,319))
		UI.label(u,p,Loot.info(id).name,Rect2(36,408,383,79),36,TEAL,"marker")
	UI.label(u,p,"Steam • offline" if not online else "Steam",Rect2(446,41,724,75),52,TEAL,"marker","left")
	var reason="Handel w tej wersji jest wyłączony." if not online else "To lokalny egzemplarz."
	if instance=="":
		reason+=" Przedmioty z lokalnego zapisu nie mogą trafić na rynek."
	elif online:reason="Wymianę i sprzedaż obsługuje wyłącznie Steam."
	u.txt(p,reason,Rect2(446,125,722,125),31,"body",UI.INK,"left")
	for i in 3:
		var action=["trade","list","market"][i]
		var b=UI.button(u,p,Rect2(445,273+88*i,719,72),u.platform.request.bind(action,instance),["Wymień","Wystaw na rynku Steam","Zobacz na rynku Steam"][i],32,UI.HONEY)
		if not u.platform.can(action,instance):
			b.disabled=true
			b.add_theme_stylebox_override("disabled",UI.plate(Color("#d4c6b8"),13,4,0))
			b.mouse_default_cursor_shape=Control.CURSOR_ARROW
			b.modulate=Color("#d3cdca")
	UI.button(u,p,Rect2(57,502,330,66),u.hub_back,"Wróć",33,UI.HONEY)
