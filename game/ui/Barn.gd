extends Control

## Warsztat. Po lewej cztery miejsca na części, pośrodku maszyna, po prawej
## najbliższy cel albo lista modeli wybranego miejsca.
const UI = preload("res://ui/FarmUI.gd")
const BarnArt = preload("res://ui/BarnArt.gd")
const PilotRig = preload("res://ui/PilotRig.gd")
const Equipment = preload("res://progression/Equipment.gd")
const Cards = preload("res://ui/ResearchCards.gd")
const RouteMap = preload("res://ui/RouteMap.gd")
const PartPanel = preload("res://ui/PartPanel.gd")
const Route = preload("res://ui/Route.gd")
const TUNING = ["Rozbieg","Rampa","Paliwo"]
const HINTS = ["Dłuższy rozbieg zwiększa prędkość startu.","Wyższa rampa daje więcej czasu na rozłożenie skrzydeł.","Więcej paliwa na lot z dopalaczem."]
const ICON = ["car","glider","rocket","crate"]
var u
var slot := -1
var tip: Panel
var caption: Label
var owner_button: Button
var barn: BarnArt
var rig: PilotRig
var parts: PartPanel
var _motion: bool
var _prices: Array[Label] = []
var _plus: Array[Panel] = []
var _wallet_tween: Tween
var _hints = {}
var _button_tweens = {}

func setup(game, arg: int) -> void:
	u = game
	u.barn_scene = self
	slot = clampi(arg,0,3) if u.page=="catalog" else -1
	_motion = u.s.motion
	barn = BarnArt.new()
	barn.size = size
	add_child(barn)
	barn.setup(u)
	rig = PilotRig.new()
	add_child(rig)
	rig.setup(u)
	var open = slot>=0
	rig.position = Vector2(389,225)
	if open:
		# Maszyna robi miejsce liście, ale nadal stoi na stole.
		rig.scale = Vector2.ONE*.76
		rig.position = Vector2(345,331)
	tip = UI.panel(self,Rect2(0,0,350,55),UI.INK,17,3,3)
	tip.add_theme_stylebox_override("panel",UI.plate(UI.INK,17,3,3,UI.HONEY))
	tip.z_index = 20
	caption = UI.label(u,tip,"",Rect2(9,0,332,53),29,UI.LIGHT)
	tip.hide()
	if not open:_spots()
	for i in 4:_part(i)
	for i in 3:_upgrade(i)
	if open:
		parts = PartPanel.new()
		parts.position = Vector2(864,107)
		parts.size = Vector2(716,628)
		add_child(parts)
		parts.open(u,slot,func(id):
			rig.try_part(slot,id)
			react("inspect4" if slot==1 and rig._turns else "inspect%d"%slot)
		)
		u.shell.hints([["updown","model"],["accept","kup / załóż"],["sub","inna część"],["back","zamknij"],["fly","leć"]])
	else:
		_goal()
		u.shell.hints([["tabs","zakładki"],["move","wybierz"],["accept","otwórz / ulepsz"],["fly","leć"],["back","ustawienia"],["help","pomoc"]])
	u.shell.launch.mouse_entered.connect(react.bind("launch"))
	var day = "%d-%d"%[u.s.act,u.s.day]
	var memory = u.PilotMemory.recall(u.s) if u.pilot_day!=day else ""
	u.pilot_day = day
	react(memory if not memory.is_empty() else u.pending_pose)
	u.pending_pose = ""

func sub_step(n: int) -> void:
	if slot>=0:u.go("catalog",posmod(slot+n,4))

func react(action: String) -> void:
	if not _motion or action.is_empty():return
	rig.react(action)
	if action.begins_with("equip"):_pop(get_node("Part"+action.right(1)).get_child(0))

func _pop(item: Control) -> void:
	if not _motion:return
	if _button_tweens.has(item):_button_tweens[item].kill()
	var tween = item.create_tween().set_trans(Tween.TRANS_SINE)
	_button_tweens[item] = tween
	tween.tween_property(item,"scale",Vector2.ONE*1.14,.11)
	tween.tween_property(item,"scale",Vector2.ONE,.27).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func purchase(_game, index: int, before: int) -> void:
	# Zakup jest już zapisany. Animacje można przerwać kolejnym kliknięciem.
	if _wallet_tween:_wallet_tween.kill()
	u.shell.wallet()
	if _motion:
		_wallet_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_wallet_tween.tween_method(func(n):u.shell.wallet(roundi(n)),float(before),float(u.s.cash),.29)
	if index<2:barn.upgrade_ramp(u)
	for i in 3:_refresh_upgrade(i)
	for i in 4:_refresh_part(i)
	if is_instance_valid(parts):u.go("catalog",slot)
	else:
		_pop(_plus[index])
		react("upgrade%d"%index)

