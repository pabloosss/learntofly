extends Control

## Wynik w zapisie poprzedza animację, więc Esc nie pozwala powtórzyć losowania.
const UI=preload("res://ui/FarmUI.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Bird=preload("res://render/Costumes.gd")
const Loot=preload("res://progression/Loot.gd")
const STEEL=Color("#58718a")
const INK=UI.INK
var u
var furnace=false
var loss=false
var tone:Color
var t=0.0
var result:Dictionary
var before
var after
var prizes
var fired=false

const STRIDE=204.0
const STOP=26
const ROLL_SECONDS=3.45
var reel:Control
var strip:Control
var winner:Panel
var roll_time=0.0
var last_notch=4
var last_sound=-1.0

func setup(game,section:int):
	u=game
	result=u.outcome
	furnace=result.source=="forge"
	loss=result.prizes.is_empty()
	var tier=result.rank
	if result.prizes.size()>1:tier=maxi(tier,Loot.info(result.prizes[1]).rank)
	tone=Color("#ff692e") if loss else Loot.COLORS[tier]
	before=Bird.preview(u,self,Rect2(125,238,371,419),u.platform.visual(u.s),"forge" if furnace else "reel")
	after=Bird.preview(u,self,Rect2(125,238,371,419),u.platform.visual(u.s),"soot" if loss else ("bonus" if result.prizes.size()>1 else "wow" if tier>=3 else "happy"))
	after.hide()
	prizes=Control.new()
	prizes.size=size
	prizes.mouse_filter=Control.MOUSE_FILTER_IGNORE
	prizes.pivot_offset=Vector2(812,452)
	add_child(prizes)
	prizes.hide()
	var title="Piec dał czadu!" if loss else ("Udany przetop!" if furnace else "Strój w bonusie!" if result.prizes.size()>1 else "Nowy łup!")
	var header=UI.label(u,prizes,title,Rect2(174,35,1250,136),89,UI.HONEY,"marker")
	header.add_theme_constant_override("outline_size",13)
	header.add_theme_color_override("font_outline_color",INK)
	if loss:
		var p=UI.panel(prizes,Rect2(951,294,541,269))
		p.rotation_degrees=3
		UI.label(u,p,"Tylko pióra ocalały.",Rect2(17,24,507,92),47,INK,"marker")
		u.txt(p,"Piec pochłonął 10 reliktów. Tym razem nie powstał nowy przedmiot.",Rect2(39,112,463,114),30,"body",INK,"center")
	for i in result.prizes.size():
		var id=result.prizes[i]
		var item=Loot.info(id)
		var x=808 if result.prizes.size()==1 else 502+i*486
		var p=UI.panel(prizes,Rect2(x,198,462,449),UI.PAPER,20,6,9)
		p.rotation_degrees=-2 if i==0 else 3
		var band=UI.panel(p,Rect2(33,16,396,54),Loot.COLORS[item.rank],12,4,0)
		UI.label(u,band,Loot.RARITY[item.rank],Rect2(0,0,396,54),31)
		Art.icon(u,p,id,Rect2(87,78,288,207))
		UI.label(u,p,item.name,Rect2(22,291,418,63),42,INK,"marker")
		u.txt(p,item.desc,Rect2(29,354,404,76),27,"body",INK,"center")
	UI.button(u,prizes,Rect2(532,748,327,81),u.finish_prize,"Wróć do pieca" if furnace else "Moje skrzynki",35,UI.PAPER)
	UI.button(u,prizes,Rect2(889,748,327,81),u.go.bind("locker",1 if result.prizes.size()>1 else 0),"Garderoba" if result.prizes.size()>1 else "Relikty",36,UI.HONEY)
	if not furnace and u.s.motion:_make_reel()
	if not u.s.motion:
		t=2.2
		_pop()
		set_process(false)

# Nagroda już należy do gracza. Sąsiednie karty są wyłącznie dekoracją.
func _make_reel():
	var rng=RandomNumberGenerator.new()
	rng.randomize()
	var sets=Loot.sets_for(result.source)
	var weights=PackedFloat32Array(Loot.weights(result.source))
	before.position=Vector2(309,552)
	before.size=Vector2(243,296)
	reel=Control.new()
	reel.size=size
	reel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(reel)
	var title=UI.label(u,reel,Loot.info(result.source).name,Rect2(115,38,1370,119),78,UI.HONEY,"marker")
	title.add_theme_constant_override("outline_size",11)
	title.add_theme_color_override("font_outline_color",INK)
	var frame=UI.panel(reel,Rect2(58,180,1484,351),Color("#c86834"),24,8,10)
	for x in [22,1462]:
		for y in [23,327]:
			var bolt=UI.panel(frame,Rect2(x-8,y-8,16,16),UI.HONEY,8,3,0)
			bolt.rotation=.32
	var slot_view=UI.panel(frame,Rect2(37,25,1410,301),INK,9,0,0)
	slot_view.clip_contents=true
	strip=Control.new()
	strip.size=Vector2((STOP+5)*STRIDE,301)
	strip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	slot_view.add_child(strip)
	for k in STOP+5:
		var id=result.prizes[0]
		if k!=STOP:
			var collection=sets[rng.randi_range(0,sets.size()-1)]
			id="r%d%d"%[collection,rng.rand_weighted(weights)]
		var item=Loot.info(id)
		var ink=Loot.COLORS[item.rank]
		var card=UI.panel(strip,Rect2(5+k*STRIDE,12,194,277),ink.lerp(UI.PAPER,.83),14,5,0)
		card.add_theme_stylebox_override("panel",UI.plate(ink.lerp(UI.PAPER,.83),14,5,0,ink))
		Art.icon(u,card,id,Rect2(15,21,164,151))
		UI.label(u,card,item.name,Rect2(7,171,180,49),27,INK)
		var band=UI.panel(card,Rect2(6,221,182,50),ink,10,0,0)
		UI.label(u,band,Loot.RARITY[item.rank],Rect2(4,0,174,49),24,INK if ink.get_luminance()>.33 else UI.LIGHT)
		if k==STOP:winner=card
	var pin=Control.new()
	pin.mouse_filter=Control.MOUSE_FILTER_IGNORE
	reel.add_child(pin)
	pin.draw.connect(_pointer.bind(pin))
	UI.button(u,reel,Rect2(1027,682,349,83),_skip,"Pomiń   [Spacja]",36,UI.HONEY)
	_advance(0.0)

func _pointer(pin):
	for side in [-1,1]:
		var origin=Vector2(800,355+side*167)
		var shape=PackedVector2Array([origin+Vector2(-28,17*side),origin+Vector2(28,17*side),
			origin+Vector2(26,-9*side),origin-Vector2(0,47*side),origin+Vector2(-26,-9*side)])
		pin.draw_colored_polygon(shape,UI.HONEY)
		shape.append(shape[0])
		pin.draw_polyline(shape,INK,6,true)
		pin.draw_circle(origin,8,INK,true,-1,true)

func _advance(dt):
	roll_time+=dt
	var phase=clampf(roll_time/ROLL_SECONDS,0.,1.)
	var offset=lerpf(4.,STOP,1.-pow(1.-phase,2.4))
	# Środek karty pod nieruchomym wskaźnikiem, niezależnie od FPS.
	before.pilot.suspense=smoothstep(.03,1.,phase)
	before.pilot.watch(before.size*Vector2(.86+.1*sin(offset*PI),.02))
	strip.position.x=705.-(offset+.5)*STRIDE
	if roundi(offset)!=last_notch:
		last_notch=roundi(offset)
		if roll_time-last_sound>.076:
			last_sound=roll_time
			u.sound("click")
	if phase==1.:
		var pulse=sin(PI*clampf((roll_time-ROLL_SECONDS)/.42,0.,1.))
		winner.scale=Vector2.ONE*(1.+.063*pulse)
		if roll_time>=ROLL_SECONDS+.42:_skip()

func _input(e):
	if furnace or fired:return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		_skip()

func _skip():
	if fired or furnace:return
	reel.hide()
	reel.queue_free()
	t=1.12
	_pop()
	queue_redraw()

func _pop():
	fired=true
	before.hide()
	after.show()
	prizes.show()
	u.sound("smack" if loss else "win" if result.rank>=3 or result.prizes.size()>1 else "buy")
	if u.s.motion:
		prizes.scale=Vector2.ONE*.52
		prizes.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(prizes,"scale",Vector2.ONE,.35)

func _process(dt):
	if not furnace and not fired:
		_advance(dt)
		queue_redraw()
		return
	t+=dt
	if t>=1.12 and not fired:_pop()
	if t>3.1:set_process(false)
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
	draw_rect(Rect2(0,0,1600,900),Color("#27182dd9"))
	var o=Vector2(784,483)
	var delta=clampf(t-1.05,0,1.9)
	if fired:
		for j in 22:
			var dir=Vector2.from_angle(j*TAU/22+.21*t)
			draw_colored_polygon(PackedVector2Array([o,o+dir*964,o+dir.rotated(.142)*964]),Color(tone,.19))
	if furnace:_oven(o)
	elif not fired:
		var shake=sin(roll_time*33)*5*maxf(0.,1.-roll_time/ROLL_SECONDS)
		Art.chest(self,Loot.info(result.source).set_id,Rect2(647+shake,570,306,270),smoothstep(ROLL_SECONDS-.3,ROLL_SECONDS+.3,roll_time))
	else:
		var shake=sin(t*39)*12 if t<1.1 else 0.
		Art.chest(self,Loot.info(result.source).set_id,Rect2(532+shake,300,510,408),clampf((t-.85)*4.0,0.,1.))
	if delta>0. and delta<1.9:
		for k in 46:
			var dir=Vector2.from_angle(k*TAU/46)
			var pos=o+dir*(110+(184+k%5*61)*delta)+Vector2(0,159*delta*delta-245*delta)
			if loss:
				draw_circle(pos,17+41*delta,Color(Color("#fe6029") if k%2 else UI.HONEY,maxf(0,1-delta)),true,-1,true)
			else:
				draw_line(pos,pos+dir*22,Color(tone if k%3 else UI.HONEY,1-delta/1.9),9,true)
