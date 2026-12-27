extends Control

## Widok warsztatu. Rysunki, model maszyny i obsługa menu mają wspólną skalę.
const UI = preload("res://ui/FarmUI.gd")
const BarnArt = preload("res://ui/BarnArt.gd")
const PilotRig = preload("res://ui/PilotRig.gd")
const Equipment = preload("res://progression/Equipment.gd")
const Daily=preload("res://progression/DailyDrops.gd")
const Loot=preload("res://progression/Loot.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Nautical=preload("res://ui/Port.gd")
var crate:Button
var _stamp=-1
var _countdown:Label
var _segments:Array[Panel]=[]
const PARTS = ["Pojazd","Skrzydła","Dopalacz","Gadżet"]
const TUNING = ["Rozbieg","Rampa","Paliwo"]
const HINTS = ["Dłuższy rozbieg zwiększa prędkość startu.","Wyższa rampa daje więcej czasu na rozłożenie skrzydeł.","Więcej paliwa na lot z dopalaczem."]
var tip:Panel
var caption:Label
var owner_button:Button
var barn:BarnArt
var rig:PilotRig
var _motion:bool
var _money:Label
var _prices:Array[Label]=[]
var _plus:Array[Panel]=[]
var _wallet_tween:Tween
var _hints={}
var _button_tweens={}

func setup(u):
	_motion=u.s.get("motion",true)
	barn=BarnArt.new()
	barn.size=size
	barn.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(barn)
	barn.setup(u)
	rig=PilotRig.new()
	rig.size=Vector2(720,500)
	rig.position=Vector2(389,225)
	rig.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(rig)
	rig.setup(u)
	tip=UI.panel(self,Rect2(0,0,350,55),UI.INK,17,3,3)
	tip.add_theme_stylebox_override("panel",UI.plate(UI.INK,17,3,3,UI.HONEY))
	tip.z_index=20
	caption=UI.label(u,tip,"",Rect2(9,0,332,55),31,UI.LIGHT)
	tip.hide()
	if u.s.act==2:
		_money=Nautical.header(self,u)
		Nautical.assembly(self,u)
	else:
		_header(u)
		for i in 4:_part(u,i)
	_spots(u)
	refresh_crate(u)
	var timer=Timer.new()
	timer.wait_time=1.
	timer.timeout.connect(func():
		if not is_inside_tree():return
		var d=Daily.progress(u.s)
		if _stamp!=d.day:refresh_crate(u)
		else:_update_clock(d)
	)
	add_child(timer)
	timer.start()
	for i in 3:_upgrade(u,i)
	_launch(u)
	var day="%d-%d"%[u.s.act,u.s.day]
	var memory=u.PilotMemory.recall(u.s) if u.pilot_day!=day else ""
	u.pilot_day=day
	react(memory if not memory.is_empty() else u.pending_pose)
	u.pending_pose=""

func react(action:String):
	if not _motion or action.is_empty():return
	rig.react(action)
	if action.begins_with("equip"):
		var icon=get_node("Part"+action.right(1)).get_child(0)
		_pop(icon)

func _pop(item:Control):
	if not _motion:return
	if _button_tweens.has(item):_button_tweens[item].kill()
	var tween=item.create_tween().set_trans(Tween.TRANS_SINE)
	_button_tweens[item]=tween
	tween.tween_property(item,"scale",Vector2.ONE*1.14,.11)
	tween.tween_property(item,"scale",Vector2.ONE,.27).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func purchase(u,index:int,before:int):
	# Zakup jest już zapisany. Animacje można przerwać kolejnym kliknięciem.
	if _wallet_tween:_wallet_tween.kill()
	_money.text=u.num(u.s.cash)
	if _motion:
		_wallet_tween=_money.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_wallet_tween.tween_method(func(n):_money.text=u.num(roundi(n)),float(before),float(u.s.cash),.29)
	if index<2:barn.upgrade_ramp(u)
	if u.s.act==2:Nautical.update_research(self,u)
	for i in 3:_refresh_upgrade(u,i)
	_pop(_plus[index])
	react("upgrade%d"%index)

func _hint(b:Button, text:String):
	_hints[b]=text
	b.mouse_entered.connect(func():
		if not is_inside_tree():return
		owner_button=b
		if _motion:
			rig.look_at_part(b.get_rect().get_center()-rig.position)
			if b.name=="Launch":react("launch")
			elif b.name.begins_with("Part"):react("inspect"+b.name.right(1))
		var hint=_hints[b]
		var font=caption.get_theme_font("font")
		var w=clampf(font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,31).x+42,145,1160)
		caption.text=hint
		caption.size.x=w-18
		tip.size.x=w
		var x=clampf(b.position.x+(b.size.x-w)*.5,14,1586-w)
		var y=b.position.y+b.size.y+9
		if y+tip.size.y>888:y=b.position.y-tip.size.y-11
		tip.position=Vector2(x,y)
		tip.show()
	)
	b.mouse_exited.connect(func():
		if owner_button==b:
			tip.hide()
			owner_button=null
			if _motion:rig.look_at_part(Vector2.INF)
	)