func _hint(b: Button, text: String, key := "") -> void:
	_hints[b] = text
	b.mouse_entered.connect(func():
		if not is_inside_tree():return
		owner_button = b
		if _motion:
			rig.look_at_part(rig.get_transform().affine_inverse()*b.get_rect().get_center())
			if key!="":react(key)
		var hint = _hints[b]
		if hint=="":return
		var font = caption.get_theme_font("font")
		var w = clampf(font.get_string_size(tr(hint),HORIZONTAL_ALIGNMENT_LEFT,-1,29).x+42,145,1160)
		caption.text = hint
		caption.size.x = w-18
		tip.size.x = w
		var x = clampf(b.position.x+(b.size.x-w)*.5,14,1586-w)
		var y = b.position.y+b.size.y+9
		if y+tip.size.y>846:y = b.position.y-tip.size.y-11
		if b.has_meta("side"):
			x = b.position.x+b.size.x+18
			y = b.position.y+(b.size.y-tip.size.y)*.5
		tip.position = Vector2(x,y)
		tip.show()
	)
	b.mouse_exited.connect(func():
		if owner_button==b:
			tip.hide()
			owner_button = null
			if _motion:rig.look_at_part(Vector2.INF)
	)

# Rekwizyty na ścianie są skrótami do tych samych miejsc co zakładki.
func _spots() -> void:
	var links = {
		"map":["Trasa wyprawy","expeditions"],
		"cup":["Medale  ·  %d / 50"%u.s.badges.size(),"medals"],
		"tasks":["Zadania i kontrakty","tasks"],
		"mirror":["Pilot  ·  poziom %d"%u.level(),"player"],
		"book":["Sklep  ·  %d PB"%u.s.bp,"shop"]
	}
	for key in links:
		if key=="book" and u.s.act==2:continue
		var b = UI.button(u,self,BarnArt.SPOTS[key],u.go.bind(links[key][1]),"",32,Color.TRANSPARENT)
		b.name = key
		b.set_meta("nav_skip",true)
		b.mouse_entered.connect(barn.nudge.bind(key))
		b.add_theme_stylebox_override("hover",UI.plate(Color("#fff2a123"),20,3,0,UI.HONEY))
		_hint(b,links[key][0])

func _part(i: int) -> void:
	var item = u.gear(i)
	var active = i==slot
	var b = UI.button(u,self,Rect2(26,114+i*132,336,116),u.workshop._open_catalog.bind(u,i),"",28,UI.HONEY if active else UI.PAPER)
	b.name = "Part%d"%i
	b.accessibility_name = u.workshop.SLOTS[i]
	if u.s.act==2 and item.art=="none":u.pic(b,ICON[i],Rect2(16,16,102,84))
	else:u.gear_pic(b,item,Rect2(9,14,116,88))
	UI.label(u,b,u.workshop.SLOTS[i],Rect2(132,8,196,33),24,UI.TEAL,"body","left")
	UI.label(u,b,u.workshop._name(u,item),Rect2(132,38,198,38),29,UI.INK,"body","left")
	var line = item.info
	if u.s.act==2:
		var data = Cards.page(u.s,i,u.s.gear[i])
		line = "%d / %d modułów   •   %s PN"%[data.nodes.filter(func(n):return n.state=="owned").size(),data.nodes.size(),u.num(data.pn)]
	UI.label(u,b,line,Rect2(132,75,198,30),20,UI.GREY,"body","left")
	var flag = UI.panel(b,Rect2(226,-9,118,34),UI.GREEN,9,4,0)
	flag.name = "Flag"
	UI.label(u,flag,"Stać cię",Rect2(0,-1,118,33),22,UI.LIGHT)
	b.set_meta("side",true)
	_hint(b,item.desc if slot<0 else "","inspect%d"%i)
	_refresh_part(i)

func _refresh_part(i: int) -> void:
	get_node("Part%d/Flag"%i).visible = i!=slot and _affordable(i)

