extends Control
## Przegląd magazynu. Sam wybór skrzynki ani przeglądanie historii
## nigdy nie wywołują losowania. Potwierdzenie jest na ekranie zawartości.
const UI=preload("res://ui/FarmUI.gd")
const Loot=preload("res://progression/Loot.gd")
const Daily=preload("res://progression/DailyDrops.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Port=preload("res://ui/Port.gd")
const DARK=Color("#102636")
const NAVY=Color("#163f52")
const TEAL=Color("#14616a")
const MINT=Color("#7af0c6")
const PAPER=Color("#fff6dd")
const HONEY=UI.HONEY
var u
var types=[]
var group=0
var manifest:Control
var history:Control
var today=-1

func setup(game,_section:int):
	u=game
	UI.button(u,self,Rect2(24,18,162,63),u.hub_back,"Wróć",34,PAPER)
	UI.label(u,self,"Ładownia",Rect2(213,1,289,94),63,HONEY,"marker","left")
	UI.label(u,self,"Skrzynki   ×%d"%u.s.chests,Rect2(488,13,257,73),35,UI.LIGHT,"body","left")
	UI.button(u,self,Rect2(819,18,243,63),_log,"Historia otwarć",31,Port.ICE)
	UI.button(u,self,Rect2(1077,18,241,63),u.go.bind("locker",2),"Ekwipunek",32,PAPER)
	UI.button(u,self,Rect2(1333,18,239,63),u.go.bind("shop"),"Sklep",32,HONEY)
	for id in Loot.items(2):
		if id in Loot.STANDARD or (id==Loot.SEASON and Loot.season_active()) or Loot.count(u.s,id)>0:
			types.append(id)
	var selected=u.cargo_choice if u.cargo_choice in types else Loot.preferred_box(u.s)
	_select(selected)
	_daily()
	var timer=Timer.new()
	timer.wait_time=1.
	timer.timeout.connect(func():
		if is_inside_tree() and today!=Daily.progress(u.s).day:u.go("cargo")
	)
	add_child(timer)
	timer.start()

func _draw():
	draw_rect(Rect2(0,0,1600,900),Color("#092437dc"))
	draw_rect(Rect2(0,0,1600,99),DARK)
	draw_rect(Rect2(0,93,1600,5),Color("#4f9098"))
	draw_rect(Rect2(0,98,1600,5),UI.INK)

func _select(id:String):
	u.cargo_choice=id
	group=floori(types.find(id)/4.)
	if is_instance_valid(manifest):
		remove_child(manifest)
		manifest.queue_free()
	manifest=Control.new()
	manifest.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(manifest)
	UI.label(u,manifest,"Na pokładzie",Rect2(33,114,321,58),39,PAPER,"marker","left")
	var first=group*4
	for i in range(first,mini(first+4,types.size())):
		var key=types[i]
		var item=Loot.info(key)
		var count=Loot.count(u.s,key)
		var active=key==id
		var b=UI.button(u,manifest,Rect2(30,182+(i-first)*121,338,108),_select.bind(key),"",29,HONEY if active else PAPER)
		Art.icon(u,b,key,Rect2(9,9,113,91))
		var label=Loot.TITLES[item.set_id-8] if item.set_id>=8 else Loot.THEME[item.set_id]
		UI.label(u,b,label,Rect2(131,7,190,49),34,UI.INK,"marker","left")
		UI.label(u,b,"Masz   ×%d"%count if count else "Podgląd",Rect2(132,52,171,45),27,TEAL,"body","left")
		if key in u.s.closet.fresh:
			var dot=UI.panel(b,Rect2(304,8,24,24),Port.CORAL,12,3,1)
			UI.label(u,dot,"!",Rect2(0,0,24,23),20,UI.LIGHT,"marker")
	if types.size()>4:
		var pages=ceili(types.size()/4.)
		UI.button(u,manifest,Rect2(29,668,89,52),_select.bind(types[4*posmod(group-1,pages)]),"‹",33)
		UI.label(u,manifest,"%d / %d"%[group+1,pages],Rect2(124,666,148,55),29,UI.LIGHT)
		UI.button(u,manifest,Rect2(279,668,89,52),_select.bind(types[4*posmod(group+1,pages)]),"›",33)
	_stage(id)
	_contents(id)

func _stage(id:String):
	var item=Loot.info(id)
	var qty=Loot.count(u.s,id)
	var rim=Color(Art.TRIM[item.set_id])
	var p=UI.panel(manifest,Rect2(388,126,663,587),NAVY,24,6,9)
	p.add_theme_stylebox_override("panel",UI.plate(NAVY,24,6,9,Color("#081c28")))
	p.draw.connect(func():
		var origin=Vector2(333,251)
		for j in 23:
			var a=Vector2.from_angle(j*TAU/23.)
			var b=a.rotated(.135)
			var r=Vector2(311,223)
			p.draw_colored_polygon(PackedVector2Array([origin,origin+a*r,origin+b*r]),Color(rim,.12))
		for pos in [Vector2(25,26),Vector2(638,26),Vector2(25,560),Vector2(638,560)]:
			p.draw_circle(pos,9,UI.INK,true,-1,true)
			p.draw_circle(pos,6,Port.ICE,true,-1,true)
			p.draw_line(pos-Vector2(2,2),pos+Vector2(2,2),TEAL,2.4,true)
		for point in [Vector2(128,177),Vector2(539,136),Vector2(573,277),Vector2(93,331)]:
			var star=PackedVector2Array()
			for i in 8:star.append(point+Vector2.from_angle(i*PI/4.)*(15 if i%2==0 else 4))
			p.draw_colored_polygon(star,Color("#ffefaa"))
		p.draw_set_transform(Vector2(331,389),0.,Vector2(1.,.12))
		p.draw_circle(Vector2.ZERO,231,Color("#061c31ab"))
		p.draw_set_transform(Vector2.ZERO)
	)
	var plaque=UI.panel(p,Rect2(62,11,539,76),DARK,16,3,2)
	plaque.rotation_degrees=-1
	UI.label(u,plaque,item.name,Rect2(8,0,523,76),50,HONEY,"marker")
	var icon=Art.icon(u,p,id,Rect2(89,101,485,299))
	icon.pivot_offset=icon.size*.5
	if u.s.motion:
		icon.rotation=-.085
		icon.scale=Vector2.ONE*.82
		var tween=icon.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(icon,"scale",Vector2.ONE,.32)
		tween.tween_property(icon,"rotation",0.,.36)
	var details="Z poprzednich kolekcji"
	if id in Loot.STANDARD:
		details="%d%% szansy w nagrodzie za czas gry"%Daily.DROP[Loot.STANDARD.find(id)]
	elif id==Loot.SEASON:details="Zimowa poczta   •   24 XII – 6 I"
	UI.label(u,p,details,Rect2(25,410,613,49),28,Port.ICE)
	var label="Zobacz zawartość" if not qty else "Zawartość i otwieranie   ×%d"%qty
	UI.button(u,p,Rect2(52,471,559,86),u.offer.bind(id,false),label,38,HONEY if qty else PAPER)

func _contents(id:String):
	var p=UI.panel(manifest,Rect2(1071,126,497,587),PAPER,22,6,8)
	UI.label(u,p,"Gwarantowany relikt",Rect2(25,10,447,66),44,UI.INK,"marker","left")
	var sets=Loot.sets_for(id).size()
	UI.label(u,p,"1 z %d reliktów   •   Bez klucza"%(sets*6),Rect2(27,72,448,40),27,TEAL,"body","left")
	for i in 6:
		var y=125+i*52
		var tint=Loot.COLORS[i]
		var probability=Loot.weights(id)[i]/10000.
		UI.panel(p,Rect2(28,y+9,25,25),tint,8,3,1).rotation_degrees=45
		UI.label(u,p,Loot.RARITY[i],Rect2(69,y-2,159,44),27,UI.INK,"body","left")
		UI.panel(p,Rect2(229,y+11,131,19),Color("#e4d7b8"),8,0,0)
		UI.panel(p,Rect2(229,y+11,maxf(2,probability*262.),19),tint,8,0,0)
		UI.label(u,p,Loot.odds(id,i),Rect2(365,y-2,105,43),26,TEAL,"body","right")
	var extra=UI.panel(p,Rect2(18,448,462,117),DARK,16,4,0)
	Art.icon(u,extra,"s%02d"%(Loot.sets_for(id)[0]*4+3),Rect2(4,4,119,109))
	UI.label(u,extra,"Strój w bonusie   1%",Rect2(125,10,319,56),35,HONEY,"marker","left")
	UI.label(u,extra,"Osobne losowanie",Rect2(126,65,306,39),25,MINT,"body","left")

func _daily():
	var d=Daily.progress(u.s)
	today=d.day
	var p=UI.panel(self,Rect2(27,742,1545,136),DARK,18,4,5)
	UI.label(u,p,"Za aktywną grę",Rect2(22,10,280,60),37,HONEY,"marker","left")
	UI.label(u,p,"Dziś  %d / %d   •   %d min"%[d.taken,Daily.MINUTES.size(),floori(d.ms/60000.)],Rect2(23,67,274,49),27,Port.ICE,"body","left")
	p.draw.connect(func():
		var a=Vector2(304,57)
		p.draw_line(a,Vector2(1124,57),UI.INK,17,true)
		for i in Daily.MINUTES.size():
			var b=a+Vector2(164,0)
			var r=Daily.segment(d,i)
			if r>0:p.draw_line(a,a.lerp(b,r),MINT,9,true)
			a=b
		for i in Daily.MINUTES.size():
			var center=Vector2(468+i*164,57)
			p.draw_circle(center,23,UI.INK,true,-1,true)
			p.draw_circle(center,18,MINT if i<d.taken else HONEY if i==d.taken else Color("#528199"),true,-1,true)
			if i<d.taken:p.draw_polyline(PackedVector2Array([center+Vector2(-10,-2),center+Vector2(-3,6),center+Vector2(10,-6)]),DARK,5,true)
	)
	for i in Daily.MINUTES.size():
		if i>=d.taken:UI.label(u,p,str(i+1),Rect2(439+i*164,36,58,40),26,DARK if i==d.taken else PAPER)
		UI.label(u,p,"%d min"%Daily.MINUTES[i],Rect2(410+i*164,82,116,43),24,UI.LIGHT)
	UI.label(u,p,"Komplet na dziś" if d.taken>=Daily.MINUTES.size() else "Kolejna za "+Daily.remaining(d),Rect2(1186,14,331,59),34,MINT,"body","right")
	UI.label(u,p,"Reset o 00:00 UTC",Rect2(1178,73,338,45),24,Port.ICE,"body","right")

func _log():
	if is_instance_valid(history):return
	history=UI.panel(self,Rect2(0,0,1600,900),Color("#091427ce"),0,0,0)
	history.mouse_filter=Control.MOUSE_FILTER_STOP
	var p=UI.panel(history,Rect2(159,47,1282,808),PAPER,24,6,9)
	UI.label(u,p,"Dziennik otwarć",Rect2(38,13,477,79),56,UI.INK,"marker","left")
	UI.label(u,p,"Łącznie otwarto   %s"%u.num(u.s.opened),Rect2(550,23,412,62),31,TEAL,"body","right")
	UI.button(u,p,Rect2(993,23,257,62),_close,"Wróć",32,HONEY)
	var recent=u.s.closet.get("history",[])
	if recent.is_empty():
		Art.icon(u,p,"gold",Rect2(383,138,516,296))
		UI.label(u,p,"Tu trafią wyniki ośmiu ostatnich otwarć.",Rect2(128,487,1024,84),48,TEAL)
		UI.label(u,p,"Historia zaczyna się od pierwszego otwarcia w wersji 35.",Rect2(92,577,1098,61),31,UI.INK)
		return
	for i in recent.size():
		var entry=recent[i]
		var band=UI.panel(p,Rect2(24,104+i*85,1234,79),Color("#e8f4e8") if i%2==0 else Color("#f7e4c4"),11,0,0)
		Art.icon(u,band,entry.source,Rect2(14,6,90,66))
		UI.label(u,band,Loot.info(entry.source).name,Rect2(111,7,255,64),26,UI.INK,"body","left")
		for j in entry.prizes.size():
			var id=entry.prizes[j]
			var item=Loot.info(id)
			var x=368+j*428
			Art.icon(u,band,id,Rect2(x,3,79,73))
			UI.label(u,band,item.name,Rect2(x+87,1,312,43),29,UI.INK,"marker","left")
			var tag=Loot.RARITY[item.rank]+("   •   Nowy" if id in entry.new_items else "   •   Duplikat")
			UI.label(u,band,tag,Rect2(x+87,41,302,33),22,TEAL,"body","left")

func _close():
	history.queue_free()
	history=null

func _input(e):
	if is_instance_valid(history) and e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close()