func _header(u):
	var plate=UI.panel(self,Rect2(32,25,344,105))
	plate.rotation_degrees=-3.6
	UI.label(u,plate,"Warsztat",Rect2(14,-6,316,105),81,UI.INK,"marker")
	var strip=UI.panel(self,Rect2(39,138,322,59),UI.SKY,13,4,3)
	strip.rotation_degrees=-2.4
	UI.label(u,strip,"Akt I  •  Na południe",Rect2(11,-1,300,59),35,UI.LIGHT)
	if u.s.get("oasis_done",false):
		var stars = u.Acts.stars(u.s)
		var acts=UI.button(u,self,Rect2(895,13,187,61),u.go.bind("acts"),"Akty i baza",32,UI.HONEY if stars>0 else UI.PAPER)
		_hint(acts,"Zmień akt lub rozbuduj bazę  ·  Gwiazdki %d"%stars)
	var mode=UI.button(u,self,Rect2(410,13,224,61),u.go.bind("modes"),"Tryby lotu",35,UI.HONEY)
	_hint(mode,"Seria, Klasyczny i Arcade")
	var multiplayer=UI.button(u,self,Rect2(657,13,220,61),u.go.bind("hub"),"Kurnik",36,Color("#97e6ba"))
	_hint(multiplayer,"Ekwipunek, sklep i multiplayer")
	var status=UI.panel(self,Rect2(1100,15,392,73))
	UI.label(u,status,"Dzień "+str(u.progress.day(u.s)),Rect2(11,0,145,71),40)
	status.draw.connect(func():
		status.draw_line(Vector2(162,14),Vector2(162,58),UI.INK,3,true)
		var p=Vector2(197,36)
		for a in [[23,UI.INK],[19,Color("#ffe257")],[14,Color("#cb6b12")],[11,Color("#ffb51c")]]:
			status.draw_circle(p,a[0],a[1],true,-1,true)
		status.draw_arc(p,16,3.54,5.25,18,UI.LIGHT,3,true)
	)
	_money=UI.label(u,status,u.num(u.s.cash),Rect2(226,0,154,70),41)
	var settings=UI.button(u,self,Rect2(1506,9,83,83),u.go.bind("settings"),"",30,Color.TRANSPARENT)
	settings.draw.connect(_cog.bind(settings))
	settings.mouse_entered.connect(settings.queue_redraw)
	settings.mouse_exited.connect(settings.queue_redraw)
	_hint(settings,"Ustawienia i zapisy")

func _cog(b):
	var points=PackedVector2Array()
	for i in 8:
		for pair in [[-.40,30],[-.25,30],[-.18,38],[.18,38],[.25,30]]:
			points.append(Vector2(41,41)+Vector2.from_angle(i*PI/4+pair[0])*pair[1])
	b.draw_colored_polygon(points,UI.HONEY if b.is_hovered() else UI.PAPER)
	points.append(points[0])
	b.draw_polyline(points,UI.INK,5,true)
	b.draw_circle(Vector2(41,41),14,UI.INK,true,-1,true)

func _spots(u):
	var polar=u.s.act==2
	var links={
		"map":["Ekspedycje" if polar else "Plan lotu", "expeditions" if polar else "ready"],
		"cup":["Medale  ·  %d / 50"%u.s.badges.size(),"medals"],
		"tasks":["Wyzwania i kontrakty" if polar else "Wyzwania","challenges"],
		"mirror":["Postać  ·  poziom %d"%u.level(),"player"],
		"book":["Sklep bonusowy  ·  %d PB"%u.s.bp,"bonus"]
	}
	for key in BarnArt.SPOTS:
		if key=="chest" or (polar and key=="book"):continue
		var action=u.go.bind(links[key][1])
		var b=UI.button(u,self,BarnArt.SPOTS[key],action,"",32,Color.TRANSPARENT)
		b.name=key
		b.mouse_entered.connect(barn.nudge.bind(key))
		b.add_theme_stylebox_override("hover",UI.plate(Color("#fff2a123"),20,3,0,UI.HONEY))
		_hint(b,links[key][0])

func _part(u,i):
	var item=u.gear(i)
	var box=Rect2(22,225+i*112,341,101)
	var b=UI.button(u,self,box,u.workshop._open_catalog.bind(u,i))
	b.name="Part%d"%i
	b.rotation_degrees=[-1.0,.4,-.7,.1][i]
	u.gear_pic(b,item,Rect2(11,5,131,90))
	UI.label(u,b,PARTS[i],Rect2(142,0,185,99),41,UI.INK,"body","left")
	_hint(b,u.workshop._name(u,item)+"  ·  "+item.info)

func _upgrade(u,i):
	var limit=Equipment.max_level(i)
	var b=UI.button(u,self,Rect2(370+272*i,766,259,109),u.upgrade.bind(i))
	b.name="Upgrade%d"%i
	UI.label(u,b,TUNING[i],Rect2(15,4,119,51),31,UI.INK,"body","left")
	_prices.append(UI.label(u,b,"",Rect2(134,5,110,49),27))
	var plus=UI.panel(b,Rect2(198,53,45,41),UI.HONEY,10,3,1)
	UI.label(u,plus,"+",Rect2(0,-4,45,44),38)
	_plus.append(plus)
	b.draw.connect(func():
		for k in limit:
			var r=Rect2(17+k*17,60,17.1,28)
			b.draw_rect(r,Color("#62cf55") if k<u.s.levels[i] else Color("#dfc59e"))
			b.draw_rect(r,UI.INK,false,2.4,true)
	)
	_hint(b,"")
	_refresh_upgrade(u,i)

