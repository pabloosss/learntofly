extends "res://ui/Page.gd"

const Enemies = preload("res://enemies/Enemies.gd")

const Progression = preload("res://progression/Progression.gd")
const DULL = "#687278"

# Lewa strona jest spisem. Na przypiętej kartce po prawej zmienia się
# wyłącznie opis wybranego obiektu, bez ponownego animowania strony.
func _line(u,p,text,rect,px=30,face="body",ink=INK,align="left"):
	px = fit_size(u.fonts[face], str(text), px, rect.size.x - 4, 15)
	var l=u.txt(p,text,rect,px,face,ink,align)
	l.autowrap_mode=TextServer.AUTOWRAP_OFF
	return l

func _ink(p,pts,color,width=2.0):
	var line=Line2D.new()
	line.points=PackedVector2Array(pts)
	line.default_color=Color(color)
	line.width=width
	line.antialiased=true
	p.add_child(line)
	return line

func _case(u,heading,summary,style):
	var p=u.paper(Rect2(41,40,763,720),-1.0,style,"tape")
	_line(u,p,heading,Rect2(34,12,474,86),64,"hand",BLUE)
	_line(u,p,summary,Rect2(519,16,207,80),45,"marker",TEAL,"right")
	_ink(p,[Vector2(35,97),Vector2(725,94)],"#51647386")
	_ink(p,[Vector2(36,101),Vector2(316,97)],"#516473b0",1.3)
	var nav=u.paper(Rect2(821,38,426,81),1.0,"plain","")
	var tabs=[["Wyzwania","challenges",10,151],["Medale","medals",166,126],["Sklep","bonus",298,114]]
	if u.s.act==2:tabs=[["Wyzwania","challenges",10,206],["Medale","medals",220,192]]
	for a in tabs:
		var active=u.page==a[1]
		var b=u.btn(nav,a[0],Rect2(a[2],11,a[3],58),u.go.bind(a[1]),34,"active" if active else "text")
		if active:
			_ink(b,[Vector2(12,53),Vector2(a[3]-10,50)],BLUE)
	var card=u.paper(Rect2(826,148,411,497),1.3,"yellow","pin")
	var panel=Control.new()
	panel.size=card.size
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_child(panel)
	if u.page=="challenges" and u.s.act==2:
		u.btn(u,"Kontrakty",Rect2(820,673,194,75),u.go.bind("contracts"),37,"box")
		u.btn(u,"Kurnik" if u.sub_from_hub else "Warsztat",Rect2(1032,673,212,75),u.leave_sheet,39,"back")
	else:
		u.btn(u,"Kurnik" if u.sub_from_hub else "Do warsztatu",Rect2(856,673,357,78),u.leave_sheet,42,"back").rotation_degrees=-1.5
	return [p,panel]

func _clear(panel):
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()

func _detail(u,p,name,art,desc):
	_clear(p)
	_line(u,p,name,Rect2(22,34,367,62),44,"hand",BLUE,"center")
	u.pic(p,art,Rect2(115,100,181,114)).rotation_degrees=-5
	u.txt(p,desc,Rect2(27,218,357,111),24,"body",INK,"center")

func _goal(u,p,value,goal,done,reward,unit=""):
	var amount=clampf(float(value)/goal,0.0,1.0)
	var label="Zaliczone!" if done else "Postęp   %s / %s%s"%[u.num(floorf(value*10.0)/10.0),u.num(goal),unit]
	_line(u,p,label,Rect2(32,329,347,45),31,"hand",TEAL if done else BLUE,"center")
	u.bar(p,Rect2(43,373,325,35),10.0 if done else 10.0*amount)
	if done:u.pic(p,"check",Rect2(24,422,51,43))
	_line(u,p,("Zdobyto  " if done else "Nagroda  ")+reward,Rect2(57,410,305,65),36,"hand",TEAL if done else RED,"center")

