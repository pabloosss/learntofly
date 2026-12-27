extends Control

const Bar=preload("res://ui/KitBar.gd")
const Guide=preload("res://ui/RelicGuide.gd")
const UI=preload("res://ui/FarmUI.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Loot=preload("res://progression/Loot.gd")
const Services=preload("res://platform/Services.gd")
const TEAL=Color("#125b62")
const DARK=Color("#48202a")
const WOOD=Color("#a64c24")
const MINT=Color("#8ce5a9")
const Daily=preload("res://progression/DailyDrops.gd")
var contents
var elapsed=0.
var season=false
var shop_day=0
var u
var modal
var current=""
var price_panel
var locked=false

func _draw():
	if u.page=="shop":
		Bar.background(self)
		return
	draw_rect(Rect2(0,0,1600,900),Color("#30152adf"))
	draw_rect(Rect2(0,0,1600,101),DARK)
	draw_rect(Rect2(0,95,1600,6),UI.INK)

func setup(game,section:int):
	u=game
	set_process(u.page=="shop")
	if u.page=="shop":
		Bar.header(u,self,6)
		_shop()
		return
	UI.button(u,self,Rect2(20,15,218,63),u.hub_back,"‹  "+u.router.return_name(u),30)
	var title="Rynek Steam"
	if u.page=="offer":
		current=u.offered
		title=Loot.info(current).name
	UI.label(u,self,title,Rect2(264,0,660,93),54,UI.HONEY,"marker","left")
	if u.page=="market":
		_market()
		return
	UI.label(u,self,"Symulacja zakupów  •  Bez opłat" if u.shopping else ("Steam • Bez kluczy" if u.remote_box else "Skrzynki lokalne  •  Bez kluczy"),Rect2(934,11,626,73),32,MINT,"body","right")
	_odds()

func _price(cents:int) -> String:
	return ("%d,%02d zł"%[floori(cents/100.0),cents%100])

func _shop():
	var d=Daily.progress(u.s)
	shop_day=d.day
	season=Loot.season_active()
	var panel=UI.panel(self,Rect2(39,118,1522,156),UI.PAPER,21,5,7)
	var steps = Daily.MINUTES.size()
	var full = d.taken >= steps
	UI.label(u,panel,"Za czas gry",Rect2(28,9,297,57),40,TEAL,"marker","left")
	UI.label(u,panel,"Dziś  %d / %d  •  %d min"%[d.taken,steps,floori(d.ms/60000.)],Rect2(28,66,244,57),29,UI.INK,"body","left")
	var remaining = Daily.remaining_seconds(d)
	var next="Komplet na dziś" if full else "Kolejna za %d min %02d s"%[floori(remaining/60.),remaining%60]
	UI.label(u,panel,next,Rect2(1106,17,385,49),32,TEAL,"body","right")
	UI.label(u,panel,"Reset o 00:00 UTC",Rect2(1120,71,370,42),25,WOOD,"body","right")
	panel.draw.connect(func():
		for x in [282,1120]:panel.draw_line(Vector2(x,21),Vector2(x,133),Color("#dca96f"),3)
		panel.draw_line(Vector2(327,59),Vector2(1055,59),UI.INK,14,true)
		var stage = d.taken if full else d.taken + Daily.segment(d, d.taken)
		panel.draw_line(Vector2(327,59),Vector2(327+stage*145.6,59),Color("#41bb88"),7,true)
		for j in steps:
			var q=Vector2(327+(j+1)*145.6,59)
			panel.draw_circle(q,22,UI.INK,true,-1,true)
			panel.draw_circle(q,17,MINT if j<d.taken else (UI.HONEY if j==d.taken else UI.PAPER),true,-1,true)
			if j<d.taken:panel.draw_polyline(PackedVector2Array([q+Vector2(-9,-1),q+Vector2(-2,7),q+Vector2(10,-6)]),TEAL,5,true)
	)
	for i in steps:
		var x=327+(i+1)*145.6
		if i>=d.taken:UI.label(u,panel,str(i+1),Rect2(x-18,39,36,39),25)
		UI.label(u,panel,"%d min"%Daily.MINUTES[i],Rect2(x-64,87,128,45),27,TEAL if i<d.taken else UI.INK)
	panel.mouse_filter=Control.MOUSE_FILTER_STOP
	panel.tooltip_text="Liczymy sterowanie w locie i aktywne przygotowania w warsztacie. Zakupy i nagrody za zadania są osobno."
	for i in 3:_card(i)
	var ribbon=UI.panel(self,Rect2(39,744,1067,120),Color("#194a50") if season else DARK,17,4,4)
	if season:
		Art.icon(u,ribbon,Loot.SEASON,Rect2(10,9,137,102))
		UI.label(u,ribbon,"Zimowa poczta   •   24 XII – 6 I",Rect2(160,8,603,52),34,UI.HONEY,"marker","left")
		UI.label(u,ribbon,"Za pierwszy lot na 1 km w tygodniu dostajesz skrzynkę sezonową.",Rect2(160,61,622,44),25,UI.LIGHT,"body","left")
		UI.button(u,ribbon,Rect2(812,25,232,69),u.offer.bind(Loot.SEASON,false),"Zawartość",30,MINT)
	else:
		UI.label(u,ribbon,"Każda skrzynka daje jeden relikt i 1% szansy na dodatkowy strój.",Rect2(23,9,1020,51),31,UI.HONEY)
		UI.label(u,ribbon,"Skrzynki sezonowe pojawiają się w trakcie wydarzeń.",Rect2(23,62,1020,45),27,UI.LIGHT)
	var notice=UI.panel(self,Rect2(1123,744,438,120),Bar.INK,17,4,4)
	UI.label(u,notice,"Sklep testowy",Rect2(14,8,410,58),38,UI.HONEY,"marker")
	UI.label(u,notice,"Wszystkie zakupy są bezpłatne",Rect2(14,62,410,45),27,MINT)

func _card(i:int):
	var id=Loot.STANDARD[i]
	var tint=[Color("#f5bd77"),Color("#98d6fa"),Color("#ffe255")][i]
	var deep=[Color("#93441f"),Color("#204b82"),Color("#a54813")][i]
	var b=UI.button(u,self,Rect2(39+i*515,302,492,417),u.offer.bind(id,true),"",28,UI.PAPER)
	b.add_theme_stylebox_override("hover",UI.plate(Color("#fffce1"),16,5,6,UI.HONEY))
	b.draw.connect(func():
		var ink=tint.lightened(.13) if b.is_hovered() else tint
		b.draw_style_box(UI.plate(ink,12,3,0),Rect2(12,12,468,210))
		var p=Vector2(246,115)
		for j in 18:
			var a=Vector2.from_angle(j*TAU/18)
			var r=1./maxf(absf(a.x)/193.,absf(a.y)/99.)
			b.draw_colored_polygon(PackedVector2Array([p,p+a.rotated(-.07)*r,p+a.rotated(.07)*r]),Color("#fffde44d"))
		b.draw_set_transform(Vector2(246,192),0,Vector2(1,.088))
		b.draw_circle(Vector2.ZERO,123,Color("#4b203047"),true,-1,true)
		b.draw_set_transform(Vector2.ZERO)
		for x in [28,463]:
			for y in [28,205]:
				b.draw_circle(Vector2(x,y),6,deep,true,-1,true)
				b.draw_circle(Vector2(x-1,y-2),2,UI.PAPER)
	)
	var icon=Art.icon(u,b,id,Rect2(77,28,338,175))
	icon.pivot_offset=icon.size*.5
	if u.s.motion:
		var bob=icon.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		bob.tween_property(icon,"position:y",20.,1.35+.14*i)
		bob.tween_property(icon,"position:y",28.,1.35+.14*i)
		b.mouse_entered.connect(func():icon.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(icon,"scale",Vector2.ONE*1.07,.2))
		b.mouse_exited.connect(func():icon.create_tween().tween_property(icon,"scale",Vector2.ONE,.18))
	var tag=UI.panel(b,Rect2(24,181,154,47),deep,11,3,2)
	tag.rotation_degrees=-3
	UI.label(u,tag,"%d%% dropu"%Daily.DROP[i],Rect2(6,0,142,46),23,UI.LIGHT)
	UI.label(u,b,Loot.TITLES[i],Rect2(18,230,456,64),53,UI.INK,"marker")
	var rare=100-(Loot.weights(id)[0]+Loot.weights(id)[1])/100.
	UI.label(u,b,"Relikt rzadki lub lepszy   •   %d%%"%rare,Rect2(17,290,458,41),28,TEAL)
	var bar=UI.panel(b,Rect2(21,341,450,59),UI.HONEY if i==2 else tint,12,4,3)
	UI.label(u,bar,"Zobacz szanse",Rect2(23,0,235,58),30,UI.INK,"body","left")
	UI.label(u,bar,_price(Services.COST[id]),Rect2(249,0,176,58),36,UI.INK,"marker","right")

func _process(dt):
	if u.page!="shop":return
	elapsed+=dt
	if elapsed<1.:return
	elapsed=0.
	if shop_day!=Daily.progress(u.s).day or season!=Loot.season_active():u.go("shop")

func _odds():
	var box=Loot.info(current)
	var p=UI.panel(self,Rect2(1055,122,511,740),UI.PAPER,21,6,6)
	Art.icon(u,p,current,Rect2(73,26,365,192))
	var remote=not u.remote_box.is_empty()
	var n=Loot.count(u.s,current) if not remote else u.platform.inventory().get(u.remote_box,{}).get("quantity",0)
	var label="Kolekcja archiwalna"
	if current in Loot.STANDARD:label="Za czas gry   •   %d%%"%Daily.DROP[Loot.STANDARD.find(current)]
	elif current==Loot.SEASON:label="Nagroda za wydarzenie"
	UI.label(u,p,label,Rect2(20,227,471,53),29,TEAL)
	UI.label(u,p,("Steam   ×%d" if remote else "Masz   ×%d")%n,Rect2(23,281,465,52),36,UI.INK,"marker")
	if u.shopping:
		price_panel=p
		_packs()
	else:
		var personal=Loot.bound(u.s,current) if not remote else 0
		var lines=["Zużyjesz jedną skrzynkę.","Spacją pominiesz animację."]
		if personal>0:
			lines=["Przypisane do profilu   ×%d"%personal,"Otworzysz je w pierwszej kolejności.","Nagród z nich nie można wymienić."]
		elif n==0:
			lines=["Obejrzyj możliwe nagrody","i sprawdź szanse na każdą z nich."]
		for j in lines.size():
			UI.label(u,p,lines[j],Rect2(27,397-21*(lines.size()-1)+42*j,457,41),27,TEAL)
		if n>0:UI.button(u,p,Rect2(39,501,433,81),u.unseal.bind(current),"Otwórz 1 skrzynkę",37,MINT)
		else:UI.label(u,p,"Brak skrzynki w tym zapisie",Rect2(28,509,455,60),30,WOOD)
		if not remote:
			if current in Loot.STANDARD:UI.button(u,p,Rect2(39,610,433,75),u.offer.bind(current,true),"Zobacz pakiety",33,UI.HONEY)
			else:UI.button(u,p,Rect2(39,610,433,75),u.go.bind("shop"),"Sklep",33,UI.HONEY)
	_items(u.offer_set)

func _items(index:int):
	if is_instance_valid(contents):
		remove_child(contents)
		contents.queue_free()
	var sets=Loot.sets_for(current)
	index=posmod(index,sets.size())
	u.offer_set=index
	var items=Loot.pool(current).slice(index*10,index*10+10)
	contents=UI.panel(self,Rect2(31,122,1001,740),UI.PAPER,21,6,6)
	if sets.size()>1:
		for k in sets.size():
			var selected=k==index
			UI.button(u,contents,Rect2(15+139*k,12,134,59),_items.bind(k),Loot.THEME[sets[k]],25,UI.HONEY if selected else Bar.BLUE,Bar.INK if selected else Bar.PAPER)
	else:
		UI.label(u,contents,Loot.THEME[sets[0]],Rect2(131,9,738,64),36,UI.INK,"marker")
	UI.label(u,contents,"Jeden relikt   •   100%",Rect2(25,75,485,53),31,TEAL,"marker","left")
	UI.label(u,contents,"Dodatkowy strój   •   1%",Rect2(520,75,459,53),31,TEAL,"marker","left")
	for i in items.size():
		var id=items[i]
		var item=Loot.info(id)
		var x=22 if i<6 else 516
		var y=136+(i if i<6 else i-6)*98
		var row=UI.panel(contents,Rect2(x,y,463,89),Loot.COLORS[item.rank].lerp(UI.LIGHT,.79),13,3,0)
		Art.icon(u,row,id,Rect2(5,3,81,81))
		UI.label(u,row,item.name,Rect2(93,4,218,40),29,UI.INK,"body","left")
		var chance = Loot.odds(current, i, sets.size())
		if sets.size()>1:
			row.mouse_filter=Control.MOUSE_FILTER_STOP
			row.tooltip_text="Dokładna szansa na ten przedmiot   "+Loot.odds(current,i)+" ÷ "+str(sets.size())
		UI.label(u,row,chance,Rect2(312,5,138,39),25,TEAL,"body","right")
		var desc=Guide.headline(item) if i<6 else ("Masz   ×%d"%Loot.count(u.s,id) if Loot.count(u.s,id) else "Brak w szafie")
		UI.label(u,row,Loot.RARITY[item.rank]+"   •   "+desc,Rect2(93,45,359,33),23,WOOD,"body","left")
		if i<6:
			row.mouse_filter=Control.MOUSE_FILTER_STOP
			row.tooltip_text=Guide.detail(item)+("\n"+row.tooltip_text if row.tooltip_text else "")
	UI.label(u,contents,"Bez dodatkowego stroju    99,00%",Rect2(521,537,449,51),29,TEAL)
	var tips=["Strój losujesz osobno.","Możesz trafić na duplikat."]
	if sets.size()>1:
		tips=["Każdy z %d zestawów ma równe szanse."%sets.size(),"Najedź na kartę, by poznać dokładną","szansę na konkretny przedmiot."]
	for j in tips.size():
		UI.label(u,contents,tips[j],Rect2(522,596+39*j,453,37),25,UI.INK)

func _packs():
	for j in 3:
		var n=Services.PACKS[j]
		var label="1 skrzynka" if n==1 else "Pakiet ×%d"%n
		UI.button(u,price_panel,Rect2(34,354+j*78,443,65),_confirm.bind(n),label+"    •    "+_price(Services.COST[current]*n),33,UI.HONEY)
	u.txt(price_panel,"Zakup testowy bez opłat. Pakiety nie zużywają dziennego limitu. Te egzemplarze są lokalne.",Rect2(43,598,425,108),26,"body",TEAL,"center")

func _confirm(n:int):
	if is_instance_valid(modal):return
	var order=u.platform.quote(current,n)
	modal=UI.panel(self,Rect2(0,0,1600,900),Color("#1a0918c9"),0,0,0)
	modal.mouse_filter=Control.MOUSE_FILTER_STOP
	var p=UI.panel(modal,Rect2(402,215,796,470),UI.PAPER,24,7,9)
	UI.label(u,p,"Zakup testowy",Rect2(30,18,736,80),59,TEAL,"marker")
	UI.label(u,p,Loot.info(current).name+"    ×%d"%n,Rect2(35,104,726,60),39)
	UI.label(u,p,"Cena pakietu    "+_price(order.amount)+"     •     Do zapłaty    0,00 zł",Rect2(34,170,728,56),32,WOOD)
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