func _refresh_upgrade(u,i):
	var b=_prices[i].get_parent()
	var amount=u.s.levels[i]
	var limit=Equipment.max_level(i)
	var cost=Equipment.next_price(u.s,i)
	var full=amount>=limit
	_prices[i].text="Maks." if full else u.money(cost)
	_prices[i].add_theme_color_override("font_color",Color("#166149") if full or cost<=u.s.cash else Color("#a4342c"))
	if full:
		_plus[i].add_theme_stylebox_override("panel",UI.plate(Color("#82d580"),10,3,1))
		var check=_plus[i].get_child(0)
		check.add_theme_font_size_override("font_size",23)
		check.text="OK"
	_hints[b]="%s  ·  %d/%d"%[HINTS[i],amount,limit]
	if owner_button==b:caption.text=_hints[b]
	b.queue_redraw()

func _launch(u):
	var b=UI.button(u,self,Rect2(1210,708,376,173),u.start,"",60,Color.TRANSPARENT)
	b.name="Launch"
	b.rotation_degrees=-4.5
	b.draw.connect(func():
		var a=PackedVector2Array([Vector2(4,27),Vector2(272,27),Vector2(271,3),Vector2(371,86),Vector2(273,171),Vector2(272,146),Vector2(4,146),Vector2(24,87)])
		a.append(a[0])
		b.draw_polyline(a,Color("#2b142899"),15,true)
		b.draw_colored_polygon(a,Color("#ff5a30") if b.is_hovered() else UI.RED)
		b.draw_polyline(a,UI.INK,7,true)
		b.draw_line(Vector2(18,36),Vector2(280,36),Color("#ff9770"),5,true)
		b.draw_line(Vector2(18,136),Vector2(280,136),Color("#c52330"),7,true)
	)
	b.mouse_entered.connect(b.queue_redraw)
	b.mouse_exited.connect(b.queue_redraw)
	UI.label(u,b,"LECIMY!",Rect2(30,18,268,131),89,UI.LIGHT,"marker")
	_hint(b,"Spacja  ·  Rekord %s m"%u.num(u.record()))

func _update_clock(d):
	_countdown.text="Dziś komplet" if d.taken>=5 else "Kolejna za "+Daily.remaining(d)
	for i in _segments.size():
		var bar=_segments[i]
		var fill=Daily.segment(d,i)
		bar.visible=fill>0.
		bar.size.x=maxf(2.,bar.get_parent().size.x*fill)

func refresh_crate(u):
	if is_instance_valid(crate):
		_hints.erase(crate)
		if owner_button==crate:
			owner_button=null
			tip.hide()
		remove_child(crate)
		crate.queue_free()
	_segments.clear()
	var d=Daily.progress(u.s)
	_stamp=d.day
	var polar=u.s.act==2
	var w=337 if polar else 213
	var pos=Rect2(18,708,w,167) if polar else Rect2(10,695,w,181)
	var id=Loot.preferred_box(u.s)
	var owned=u.s.chests
	var bar=Color("#123847") if polar else Color("#712e35")
	crate=UI.button(u,self,pos,u.go.bind("cargo"),"",30,bar)
	crate.name="Cargo"
	crate.add_theme_stylebox_override("normal",UI.plate(bar,17,5,5,UI.HONEY if owned else UI.INK))
	var art=Art.icon(u,crate,id,Rect2(6,15,134,103) if polar else Rect2(38,-6,137,93))
	art.pivot_offset=art.size*.5
	if _motion:
		crate.mouse_entered.connect(_pop.bind(art))
	var text="Skrzynki   ×%d"%owned
	var x=139 if polar else 6
	UI.label(u,crate,text,Rect2(x,10 if polar else 76,w-x-6,53),36 if polar else 33,UI.HONEY,"marker")
	_countdown=UI.label(u,crate,"Kolejna za 00:00",Rect2(x,61 if polar else 118,w-x-6,37),25 if polar else 22,UI.LIGHT)
	if polar:UI.label(u,crate,"Za grę dziś   %d / 5"%d.taken,Rect2(x,96,w-x-6,32),22,Color("#92e6dc"))
	var y=139 if polar else 155
	var bw=(w-46.)/5.
	for i in 5:
		var tick=UI.panel(crate,Rect2(13+(bw+5)*i,y,bw,12),Color("#301b2c"),4,0,0)
		_segments.append(UI.panel(tick,Rect2(0,0,bw,12),Color("#81ebbd") if i<d.taken else UI.HONEY,4,0,0))
	_update_clock(d)
	_hint(crate,"Skrzynki, relikty i ekwipunek   •   Dziś %d z 5 za czas gry"%d.taken)