func _preview(b,cb):
	b.mouse_entered.connect(cb)
	b.pressed.connect(cb)

func _trial_info(u,p,idx,row,k):
	var t=Progression.TRIALS[row]
	var goal=t[3][k]
	var desc=t[5]
	if row==4:
		var enemy=Enemies.FOES[int(goal)-1]
		desc="%s   •   %s m\nRozbij cel na wysokości do %d m. Wymagana siła wynosi %d."%[enemy.name,u.num(enemy.x),enemy.h,enemy.power]
	elif row==5:
		desc="Rozbij %d przeszkody w jednym locie. Możesz powtórzyć trasę w trybie Seria."%goal if goal<5 else "Rozbij 5 przeszkód w jednym locie. Możesz powtórzyć trasę w trybie Seria."
	elif row==6:
		desc="Odbij się od wody %s w jednym locie. Wyrównaj tuż nad falami."%("raz" if goal==1 else "dwa razy")
	else:
		desc=desc%(u.num(goal)+t[2])
	_detail(u,p,t[0]+" "+Progression.ROMAN[k],t[6],desc)
	_goal(u,p,u.s.journey.get(t[1],0),goal,idx in u.s.trials,u.money(Progression.PRIZES[t[4][k]]),t[2])

func _trials(u):
	var sheets=_case(u,"Wyzwania","%d / 35"%u.s.trials.size(),"plain")
	var p=sheets[0]
	var box=sheets[1]
	var id=0
	var first=true
	for row in range(Progression.TRIALS.size()):
		var t=Progression.TRIALS[row]
		var y=114+row*58
		_line(u,p,t[0],Rect2(32,y,178,51),31,"body",INK)
		var count=t[3].size()
		var tick=514.0/count
		for k in range(count):
			var done=id in u.s.trials
			var goal=t[3][k]
			var label=u.num(goal)+t[2]
			if row==4:label="%s m"%u.num(Enemies.FOES[int(goal)-1].x)
			if row in [5,6]:label="%d×"%goal
			var b=u.btn(p,"",Rect2(212+k*tick,y,tick-6,50),func():pass,28,"buy" if done else "tab")
			var c=TEAL if done else BLUE
			_line(u,b,label,Rect2(2,0,tick-10,48),26,"body",c,"center")
			if done:
				u.pic(b,"check",Rect2(tick-25,-4,23,20)).rotation_degrees=-9
			var cb=_trial_info.bind(u,box,id,row,k)
			_preview(b,cb)
			if first and (not done or id==34):
				cb.call()
				first=false
			id+=1
	_ink(p,[Vector2(35,648),Vector2(723,650)],"#51647386")
	_line(u,p,"Każde wyzwanie daje jednorazową premię po locie.",Rect2(34,650,690,59),29,"hand",TEAL,"center")

func _medallion(canvas,rank,done,scale_factor=1.0):
	var ribbon=Color(["#ca5942","#387c9c","#418b79","#996491","#476b9c"][rank%5]) if done else Color("#abb8b6")
	var edge=Color("#874918" if done else "#718586")
	var outside=Color("#efa83a" if done else "#bac8c5")
	var inside=Color("#ffe393" if done else "#e6ede8")
	if done and rank==4:
		inside=Color("#f9e4bc")
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale_factor)
	for side in [-1,1]:
		var pts=PackedVector2Array([Vector2(0,-10),Vector2(12*side,-37),Vector2(29*side,-37),Vector2(11*side,-3)])
		canvas.draw_colored_polygon(pts,ribbon)
		canvas.draw_line(Vector2(19*side,-36),Vector2(6*side,-9),Color("#fff9d6c5"),3,true)
	canvas.draw_circle(Vector2(1,3),28,Color("#263b4a32"),true,-1,true)
	canvas.draw_circle(Vector2.ZERO,27.5,edge,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,25.9,outside,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,21.3,inside,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,21.3,edge,false,1.1,true)
	canvas.draw_arc(Vector2.ZERO,24,-2.8,-1.7,19,Color("#ffffffcd"),2,true)
	canvas.draw_arc(Vector2.ZERO,24,0.2,1.1,19,Color("#54312647"),2,true)
	canvas.draw_set_transform(Vector2.ZERO)

