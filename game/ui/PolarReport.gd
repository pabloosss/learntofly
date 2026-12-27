extends Control

## W przystani przed lotem widać rekord, po lądowaniu wynik próby.
## Punkty na mapie są rozmieszczone według etapów, a nie skali kilometrów.
const UI=preload("res://ui/FarmUI.gd")
const Draft=preload("res://ui/Drafting.gd")
const World=preload("res://world/World.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Daily=preload("res://progression/DailyDrops.gd")
const Pilot=preload("res://ui/ResultPilot.gd")
const INK=Color("#112636")
const SEA=Color("#145269")
const DEEP=Color("#0d3245")
const ICE=Color("#9de8ef")
const MINT=Color("#7af0c6")
const PAPER=Color("#fff6dd")
const HONEY=UI.HONEY
const CORAL=Color("#fb6240")
const MAP_TOP=113
const STAMPS=[4,5,0,1,6,3]
var u
var report:bool
var target:Dictionary
var places=["Oaza"]+World.SOUTH_NAMES
var meters=[0]+World.SOUTH_STOPS
var measured:float
var points:Array[Vector2]=[]
var next_stop=1

func show_page(game,results:bool):
	u=game
	report=results
	target=u.target()
	measured=u.result.distance if report else u.record()
	if not target.is_empty():
		# Cel polowania znajduje się 600 m w głąb krainy.
		places.resize(3+u.s.boss_id)
		meters.resize(places.size())
		meters[-1]=target.x
		places[-1]=target.name
	for i in places.size():
		points.append(Vector2(143.+1314.*i/(places.size()-1),MAP_TOP+143.))
	while next_stop<meters.size()-1 and measured>=meters[next_stop]:
		next_stop+=1
	_header()
	_map()
	if report:_results()
	else:_briefing()

func _draw():
	Draft.quad(self,Rect2(0,0,1600,900),Color("#143b50"),Color("#0a2234"))
	Draft.graph(self,Rect2(0,0,1600,900),Color("#87d3e516"),42)
	draw_rect(Rect2(0,0,1600,99),INK)
	draw_rect(Rect2(0,96,1600,3),Color("#3c869c"))
	# Ilustrowany przekrój trasy, od słonecznej laguny do pól lodowych.
	draw_set_transform(Vector2(0,MAP_TOP))
	Draft.quad(self,Rect2(35,0,1530,278),Color("#319fbb"),Color("#b2eeef"))
	draw_polygon(PackedVector2Array([Vector2(35,0),Vector2(965,0),Vector2(965,163),Vector2(35,163)]),
		PackedColorArray([Color("#ffc984"),Color("#ffd38b00"),Color("#ffd38b00"),Color("#fff2ac")]))
	draw_circle(Vector2(141,90),62,Color("#fff0b442"),true,-1,true)
	draw_circle(Vector2(141,90),49,Color("#fff9d6"),true,-1,true)
	for j in 7:
		var x=211+j*179
		var y=35+25*sin(j*2.83)
		for p in [Vector3(-32,6,11),Vector3(-11,0,17),Vector3(10,4,14),Vector3(26,9,9)]:
			draw_circle(Vector2(x+p.x,y+p.y),p.z,Color("#eefafa"),true,-1,true)
		draw_line(Vector2(x-60,y+16),Vector2(x+53,y+16),Color("#eefafa"),5,true)
	for i in 12:
		var x=602.+i*77.
		var h=(40.+56.*absf(sin(i*1.72)))*minf(1.,.51+i*.093)
		var y=148.-h
		Draft.polygon(self,[x-105,160,x-23,y+25,x,y,x+13,y+17,x+23,y+19,x+105,160],Color("#689eb7"))
		Draft.polygon(self,[x-98,158,x,y,x-5,y+29,x-21,y+35,x-18,y+53,x-40,158],Color("#beebed"))
		Draft.polygon(self,[x-36,y+41,x,y,x+15,y+17,x+23,y+19,x+31,y+31,x+13,y+26,x+12,y+40,x-4,y+22,x-18,y+39,x-19,y+28],Color("#fcfffa"))
	Draft.quad(self,Rect2(35,138,1530,137),Color("#3298b3"),Color("#12768e"))
	Draft.polygon(self,[35,91,92,115,137,123,233,128,302,147,165,161,35,156],Color("#ffe092"),Color("#cc8440"),3.)
	for j in 2:
		var x=73.+135.*j
		draw_line(Vector2(x,134),Vector2(x-6,70),Color("#874127"),9,true)
		draw_set_transform(Vector2(x-6,MAP_TOP+69),.23*j-.08,Vector2.ONE*(1.-j*.26))
		Draft.polygon(self,[-44,14,-33,-6,-12,-12,-23,-29,-10,-24,0,-13,22,-24,38,-13,16,-11,41,0,46,19,21,6,6,2,9,25,-10,2,-27,4],Color("#84c862"),Color("#226352"),3.)
		draw_set_transform(Vector2(0,MAP_TOP))
	for j in 10:
		var x=608.+94.*j
		var y=150.-12.*sin(4.4*j)
		Draft.polygon(self,[x-45,y,x+36,y-14,x+31,y+7,x-16,y+11],Color("#6ccce7"))
		Draft.polygon(self,[x-45,y,x-14,y-13,x+17,y-18,x+36,y-14,x+18,y-6,x-13,y+1],Color("#eafefd"))
	for i in 31:
		var x=61+fposmod(i*219.,1452.)
		var y=148+14*(i%4)
		draw_line(Vector2(x,y),Vector2(x+23+i%17,y),Color("#edffff62"),3,true)
	draw_rect(Rect2(35,186,1530,89),DEEP)
	draw_line(Vector2(35,186),Vector2(1565,186),ICE,3,true)
	draw_rect(Rect2(35,0,1530,275),INK,false,6,true)
	for corner in [Vector2(49,14),Vector2(1551,14),Vector2(49,261),Vector2(1551,261)]:
		draw_circle(corner,6,INK,true,-1,true)
		draw_circle(corner-Vector2(0,1),4,Color("#a3cad2"),true,-1,true)
	draw_set_transform(Vector2.ZERO)

func _header():
	var title="Plan wyprawy" if target.is_empty() else "Polowanie"
	if report:
		title="Biegun zdobyty!" if u.result.won else "Nowy rekord!" if u.result.new_record else "Po locie"
		if u.result.boss:title="Mors pokonany!"
		UI.label(u,self,"AKT II   /   ANTARKTYDA",Rect2(38,17,334,62),31,ICE,"marker","left")
	else:
		UI.button(u,self,Rect2(33,14,219,66),u.go.bind("work"),"‹  Przystań",36,PAPER)
	UI.label(u,self,title,Rect2(380,4,836,85),71,PAPER,"marker")
	var day=u.result.day if report else u.progress.day(u.s)
	UI.label(u,self,"Dzień %s"%u.num(day),Rect2(1230,11,330,70),44,HONEY,"marker","right")

func _map():
	var previous=points[next_stop-1]
	var destination=points[next_stop]
	var fraction=clampf(inverse_lerp(meters[next_stop-1],meters[next_stop],measured),0.,1.)
	var mark=previous.lerp(destination,fraction)
	var line=Node2D.new()
	add_child(line)
	line.draw.connect(func():
		line.draw_line(points[0],points[-1],INK,14,true)
		line.draw_dashed_line(points[0],points[-1],PAPER,5,11,true,true)
		if mark.x>points[0].x:line.draw_line(points[0],mark,HONEY,8,true)
		for i in points.size():
			var p=points[i]
			line.draw_circle(p,41,INK,true,-1,true)
			line.draw_circle(p,37,HONEY if measured>=meters[i] else PAPER,true,-1,true)
			line.draw_set_transform(p,0.,Vector2.ONE*1.09)
			u.workshop._route_stamp(Draft,line,STAMPS[i])
			line.draw_set_transform(Vector2.ZERO)
	)
	var pin=Node2D.new()
	add_child(pin)
	pin.position=mark
	pin.draw.connect(func():
		Draft.polygon(pin,[-13,-58,13,-58,0,-35],CORAL,INK,4)
		pin.draw_circle(Vector2(0,-75),27,INK,true,-1,true)
		pin.draw_circle(Vector2(0,-75),23,CORAL,true,-1,true)
		Draft.polygon(pin,[-16,-78,16,-88,7,-63,-4,-70,-9,-66,-9,-73],PAPER,INK,1.9)
		pin.draw_line(Vector2(-9,-73),Vector2(15,-87),INK,1.8,true)
	)
	if u.s.motion:
		pin.position.y-=22.
		pin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(pin,"position:y",mark.y,.44)
	for i in points.size():
		var x=points[i].x-108
		UI.label(u,self,places[i],Rect2(x,MAP_TOP+189,216,40),31,HONEY if measured>=meters[i] else PAPER,"marker")
		UI.label(u,self,u.num(meters[i])+" m",Rect2(x,MAP_TOP+226,216,39),26,ICE)
	var caption=("Ten lot" if report else "Rekord")+"   "+u.num(measured)+" m"
	var stamp=UI.panel(self,Rect2(1133 if mark.x<1080 else 275,MAP_TOP+16,352,55),PAPER,12,4,2)
	UI.label(u,stamp,caption,Rect2(7,0,338,53),34,INK,"marker")

func _briefing():
	var roster=UI.panel(self,Rect2(34,410,952,323),PAPER,19,5,5)
	UI.label(u,roster,"Twój zestaw",Rect2(26,7,372,66),46,INK,"marker","left")
	UI.label(u,roster,"Wolne PN   "+u.num(u.s.lab.free),Rect2(446,11,477,55),34,SEA,"body","right")
	for i in 4:
		var item=u.gear(i)
		var x=21+229*i
		var part=UI.button(u,roster,Rect2(x,78,219,218),u.open_tree.bind(i,u.s.gear[i]),"",28,Color("#d3efec"))
		UI.label(u,part,u.workshop.SLOTS[i],Rect2(7,4,205,40),25,SEA)
		if item.art=="none":u.pic(part,["car","glider","rocket","crate"][i],Rect2(40,44,139,84))
		else:u.gear_pic(part,item,Rect2(23,37,173,96))
		UI.label(u,part,u.workshop._name(u,item),Rect2(7,127,205,43),29,INK,"marker")
		UI.label(u,part,"%s PN  ›"%u.num(u.s.lab.pn.get(item.id,0)),Rect2(6,167,207,41),26,SEA)
	var memo=UI.panel(self,Rect2(1002,410,564,323),Color("#ffdd86"),19,5,5)
	var title="Następny przystanek"
	var goal=places[next_stop]
	var note=["Każda część zbiera własne PN.","Kliknij część, by otworzyć drzewko."]
	if measured>=meters[-1]:
		title="Wolny lot"
		goal="Pobij rekord!"
	if not target.is_empty():
		title="Cel polowania"
		goal=target.name
		u.pic(memo,"foe%d"%target.art_id,Rect2(390,24,139,144))
		note=["Wysokość celu   %s m"%u.num(target.h),"Wymagana siła uderzenia   %s"%u.num(target.power)]
	elif u.gear(1).type=="wirnik":
		note=["Śmigło rusza samo.","%s   Pochyl do przodu       %s   Hamuj"%[u.controls.caption(1),u.controls.caption(0)]]
	else:
		u.pic(memo,"bird7",Rect2(359,29,170,93))
	UI.label(u,memo,title,Rect2(27,13,323,46),29,SEA,"body","left")
	UI.label(u,memo,goal,Rect2(26,52,342,80),59,INK,"marker","left")
	var distance=target.x if not target.is_empty() else meters[next_stop]
	if target.is_empty() and measured>=distance:distance=floori(measured)+1
	UI.label(u,memo,"Dystans   %s m"%u.num(distance),Rect2(26,129,432,47),32,INK,"body","left")
	for j in note.size():
		UI.label(u,memo,note[j],Rect2(26,190+46*j,510,45),30,INK,"body","left")
	var controls=u.controls
	var actions=[[controls.caption(0)+" / "+controls.caption(1),"Kąt lotu"],[controls.caption(2),"Wyrównaj"],[controls.caption(3),"Ciąg"]]
	for i in 3:
		var x=39+i*311
		var key=UI.panel(self,Rect2(x,780,129,65),ICE,11,4,4)
		UI.label(u,key,actions[i][0],Rect2(7,0,115,63),32,INK,"marker")
		UI.label(u,self,actions[i][1],Rect2(x+138,781,158,63),30,PAPER,"body","left")
	_launch("Start!",u.go.bind("flight"))

func _launch(label:String,action:Callable):
	var b=UI.button(u,self,Rect2(1057,760,506,105),action,"",52,CORAL)
	_plane(b)
	var ink=UI.label(u,b,label,Rect2(88,1,393,100),62,PAPER,"marker")
	ink.add_theme_color_override("font_outline_color",INK)
	ink.add_theme_constant_override("outline_size",6)

func _plane(b):
	b.draw.connect(func():
		Draft.polygon(b,[21,49,94,22,74,84,53,64,39,74,39,57],PAPER,INK,4)
		Draft.polygon(b,[39,74,39,57,94,22,49,62],ICE,INK,2)
	)

func _results():
	var r:Dictionary=u.result
	var sheet=UI.panel(self,Rect2(34,410,914,330),PAPER,19,5,5)
	UI.label(u,sheet,"Wyniki",Rect2(25,6,169,57),41,INK,"marker","left")
	UI.label(u,sheet,"Zarobek",Rect2(652,12,230,45),29,SEA,"body","right")
	if r.spins>0:UI.label(u,sheet,"Obroty   ×%d"%r.spins,Rect2(244,10,218,49),29,SEA)
	for i in 4:
		var y=66+48*i
		var amount=r[u.workshop.STATS[i]]
		var fill=clampf(float(amount)/maxf(1.,u.s.best[i]),0.,1.)
		var bar=UI.panel(sheet,Rect2(23,y,864.*fill,44),Color(u.workshop.PAINTS[i]),6,0,0)
		if u.s.motion and fill>0:
			bar.scale.x=.01
			bar.pivot_offset=Vector2.ZERO
			bar.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(bar,"scale:x",1.,.34+.09*i)
		var stat="Lot + woda" if i==2 and r.depth>0 else u.workshop.CATEGORIES[i]
		UI.label(u,sheet,stat,Rect2(35,y,253,43),29,INK,"body","left")
		UI.label(u,sheet,u.workshop._result_text(u,r,i),Rect2(300,y,291,43),30,INK,"body","right")
		UI.label(u,sheet,"+"+u.money(r.pays[i]),Rect2(607,y,267,43),30,SEA,"body","right")
	var extra="+%s EXP"%u.num(r.xp)
	if r.bp>0:extra+="    +%s PB"%u.num(r.bp)
	UI.label(u,sheet,extra,Rect2(26,262,377,53),31,SEA,"body","left")
	UI.label(u,sheet,"Razem    "+u.money(r.cash),Rect2(416,257,462,64),43,INK,"marker","right")
	var notes=UI.panel(self,Rect2(961,410,605,330),Color("#175368"),19,5,5)
	UI.label(u,notes,"+%s PN na część"%u.num(r.pn),Rect2(17,7,310,59),34,MINT,"marker")
	UI.label(u,notes,"+%s wolnych PN"%u.num(r.free_pn),Rect2(327,7,258,59),32,MINT,"marker")
	var drops:Dictionary=r.get("box_drops",{})
	if drops.is_empty():
		var daily=Daily.progress(u.s)
		var hint="Dzienny limit skrzynek zdobyty"
		if daily.taken<Daily.MINUTES.size():
			var mins=maxi(0,ceili(Daily.MINUTES[daily.taken]-daily.ms/60000.))
			hint="Następna skrzynka za %d min gry"%mins if mins>0 else "Skrzynka gotowa do zdobycia"
		UI.label(u,notes,hint,Rect2(15,76,571,51),31,PAPER)
		if u.s.motion:
			var bird=Pilot.new()
			bird.play(notes,r,u.workshop.finish_pose(r),u.platform.visual(u.s))
			bird.position=Vector2(305,245)
		else:u.pic(notes,"bird5" if r.new_record else "bird11",Rect2(199,133,205,107))
	else:
		# Przy pełnej ładowni przenosimy animację pilota na górny pasek.
		if u.s.motion:
			var bird=Pilot.new()
			bird.play(self,r,u.workshop.finish_pose(r),u.platform.visual(u.s))
			bird.position=Vector2(443,85)
			bird.scale=Vector2.ONE*.62
		else:u.pic(self,"bird5" if r.new_record else "bird11",Rect2(380,9,129,75))
		var block=UI.panel(notes,Rect2(15,68,575,176),Color("#ffe3a2"),15,4,0)
		var count=0
		for n in drops.values():count+=n
		var cols=drops.size()
		var step=minf(122.,314./cols)
		for j in cols:
			var id=drops.keys()[j]
			var left=12+(314.-step*cols)*.5+step*j
			var icon=Art.icon(u,block,id,Rect2(left,16,step,109))
			_appear(icon,u.s.motion,.08*j)
			UI.label(u,block,"×%d"%drops[id],Rect2(left,120,step,39),29,INK,"marker")
		UI.label(u,block,"Skrzynki   +%d"%count,Rect2(329,16,225,58),37,INK,"marker")
		if r.won or u.s.epilogue:
			UI.label(u,block,"W ekwipunku",Rect2(328,83,225,59),30,SEA)
		else:
			UI.button(u,block,Rect2(328,86,224,64),u.open_flight_boxes,"Do skrzynek",31,HONEY)
	if not r.get("unlocks",[]).is_empty():
		UI.button(u,notes,Rect2(15,258,575,56),u.go.bind("prizes"),"Osiągnięcia i nagrody   •   %d   ›"%r.unlocks.size(),27,PAPER)
	elif not r.message.is_empty():
		var tip=u.txt(notes,r.message,Rect2(23,250,560,71),24,"body",PAPER,"center")
		u.workshop._description(tip,r.message,24,71)
	if not r.get("unlocks",[]).is_empty() and not r.message.is_empty():
		var notice=u.txt(self,r.message,Rect2(38,836,883,61),23,"body",ICE,"center")
		u.workshop._description(notice,r.message,23,61)
	if r.won or u.s.epilogue:
		_launch("Dalej!",u.after_results)
	else:
		UI.button(u,self,Rect2(36,762,425,72),u.after_results,"‹   Przystań",36,PAPER)
		UI.button(u,self,Rect2(479,762,465,72),u.open_tree.bind(1,u.s.gear[1]),"Drzewko rozwoju   ›",36,MINT)
		_launch("Jeszcze raz!",u.retry)

static func _appear(icon:Control,motion:bool,delay:float):
	if not motion:return
	icon.pivot_offset=icon.size*.5
	icon.scale=Vector2.ONE*.62
	icon.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(icon,"scale",Vector2.ONE,.42).set_delay(delay)

# Przy papierowym raporcie z farmy miejsce na łup jest na prawym marginesie.
static func attach_tag(game,r:Dictionary):
	var drops:Dictionary=r.get("box_drops",{})
	if drops.is_empty():return
	var n=0
	for count in drops.values():n+=count
	var p=UI.panel(game,Rect2(1148,215,179,311),Color("#ffe3a2"),16,4,6)
	UI.label(game,p,"Skrzynki",Rect2(5,8,169,49),35,INK,"marker")
	UI.label(game,p,"+%s"%game.num(n),Rect2(8,52,163,45),33,SEA,"marker")
	var best=drops.keys()[0]
	for id in ["festive","gold","silver","wood"]:
		if drops.has(id):
			best=id
			break
	var icon=Art.icon(game,p,best,Rect2(14,99,151,117))
	_appear(icon,game.s.motion,0.)
	if game.s.epilogue or r.won:
		UI.label(game,p,"W ekwipunku",Rect2(6,231,167,48),26,INK)
	else:
		UI.button(game,p,Rect2(10,230,159,61),game.open_flight_boxes,"Do skrzynek",26,HONEY)
