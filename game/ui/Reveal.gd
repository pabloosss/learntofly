extends Control

## Gra przyznała już przedmiot i zapisała ekwipunek. Taśma korzysta
## z własnego generatora wyłącznie do narysowania sąsiadujących kart.
const Guide=preload("res://ui/RelicGuide.gd")
const UI=preload("res://ui/FarmUI.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Bird=preload("res://render/Costumes.gd")
const Loot=preload("res://progression/Loot.gd")
const STEEL=Color("#58718a")
const INK=UI.INK
const SKY=Color("#174657")
const MINT=Color("#83ebba")
const COPPER=Color("#c76232")
const BRASS=Color("#ffb638")
const STRIDE=236.
const STOP=23
const WINDUP=.46
const ROLL_SECONDS=3.68
const WINDOW=Rect2(114,213,1372,322)

var u
var furnace=false
var loss=false
var bonus=false
var tone:Color
var t=0.
var result:Dictionary
var before
var after
var prizes:Control
var fired=false

var reel:Control
var strip:Control
var machine:Control
var pin:Control
var cards:Array[Panel]=[]
var roll_time=0.
var offset=4.
var last_notch=4
var last_sound=-1.
var reveal_time=0.
var shown_hint=false

func setup(game,_section:int):
	u=game
	preload("res://ui/Shell.gd").scenery(u,self)
	for c in get_children():c.show_behind_parent=true
	result=u.outcome
	furnace=result.source=="forge"
	loss=result.prizes.is_empty()
	bonus=result.prizes.size()>1
	var tier=result.rank
	if bonus:tier=maxi(tier,Loot.info(result.prizes[1]).rank)
	tone=Color("#ff692e") if loss else Loot.COLORS[tier]
	if not u.s.motion:
		t=3.1
		_pop()
		set_process(false)
		return
	if furnace:
		before=Bird.preview(u,self,Rect2(125,238,371,419),u.platform.visual(u.s),"forge")
	else:_make_reel()

func _layer(parent:Control)->Control:
	var node=Control.new()
	node.size=size
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node

func _title(parent:Control,caption:String):
	# Skrzydełka tabliczki są wykonane z malowanej blachy.
	var sign=_layer(parent)
	sign.draw.connect(func():
		for side in [-1,1]:
			sign.draw_set_transform(Vector2(800,91),0,Vector2(side,1))
			for j in 3:
				var p=Vector2(302,2+j*22)
				var n=Vector2(467-j*31,j*15-53)
				var shape=PackedVector2Array([p-Vector2(10,31),n,n+Vector2(-12,33),p+Vector2(12,1),p-Vector2(10,31)])
				sign.draw_colored_polygon(shape,UI.LIGHT if j==0 else Color("#ffce64"))
				sign.draw_polyline(shape,INK,7,true)
		sign.draw_set_transform(Vector2.ZERO)
	)
	var plaque=UI.panel(sign,Rect2(459,34,682,114),SKY,25,7,9)
	plaque.add_theme_stylebox_override("panel",UI.plate(SKY,25,7,9,INK))
	plaque.draw.connect(func():
		plaque.draw_style_box(UI.plate(Color.TRANSPARENT,16,3,0,BRASS),Rect2(11,11,660,92))
		for x in [32,650]:_rivet(plaque,Vector2(x,57),10)
	)
	var head=UI.label(u,plaque,caption,Rect2(49,2,584,110),68,UI.HONEY,"marker")
	head.add_theme_constant_override("outline_size",6)
	head.add_theme_color_override("font_outline_color",INK)

static func _rivet(c,p,r):
	c.draw_circle(p,r+3,INK,true,-1,true)
	c.draw_circle(p,r,BRASS,true,-1,true)
	c.draw_line(p-Vector2(.44,.44)*r,p+Vector2(.44,.44)*r,INK,3,true)

func _make_reel():
	var rng=RandomNumberGenerator.new()
	rng.randomize()
	var sets=Loot.sets_for(result.source)
	var weights=PackedFloat32Array(Loot.weights(result.source))
	reel=_layer(self)
	_title(reel,Loot.info(result.source).name)
	machine=_layer(reel)
	machine.draw.connect(_conveyor)
	var slot=UI.panel(reel,WINDOW,INK,8,0,0)
	slot.clip_contents=true
	strip=_layer(slot)
	strip.size=Vector2((STOP+5)*STRIDE,WINDOW.size.y)
	for k in STOP+5:
		var id=result.prizes[0]
		if k!=STOP:
			var collection=sets[rng.randi_range(0,sets.size()-1)]
			id="r%d%d"%[collection,rng.rand_weighted(weights)]
		_card(id,k)
	pin=_layer(reel)
	pin.draw.connect(_pointer)
	before=Bird.preview(u,reel,Rect2(180,566,325,313),u.platform.visual(u.s),"reel")
	var hint=UI.label(u,reel,"1 relikt  •  1% szansy na dodatkowy strój",Rect2(921,623,561,66),32,UI.LIGHT)
	hint.add_theme_constant_override("outline_size",7)
	hint.add_theme_color_override("font_outline_color",INK)
	UI.button(u,reel,Rect2(1002,710,400,92),_skip,"Pomiń   ["+("A" if u.nav.pad else "Spacja")+"]",38,UI.HONEY)
	_advance(0.)

func _card(id:String,k:int):
	var item=Loot.info(id)
	var ink=Loot.COLORS[item.rank]
	var card=UI.panel(strip,Rect2(7+k*STRIDE,20,222,282),ink.lerp(UI.PAPER,.85),14,5,0)
	card.add_theme_stylebox_override("panel",UI.plate(ink.lerp(UI.PAPER,.87),14,5,0,ink))
	var top=UI.panel(card,Rect2(8,8,206,49),ink,8,0,0)
	UI.label(u,top,Loot.RARITY[item.rank],Rect2(1,-1,204,49),26,INK)
	Art.icon(u,card,id,Rect2(21,62,180,145))
	var band=UI.panel(card,Rect2(8,212,206,62),INK,9,0,0)
	UI.label(u,band,item.name,Rect2(3,0,200,60),29,UI.LIGHT)
	cards.append(card)

func _conveyor():
	var c=machine
	var open=smoothstep(.08,WINDUP,roll_time)
	# Bęben i napęd obracają się o kąt wynikający z drogi taśmy.
	c.draw_style_box(UI.plate(COPPER,42,8,10),Rect2(24,166,1552,413))
	c.draw_style_box(UI.plate(Color("#f79a49"),34,4,0),Rect2(35,178,1530,384))
	c.draw_style_box(UI.plate(Color("#253448"),18,6,0),Rect2(99,191,1402,365))
	for side in [-1,1]:
		var x=800+side*729
		for y in [209,539]:_rivet(c,Vector2(x,y),13)
		for y in [276,374,472]:
			var p=Vector2(x,y)
			c.draw_circle(p,41,INK,true,-1,true)
			c.draw_circle(p,35,STEEL,true,-1,true)
			c.draw_circle(p,24,INK,true,-1,true)
			for i in 6:
				var spoke=Vector2.from_angle(offset*2.7+TAU*i/6.)
				c.draw_line(p+spoke*15,p+spoke*33,Color("#abd4df"),8,true)
			_rivet(c,p,11)
	# Nacięcia w obu prowadnicach poruszają się razem z kartami.
	for j in 25:
		var x=126+j*59-fposmod(offset*STRIDE,59.)
		if x<115 or x>1482:continue
		for y in [202,546]:c.draw_line(Vector2(x,y),Vector2(x+10,y),STEEL,6,true)
	var wobble=sin(roll_time*39.)*6.*(1.-open)
	var bounce=sin(PI*open)
	var hood=Rect2(515+wobble,592-27*bounce,356,264)
	if open>.1:
		for i in 9:
			var a=fposmod(i*.61+roll_time*1.35,1.)
			var p=Vector2(693+sin(7.*i)*119.*a,714.-a*144.)
			var col=Color(UI.HONEY,sin(a*PI)*open)
			c.draw_line(p-Vector2(0,9),p+Vector2(0,9),col,5,true)
			c.draw_line(p-Vector2(6,0),p+Vector2(6,0),col,4,true)
	Art.chest(c,Loot.info(result.source).set_id,hood,open)

func _pointer():
	# Podwójna zapadka pozostaje w geometrycznym środku wycięcia.
	var lock=smoothstep(ROLL_SECONDS-.16,ROLL_SECONDS+.20,roll_time)
	for side in [-1,1]:
		var a=Vector2(800,374+side*(185.-9.*lock))
		pin.draw_set_transform(a,0,Vector2(1,side))
		var shape=PackedVector2Array([Vector2(-39,24),Vector2(39,24),Vector2(39,-7),Vector2(0,-51),
			Vector2(-39,-7),Vector2(-39,24)])
		pin.draw_colored_polygon(shape,BRASS.lerp(UI.LIGHT,lock))
		pin.draw_polyline(shape,INK,7,true)
		pin.draw_line(Vector2(-28,14),Vector2(28,14),UI.HONEY,6,true)
		pin.draw_circle(Vector2(0,-10),10,INK,true,-1,true)
		pin.draw_circle(Vector2(0,-10),5,MINT if lock>.8 else UI.RED,true,-1,true)
	pin.draw_set_transform(Vector2.ZERO)
	if lock>.01:
		var box=Rect2(676,WINDOW.position.y+7,248,308)
		pin.draw_style_box(UI.plate(Color.TRANSPARENT,22,6,0,Color(UI.HONEY,lock)),box)

func _advance(dt):
	roll_time+=dt
	var phase=clampf((roll_time-WINDUP)/(ROLL_SECONDS-WINDUP),0.,1.)
	# Po zwolnieniu zamka rozpędzamy taśmę, potem hamujemy do zera.
	var ease_in=.093
	var travel=phase*phase/(2.*ease_in) if phase<ease_in else phase-.5*ease_in
	var progress=travel/(1.-.5*ease_in)
	offset=lerpf(4.,STOP,1.-pow(maxf(0.,1.-progress),2.52))
	before.pilot.suspense=smoothstep(.03,1.,phase)
	before.pilot.watch(before.size*Vector2(.86+.1*sin(offset*PI),.02))
	strip.position.x=WINDOW.size.x*.5-(offset+.5)*STRIDE
	var lock=smoothstep(ROLL_SECONDS-.2,ROLL_SECONDS+.2,roll_time)
	for k in cards.size():
		var card=cards[k]
		var distance=absf(k-offset)
		card.visible=distance<3.6
		if not card.visible:continue
		var focus=1.-smoothstep(.0,.96,distance)
		var zoom=.94+focus*(.092+.021*lock)
		card.scale=Vector2.ONE*zoom
		var light=1.-.14*smoothstep(.1,2.4,distance)-.32*(1.-focus)*lock
		card.modulate=Color(light,light,light)
	if roundi(offset)!=last_notch:
		last_notch=roundi(offset)
		if roll_time-last_sound>.076:
			last_sound=roll_time
			u.sound("click")
	if roll_time>=ROLL_SECONDS and not shown_hint:
		shown_hint=true
		u.sound("buy")
	machine.queue_redraw()
	pin.queue_redraw()
	if roll_time>=ROLL_SECONDS+.44:_skip()

func _input(e):
	if furnace or fired:return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		_skip()

func accept():
	if not fired:_skip()
	else:u.nav.move(Vector2.ZERO)

func fly():accept()

func alt():
	if not is_instance_valid(prizes) or not prizes.has_node("More"):return
	if prizes.get_node("More").mouse_filter==Control.MOUSE_FILTER_STOP:u.repeat_box()

func _skip():
	if fired or furnace:return
	t=1.12
	_pop()

func _pop():
	if fired:return
	fired=true
	if reel:
		reel.hide()
		reel.queue_free()
	elif before:before.hide()
	reveal_time=t
	prizes=_layer(self)
	_title(prizes,"Piec dał czadu!" if loss else ("Udany przetop!" if furnace else "Relikt i strój!" if bonus else "Twój relikt!"))
	var mood="soot" if loss else ("bonus" if bonus else "wow" if result.rank>=3 else "happy")
	var box=Rect2(72,215,373,456) if not bonus else Rect2(7,267,329,353)
	after=Bird.preview(u,prizes,box,u.platform.visual(u.s),mood)
	if loss:
		var p=UI.panel(prizes,Rect2(994,294,534,269))
		p.rotation_degrees=3
		UI.label(u,p,"Tylko pióra ocalały.",Rect2(15,24,504,92),47,INK,"marker")
		u.txt(p,"Piec pochłonął 10 reliktów. Tym razem nie powstał nowy przedmiot.",Rect2(37,112,460,114),30,"body",INK,"center")
	else:
		for i in result.prizes.size():_prize(result.prizes[i],i)
	_actions()
	u.sound("smack" if loss else "win" if result.rank>=3 or bonus else "buy")
	queue_redraw()

func _prize(id:String,index:int):
	var item=Loot.info(id)
	var color=Loot.COLORS[item.rank]
	var qty=Loot.count(u.s,id)
	var fresh=qty==1 if furnace else id in result.get("new_items",[])
	var status="Nowy!" if fresh else "Duplikat"
	var x=335+index*584 if bonus else (961 if furnace else 520)
	var p=UI.panel(prizes,Rect2(x,179,560,529),UI.PAPER,25,7,10)
	p.rotation_degrees=-1.2 if index==0 else 1.4
	var ribbon=UI.panel(p,Rect2(20,18,520,59),color,14,4,2)
	var kind=Loot.RARITY[item.rank]+(" strój" if index else " relikt")
	UI.label(u,ribbon,kind,Rect2(13,0,300,58),33,INK,"body","left")
	var tag=UI.panel(ribbon,Rect2(317,6,195,46),INK,10,0,0)
	UI.label(u,tag,"%s  ×%d"%[status,qty],Rect2(3,0,189,46),27,MINT if fresh else UI.HONEY)
	Art.icon(u,p,id,Rect2(119,80,322,172))
	UI.label(u,p,item.name,Rect2(21,253,518,57),49,INK,"marker")
	var headline=Guide.headline(item) if not index else Loot.THEME[item.set_id]
	UI.label(u,p,headline,Rect2(16,310,528,45),33,SKY)
	var desc=Guide.detail(item) if not index else item.desc
	var tip=u.txt(p,desc,Rect2(22,357,516,76),24,"body",INK,"center")
	u.workshop._description(tip,desc,24,76)
	var full=not index and u.s.closet.active.size()>=5 and not Loot.equipped(u.s,id)
	var word="Załóż strój" if index else "Wybierz zamianę" if full else "Załóż relikt"
	var equip=UI.button(u,p,Rect2(51,443,458,67),u.locate_item.bind(id,true) if full else _wear.bind(id,p),word,32,MINT)
	equip.tooltip_text=Loot.THEME[item.set_id]+("   •   Przypisany do profilu" if result.get("bound",false) else "")
	equip.name="Equip"
	if index==0:equip.set_meta("nav_start",true)
	if Loot.equipped(u.s,id):_mark_worn(equip)
	if u.s.motion:
		var delay=.46 if index else 0.
		p.scale=Vector2.ONE*.03
		p.visible=false
		var arrival=p.create_tween()
		if delay>0:arrival.tween_interval(delay)
		arrival.tween_callback(p.show)
		arrival.tween_property(p,"scale",Vector2.ONE,.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _wear(id:String,card:Panel):
	if not fired or not card.is_inside_tree() or Loot.equipped(u.s,id):return
	if not u.wear_prize(id):return
	_mark_worn(card.get_node("Equip"))
	if Loot.info(id).kind=="skin":
		var area=after.get_rect()
		after.hide()
		after.queue_free()
		after=Bird.preview(u,prizes,area,id,"bonus")
	else:after.pilot.react("win")

func _mark_worn(b:Button):
	b.disabled=true
	b.mouse_default_cursor_shape=Control.CURSOR_ARROW
	b.add_theme_stylebox_override("disabled",UI.plate(Color("#c8dac8"),14,4,0))
	b.get_child(0).text="Założono"

func _actions():
	var again=not furnace and Loot.count(u.s,result.source)>0
	var left=195 if again else 404
	UI.button(u,prizes,Rect2(left,765,365,83),u.finish_prize,"Relikty" if furnace else "Moje skrzynki",35,UI.PAPER)
	var action=u.go.bind("locker",0) if loss else u.locate_item.bind(result.prizes[0])
	UI.button(u,prizes,Rect2(left+397,765,174 if bonus else 365,83),action,"Relikt" if bonus else "Relikty" if loss else "Pokaż relikt",34,UI.PAPER if again else UI.HONEY)
	if bonus:
		UI.button(u,prizes,Rect2(left+588,765,174,83),u.locate_item.bind(result.prizes[1]),"Strój",34,UI.PAPER if again else UI.HONEY)
	if again:
		var more=UI.button(u,prizes,Rect2(left+794,758,420,97),u.repeat_box,"Kolejna  ×%d   [%s]"%[Loot.count(u.s,result.source),"X" if u.nav.pad else "R"],34,UI.HONEY)
		more.tooltip_text=Loot.info(result.source).name+"   •   Zużyjesz 1 sztukę"
		# Przycisk leży pod „Pomiń”. Drugie kliknięcie nie może zużyć skrzynki.
		more.name="More"
		more.mouse_filter=Control.MOUSE_FILTER_IGNORE
		more.create_tween().tween_callback(func():more.mouse_filter=Control.MOUSE_FILTER_STOP).set_delay(.35)

func _process(dt):
	if not furnace and not fired:
		_advance(dt)
		return
	t+=dt
	if t>=1.12 and not fired:_pop()
	if fired and t-reveal_time>2.1:set_process(false)
	queue_redraw()

func _oven(origin):
	var shake=sin(46*t)*minf(1,t)*.042 if t<1.12 else 0.0
	draw_set_transform(origin,shake)
	var panel=UI.plate(STEEL,28,8,7)
	for x in [-139,98]:
		draw_style_box(panel,Rect2(x,140,51,60))
	draw_style_box(panel,Rect2(-179,-128,358,308))
	draw_style_box(UI.plate(INK,15,4,0),Rect2(-148,-12,296,151))
	var pulse=0.0 if fired and loss else .55+.41*sin(27*t)
	for j in 9:
		var h=24+pulse*(55+22*sin(j*6.92+t*15))
		draw_rect(Rect2(-128+j*29,122-h,23,h),Color("#575260") if fired and loss else Color("#ff6531").lerp(UI.HONEY,pulse))
	for k in 4:
		draw_circle(Vector2(-125+83*k,-78),23,INK,true,-1,true)
		draw_circle(Vector2(-125+83*k,-78),17,UI.HONEY if k*0.24<t else STEEL,true,-1,true)
	var blast=clampf((t-1.11)*3.,0.,1.) if loss else 0.0
	draw_set_transform(origin+Vector2(-80*blast,-193*blast),shake-blast*.62)
	draw_style_box(panel,Rect2(-109,-227,216,99))
	draw_style_box(UI.plate(Color("#d57641"),13,7,3),Rect2(-157,-260,311,53))
	draw_set_transform(Vector2.ZERO)

func _draw():
	draw_rect(Rect2(0,0,1600,900),Color("#20162bb0"))
	var o=Vector2(772,483) if furnace else Vector2(800,443)
	if fired:
		var delta=clampf(t-reveal_time,0.,2.1) if u.s.motion else 2.1
		for j in 20:
			var dir=Vector2.from_angle(j*TAU/20+.20*delta)
			draw_colored_polygon(PackedVector2Array([o,o+dir*974,o+dir.rotated(.129)*974]),Color(tone,.19))
		if delta<2.1:
			for k in 32+3*int(result.rank):
				var dir=Vector2.from_angle(k*2.4)
				var pos=o+dir*(110+(184+k%5*61)*delta)+Vector2(0,159*delta*delta-245*delta)
				if loss:
					draw_circle(pos,17+41*delta,Color(Color("#fe6029") if k%2 else UI.HONEY,maxf(0,1-delta)),true,-1,true)
				else:
					draw_line(pos,pos+dir*22,Color(tone if k%3 else UI.HONEY,1.-delta/2.1),9,true)
	if furnace:_oven(o)
	elif fired and not bonus:
		Art.chest(self,Loot.info(result.source).set_id,Rect2(1119,269,399,340),1.)