func _coin(u,p,i,x,y,scale_factor=1.0):
	var done=i in u.s.badges
	var circle=Node2D.new()
	circle.position=Vector2(x,y)
	circle.draw.connect(_medallion.bind(circle,i/10,done,scale_factor))
	p.add_child(circle)
	var w=34*scale_factor
	var image=u.pic(p,Progression.MEDALS[i][5],Rect2(x-w/2,y-w/2,w,w))
	if not done:
		image.modulate=Color("#536574ab")
	image.rotation_degrees=-6+3*(i%5)

func _medal_info(u,p,i,pressed=false):
	var m=Progression.MEDALS[i]
	var before = u.s.duplicate(true) if pressed and i==49 else {}
	if pressed and u.progress.unlock_secret(u.s, i):
		preload("res://progression/Loot.gd").reward(u.s,"silver")
		if not u._commit_change(before):return
		u.go("medals",49)
		u.sound("buy")
		return
	_clear(p)
	_line(u,p,m[0],Rect2(25,36,361,65),43,"hand",BLUE,"center")
	_coin(u,p,i,206,171,1.8)
	var desc="Wystarczyło kliknąć ten medal!" if i==49 and i in u.s.badges else m[4]
	u.txt(p,desc,Rect2(31,225,349,100),25,"body",INK,"center")
	var value=u.s.journey.get(m[1],0)
	if m[1]=="points":value=u.progress.earned_points(u.s)
	_goal(u,p,value,m[2],i in u.s.badges,"%d PB"%m[3])

func _medals(u,index):
	var sheets=_case(u,"Medale","%d / 50"%u.s.badges.size(),"plain")
	var p=sheets[0]
	var box=sheets[1]
	for i in range(Progression.MEDALS.size()):
		var y=118+105*(i/10)
		var b=u.btn(p,"",Rect2(28+71*(i%10),y,69,101),_medal_info.bind(u,box,i,true))
		_coin(u,b,i,34,42)
		_line(u,b,"%02d"%(i+1),Rect2(7,70,55,26),21,"body",TEAL if i in u.s.badges else DULL,"center")
		b.mouse_entered.connect(_medal_info.bind(u,box,i))
	_ink(p,[Vector2(34,648),Vector2(725,650)],"#51647386")
	_line(u,p,"Najedź na medal, żeby sprawdzić warunek.",Rect2(35,647,496,65),28,"hand",BLUE)
	_line(u,p,"%d PB"%u.s.bp,Rect2(536,648,180,60),37,"marker",TEAL,"right")
	_medal_info(u,box,clampi(index,0,49))