# Plakietka mówi, że od razu można kupić coś lepszego.
func _affordable(i: int) -> bool:
	if u.s.act==2:
		var d = Cards.page(u.s,i,u.s.gear[i])
		return d.nodes.any(func(n):return (n.state=="research" and n.cost<=d.free+d.pn) or (n.state=="buy" and n.price<=u.s.cash))
	var omega = u.progress.omega(u.s)
	var price = u.gear(i).price
	return u.kit[i].any(func(item):return item.price>price and item.price<=u.s.cash and item.id not in u.s.owned and not Equipment.locked(item,omega))

func _goal() -> void:
	var goal = Route.goal(u)
	var b = UI.button(u,self,Rect2(1250,110,325,245),u.go.bind("expeditions"),"",30)
	b.name = "NextGoal"
	b.accessibility_name = "Wyprawa"
	UI.label(u,b,"Następny cel",Rect2(17,7,170,38),24,UI.TEAL,"body","left")
	UI.label(u,b,"Dzień "+u.num(u.progress.day(u.s)),Rect2(188,7,120,38),24,UI.GREY,"body","right")
	var foe = goal.foe
	if foe.is_empty():
		var stop = 0 if u.s.act==1 else mini(Route.World.SOUTH_STOPS.size(),Route.World.SOUTH_STOPS.find(goal.x)+1)
		var badge = Node2D.new()
		badge.position = Vector2(71,114)
		badge.scale = Vector2.ONE*1.7
		badge.draw.connect(func():RouteMap.stamp(badge,RouteMap.STAMPS[stop]))
		b.add_child(badge)
	else:
		var face = u.pic(b,"foe%d"%foe.get("art_id",foe.index),Rect2(13,48,112,130))
		if not goal.known:face.modulate = Color("#2c1a33")
	UI.label(u,b,goal.name,Rect2(131,43,184,52),34,UI.INK,"marker","left")
	var lines = [u.num(goal.x)+" m"]
	if not foe.is_empty() and goal.known:lines += ["Wysokość %s m"%u.num(foe.h),"Siła %s"%u.num(foe.power)]
	elif not foe.is_empty():lines += ["Podleć bliżej,","żeby go poznać"]
	else:lines += ["Droga wolna!"]
	for k in lines.size():UI.label(u,b,lines[k],Rect2(131,89+30*k,184,32),24,UI.INK if goal.known or k==0 else UI.GREY,"body","left")
	UI.meter(b,Rect2(17,185,290,18),float(u.record())/maxf(1.,goal.x))
	UI.label(u,b,"Twój rekord  %s m"%u.num(u.record()),Rect2(15,204,294,34),23,UI.TEAL,"body","left")

func _upgrade(i: int) -> void:
	var limit = Equipment.max_level(i)
	var b = UI.button(u,self,Rect2(386+270*i,757,252,82),u.upgrade.bind(i))
	b.name = "Upgrade%d"%i
	b.accessibility_name = TUNING[i]
	UI.label(u,b,TUNING[i],Rect2(13,2,110,42),27,UI.INK,"body","left")
	_prices.append(UI.label(u,b,"",Rect2(118,2,122,42),26,UI.INK,"body","right"))
	var plus = UI.panel(b,Rect2(198,42,42,34),UI.HONEY,11,3,0)
	UI.label(u,plus,"+",Rect2(0,-5,42,39),32)
	_plus.append(plus)
	b.draw.connect(func():
		var w = 175./limit
		for k in limit:
			b.draw_style_box(UI.plate(UI.GREEN if k<u.s.levels[i] else UI.TRACK,3,2,0),Rect2(15+k*w,48,w-2.5,20))
	)
	_hint(b,"")
	_refresh_upgrade(i)

func _refresh_upgrade(i: int) -> void:
	var b = _prices[i].get_parent()
	var amount = u.s.levels[i]
	var limit = Equipment.max_level(i)
	var cost = Equipment.next_price(u.s,i)
	var full = amount>=limit
	_prices[i].text = "Maks." if full else u.money(cost)
	_prices[i].add_theme_color_override("font_color",UI.TEAL if full or cost<=u.s.cash else UI.WARN)
	_plus[i].visible = not full
	_plus[i].modulate.a = 1. if cost<=u.s.cash else .45
	_hints[b] = "%s  ·  %d/%d"%[tr(HINTS[i]),amount,limit]
	if owner_button==b:caption.text = _hints[b]
	b.queue_redraw()