# Ilustracje mają ten sam obrys na półce i w zbliżeniu. Numer na
# kalendarzu i ustawienie rampy zależą od zakupów w tym zapisie.
class Drawing extends Control:
	const C=Color("#2b3a43")
	const PAPER=Color("#fffcde")
	const CORAL=Color("#ed7058")
	const GOLD=Color("#ffbe55")
	const SKY=Color("#8cd1da")
	const OCEAN=Color("#42788d")
	var item=0
	var day_number=0
	var ramp=0.0

	func ring(x,y,r,col,w=2.2):
		draw_circle(Vector2(x,y),r,col,true,-1,true)
		draw_circle(Vector2(x,y),r,C,false,w,true)

	func pen(points,color=C,w=2.0):
		var path=PackedVector2Array()
		for i in range(0,points.size(),2):
			path.append(Vector2(points[i],points[i+1]))
		draw_polyline(path,color,w,true)

	func card(points,col):
		var path=PackedVector2Array()
		for i in range(0,points.size(),2):
			path.append(Vector2(points[i],points[i+1]))
		draw_colored_polygon(path,col)
		path.append(path[0])
		draw_polyline(path,C,2.1,true)

	func _draw():
		draw_set_transform(size*0.5,0.0,Vector2.ONE*size.y/66.0)
		match item:
			0:
				card([-27,-20,26,-20,30,26,-25,28],SKY)
				card([-29,-24,24,-24,26,23,-28,25],PAPER)
				card([-29,-24,24,-24,25,-13,-28,-12],CORAL)
				for x in [-18,0,17]:
					ring(x,-18,2.6,PAPER,1.3)
					pen([x,-18,x-1,-28,x+2,-30],C,3)
				var n=day_number
				if n<0:pen([-19,5,-10,5],C,3)
				if n==0:
					draw_arc(Vector2(0,5),10,0,TAU,33,C,3,true)
				elif n==-1:pen([0,2,7,-5,7,16,0,16,14,16],C,3.5)
				else:pen([-1,1,1,-4,7,-6,13,-4,14,1,10,7,0,16,16,16],C,3.5)
			1,9:
				card([-30,-22,19,-28,30,17,28,21,-21,29,-25,27],OCEAN)
				card([-23,13,22,10,26,18,-20,25,-24,24],PAPER)
				card([-29,-23,18,-29,26,12,-21,20],GOLD if item==9 else SKY)
				pen([-22,-24,-14,18])
				if item==1:
					pen([11,-16,3,-18,-3,-15,-4,-11,0,-8,10,-7,14,-4,13,0,8,3,-1,3],C,3)
					pen([2,-22,8,8],C,2.4)
				else:
					draw_arc(Vector2(5,-9),10,2.2,7.23,31,C,3.4,true)
					pen([-6,4,0,3,-1,-1,0,3,-6,4],C,3.4)
					pen([11,-2,11,2,17,1],C,3.4)
				pen([-12,21,-10,29,-6,26,-1,28,-2,20],CORAL,3.5)
			2:
				card([-28,20,-21,3,-13,-5,-16,4,-8,-11,4,-18,0,-9,10,-21,27,-26,35,-26,32,-13,27,-5,19,-7,24,-2,13,7,1,9,5,12,-7,16,-14,15,-15,18],CORAL)
				pen([-26,18,-15,8,5,-8,26,-21],GOLD,5.4)
				pen([-37,28,-12,7,14,-13],C,2.8)
				pen([-35,27,-18,11],PAPER,1.2)
				pen([16,-18,26,-22],PAPER,1.8)
			4:
				ring(-5,1,28,PAPER)
				ring(-5,1,22,CORAL,1.3)
				ring(-5,1,15,PAPER,1.3)
				ring(-5,1,8,CORAL,1.3)
				pen([-5,1,34,-23],C,3.6)
				card([17,-13,19,-21,32,-28,30,-21,38,-20,25,-12],SKY)
			5:
				card([-31,11,14,-21,31,-1,-17,24],SKY)
				card([-34,8,-20,-2,-8,17,-22,25],CORAL)
				card([-41,15,-34,10,-25,22,-32,27],GOLD)
				pen([12,-21,20,-26,36,-4,30,0])
				pen([-11,2,9,-12],PAPER,4)
				for i in range(3):pen([17+i*3,-24+i*4,25+i*3,-28+i*4],C,1.4)
			6:
				ring(0,1,22,OCEAN)
				draw_circle(Vector2(-4,-3),16,SKY,true,-1,true)
				draw_arc(Vector2(-1,1),16,3.5,4.6,18,PAPER,3,true)
				pen([-21,-3,-33,-3,-41,1,-40,6,-34,10,-21,12,4,10,29,6,40,0,41,-5,35,-8,21,-9],C,3.1)
				pen([-38,6,-28,9,-10,10,19,7,36,1],GOLD,3.5)
				ring(29,-21,6,GOLD,1.5)
				ring(-28,22,4,CORAL,1.5)
			8:
				var tip=Vector2(35,-7-clampf(ramp*0.53,-5.3,15.9))
				card([-35,14,35,tip.y,35,18,-35,19],GOLD)
				card([-38,10,36,tip.y-5,39,tip.y+1,-36,16],SKY)
				pen([8,6,25,15,28,0])
				pen([-38,22,43,21],C,2.6)
				pen([-35,3,-14,-13,8,-21,17,-21,11,-26,18,-21,12,-15],CORAL,3)
			10:
				card([-38,-19,36,-20,38,20,-36,23],C)
				card([-34,-15,32,-16,33,6,-32,8],PAPER)
				for x in [-21,20]:
					ring(x,-5,9,OCEAN)
					ring(x,-5,4,PAPER,1.5)
				card([-10,-12,9,-12,9,3,-10,3],CORAL)
				pen([-23,14,22,13],SKY,4.5)
				pen([27,13,31,13],GOLD,4.5)
			11:
				ring(0,0,29,OCEAN)
				ring(0,0,24,PAPER,1.6)
				for i in range(11):
					var ray=Vector2.from_angle(2.35+0.47*i)
					draw_line(ray*17,ray*22,C if i<8 else CORAL,2.3,true)
				pen([-6,7,12,-15],CORAL,3.7)
				ring(0,0,3.6,GOLD,1.5)
				pen([-6,14,6,14],C,3.5)

func _icon(u,p,i,r):
	if i in [3,7]:
		return u.pic(p,"jet" if i==3 else "tank",r)
	var drawing=Drawing.new()
	drawing.item=i
	drawing.day_number=-mini(2,u.s.perks[0])
	drawing.ramp=u.s.ramp_angle
	drawing.size=r.size
	drawing.pivot_offset=r.size*0.5
	drawing.position=r.position
	drawing.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_child(drawing)
	return drawing

func _effect(index,level):
	if index==0:return "Dzień %d na starcie"%(1-level)
	var percent=[0,5,-10,5,15,-10,-10.0/3.0,5][index]*level
	var value=("%.1f"%percent).replace(".",",") if index==6 and level%3!=0 else str(roundi(percent))
	return Progression.ITEMS[index][4].capitalize()+"  "+("+" if percent>0 else "")+value+"%"

func _angle(u,p,sketch):
	var slider=HSlider.new()
	slider.min_value=-10
	slider.max_value=30
	slider.step=1
	slider.size=Vector2(311,31)
	slider.position=Vector2(50,380)
	slider.value=u.s.ramp_angle
	slider.tick_count=9
	slider.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	p.add_child(slider)
	var angle=_line(u,p,"Korekta   %+d°"%int(slider.value),Rect2(24,323,363,52),36,"hand",TEAL,"center")
	slider.value_changed.connect(func(v):
		u.s.ramp_angle=v
		sketch.ramp=v
		sketch.queue_redraw()
		angle.text="Korekta   %+d°"%int(v)
	)
	slider.drag_ended.connect(func(changed):
		if changed:u.save_game()
	)
	slider.focus_exited.connect(u.save_game)
	u.btn(p,"Przywróć 0°",Rect2(93,424,225,50),func():
		slider.value=0.0
		u.save_game()
	,30,"box")

func _shop_info(u,p,i,marks):
	var item=Progression.ITEMS[i]
	var level=u.s.perks[i]
	var full=level==item[2].size()
	for k in range(marks.size()):marks[k].visible=k==i
	_clear(p)
	_line(u,p,item[0],Rect2(22,34,367,62),44,"hand",BLUE,"center")
	var sketch=_icon(u,p,i,Rect2(115,100,181,114))
	sketch.rotation_degrees=-5
	u.txt(p,item[3],Rect2(27,218,357,111),24,"body",INK,"center")
	if i<8:
		var effect=_effect(i,level if full else level+1)
		_line(u,p,effect if full else "Po zakupie   •   "+effect,Rect2(21,324,369,62),32,"hand",TEAL,"center")
	if full:
		if i==8:
			_angle(u,p,sketch)
		elif i==10:
			var choices=["Jesień","Oaza","Biegun"]
			var count=1+int(u.s.get("oasis_done",u.s.act==2))+int(u.s.finished or u.s.get("old_finished",false))
			_line(u,p,"Odkryte sceny   %d / 3"%count,Rect2(27,324,355,56),32,"hand",BLUE,"center")
			for k in range(count):
				u.btn(p,choices[k],Rect2(25+k*(364.0/count),390,357.0/count,69),u.go.bind("archive",k),30,"go")
		else:
			u.pic(p,"check",Rect2(67,404,58,51))
			_line(u,p,"Pełny poziom" if i<8 else "Odblokowano",Rect2(139,391,231,71),35,"hand",TEAL)
		return
	var cost=item[2][level]
	var can=u.s.bp>=cost
	var title="Kup za %d PB"%cost if can else "Brakuje %d PB"%(cost-u.s.bp)
	var action=u.btn(p,title,Rect2(43,389,325,72),u.progress.buy.bind(u,i),38,"go" if can else "box")
	if not can:
		action.disabled=true
		action.mouse_default_cursor_shape=Control.CURSOR_ARROW
		action.add_theme_color_override("font_disabled_color",Color(RED))

func _shop(u,index):
	var sheets=_case(u,"Sklep bonusowy","%d PB"%u.s.bp,"grid")
	var p=sheets[0]
	var box=sheets[1]
	var marks=[]
	for i in range(Progression.ITEMS.size()):
		var item=Progression.ITEMS[i]
		var level=u.s.perks[i]
		var full=level==item[2].size()
		var pos=Vector2(29+(i%4)*178,117+(i/4)*176)
		var b=u.btn(p,"",Rect2(pos,Vector2(169,165)),_shop_info.bind(u,box,i,marks))
		var mark=Polygon2D.new()
		mark.polygon=PackedVector2Array([Vector2(1,3),Vector2(168,0),Vector2(166,165),Vector2(3,163)])
		mark.color=Color("#ffdd72aa")
		b.add_child(mark)
		marks.append(mark)
		_line(u,b,item[0],Rect2(3,0,163,43),29,"hand",BLUE,"center")
		_icon(u,b,i,Rect2(27,44,115,69)).rotation_degrees=-5+3*(i%4)
		_line(u,b,"Kupiono" if full else "%d PB"%item[2][level],Rect2(7,117,155,44),27,"body",TEAL if full or u.s.bp>=item[2][level] else DULL,"center")
		if item[2].size()==3:
			for k in range(3):
				var x=44+k*29
				_ink(b,[Vector2(x,116),Vector2(x+22,115)],TEAL if k<level else "#465a6e44",4.0)
		if full:u.pic(b,"check",Rect2(131,89,29,26))
		if i%4!=3:_ink(p,[pos+Vector2(173,6),pos+Vector2(172,159)],"#35454c42",1.5)
		if i%4==0:_ink(p,[pos+Vector2(3,170),pos+Vector2(699,168)],"#35454c5c",1.5)
	var copy="Zdobywaj PB za medale, trafienia i rekordy w Arcade."
	if u.s.bonus.size()>0:copy="Zachowujesz też bonusy z poprzedniej wersji gry."
	_line(u,p,copy,Rect2(29,649,704,60),29,"hand",TEAL,"center")
	_shop_info(u,box,clampi(index,0,Progression.ITEMS.size()-1),marks)

func show_page(u,page,arg):
	match page:
		"challenges":_trials(u)
		"medals":_medals(u,arg)
		"bonus":_shop(u,arg)
