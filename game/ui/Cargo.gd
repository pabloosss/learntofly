extends Control
## Stan zapasów, podgląd nagród i otwieranie są dostępne z jednej zakładki.
const UI=preload("res://ui/FarmUI.gd")
const Bar=preload("res://ui/KitBar.gd")
const Loot=preload("res://progression/Loot.gd")
const Daily=preload("res://progression/DailyDrops.gd")
const Art=preload("res://ui/TreasureArt.gd")
const DARK=Bar.INK
const TEAL=Bar.SEA
const MINT=Bar.MINT
const PAPER=Bar.PAPER
const HONEY=Bar.GOLD
const SCENE="""
<svg xmlns="http://www.w3.org/2000/svg" width="600" height="355" viewBox="0 0 600 355">
<defs>
 <linearGradient id="sky" x2="0" y2="1"><stop stop-color="#2598bf"/><stop offset="1" stop-color="#94f0df"/></linearGradient>
 <linearGradient id="wood" x2="0" y2="1"><stop stop-color="#f8b457"/><stop offset="1" stop-color="#be6036"/></linearGradient>
</defs>
<g stroke="#101c33" stroke-width="6" stroke-linejoin="round" stroke-linecap="round">
 <circle cx="300" cy="210" r="199" fill="#326281"/>
 <circle cx="300" cy="210" r="181" fill="#e59447"/>
 <circle cx="300" cy="210" r="168" fill="url(#sky)"/>
 <path d="M135 214Q140 65 297 46Q160 81 140 228" fill="#087390" opacity=".62" stroke="none"/>
 <path d="M136 220Q211 174 243 212L468 199L458 263L161 287Z" fill="#148999" stroke="none"/>
 <path d="M153 233L210 229M414 219L465 215M406 239L437 236" stroke="#92ffef"/>
 <path d="M141 161L184 159Q188 136 208 145Q221 117 249 141L274 149L234 166L139 170Z
 M375 116Q382 96 407 109Q405 88 426 92L445 124L367 126Z" fill="#fff9d9" stroke="none"/>
 <path d="M175 114Q185 106 192 115Q198 101 211 104M343 70Q356 63 361 76Q363 65 379 66" fill="none" stroke="#2b5b6d" stroke-width="4"/>
 <path d="M178 37L119 14L147 73ZM196 26L163 4L212 19Z" fill="#ffe386" stroke="none"/>
 <path d="M91 278L513 276L591 326L588 367H12L10 326Z" fill="#85412b"/>
 <path d="M91 274L511 273L592 325L9 325Z" fill="url(#wood)"/>
 <path d="M77 290H532M49 307H555M36 335H559" stroke="#71342e" stroke-width="4"/>
 <path d="M45 320L572 319M76 302L180 301M422 284L514 285M417 302L520 301M27 332L181 333" stroke="#ffe597" stroke-width="4"/>
 <path d="M43 326H88V370H45ZM515 326H558V369H514Z" fill="#376482"/>
 <path d="M55 331H78M525 331H549" stroke="#7abac4" stroke-width="4"/>
 <circle cx="66" cy="344" r="6" fill="#ffc85c" stroke-width="3"/><circle cx="536" cy="344" r="6" fill="#ffc85c" stroke-width="3"/>
 <ellipse cx="303" cy="286" rx="190" ry="19" fill="#421b2a" opacity=".45" stroke="none"/>
</g></svg>"""
static var vista:Texture2D
var u
var types=[]
var group=0
var manifest:Control
var history:Control
var today=-1

func setup(game,_section:int):
	u=game
	Bar.header(u,self,2)
	for id in Loot.TYPES:
		if id!=Loot.SEASON or Loot.season_active() or Loot.count(u.s,id)>0:types.append(id)
	for id in Loot.items(2):
		if id not in types and Loot.count(u.s,id)>0:types.append(id)
	_select(u.cargo_choice if u.cargo_choice in types else Loot.preferred_box(u.s))
	_daily()
	var timer=Timer.new()
	timer.wait_time=1.
	timer.timeout.connect(func():
		if is_inside_tree() and today!=Daily.progress(u.s).day:u.go("cargo")
	)
	add_child(timer)
	timer.start()

func _draw():
	Bar.background(self)

func _select(id:String):
	u.cargo_choice=id
	group=floori(types.find(id)/4.)
	if is_instance_valid(manifest):
		remove_child(manifest)
		manifest.queue_free()
	manifest=Control.new()
	manifest.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(manifest)
	UI.label(u,manifest,"Moje skrzynki",Rect2(31,116,304,58),42,PAPER,"marker","left")
	var first=group*4
	for i in range(first,mini(first+4,types.size())):
		var key=types[i]
		var item=Loot.info(key)
		var count=Loot.count(u.s,key)
		var active=key==id
		var b=UI.button(u,manifest,Rect2(24,184+(i-first)*101,325,91),_select.bind(key),"",29,HONEY if active else Bar.SLATE)
		b.name="Box_"+key
		var icon=Art.icon(u,b,key,Rect2(7,6,104,77))
		if count==0:icon.modulate.a=.55
		elif key in u.s.closet.fresh:
			var badge=UI.panel(b,Rect2(4,4,36,35),Color("#ee5644"),15,3,1)
			UI.label(u,badge,"!",Rect2(0,0,36,34),29,PAPER,"marker")
			b.tooltip_text="Nowa skrzynka"
		var label=Loot.TITLES[item.set_id-8] if item.set_id>=8 else Loot.THEME[item.set_id]
		UI.label(u,b,label,Rect2(118,6,181,42),32,DARK if active else PAPER,"marker","left")
		UI.label(u,b,"Masz   ×%d"%count if count else "Brak",Rect2(118,43,166,37),27,TEAL if active else MINT if count else Bar.PALE,"body","left")
		if active:UI.label(u,b,"›",Rect2(279,10,35,67),52,DARK)
	if types.size()>4:
		var pages=ceili(types.size()/4.)
		UI.button(u,manifest,Rect2(29,592,77,47),_select.bind(types[4*posmod(group-1,pages)]),"‹",33)
		UI.label(u,manifest,"%d / %d"%[group+1,pages],Rect2(114,589,143,50),29,UI.LIGHT)
		UI.button(u,manifest,Rect2(266,592,77,47),_select.bind(types[4*posmod(group+1,pages)]),"›",33)
	UI.button(u,manifest,Rect2(24,655,326,59),_log,"Historia otwarć",30,Bar.PALE)
	_stage(id)
	_contents(id)

func _stage(id:String):
	var qty=Loot.count(u.s,id)
	var p=UI.panel(manifest,Rect2(366,120,626,602),Color("#112942"),22,5,6)
	p.draw.connect(func():
		Bar.corners(p)
		for j in 17:
			var center=Vector2(313,249)
			var dir=Vector2.from_angle(j*TAU/17.)
			var span=Vector2(305,201)
			p.draw_colored_polygon(PackedVector2Array([center,center+dir*span,center+dir.rotated(.16)*span]),Color("#50e6f015"))
	)
	UI.label(u,p,Loot.info(id).name,Rect2(31,7,564,70),54,HONEY,"marker")
	if not vista:
		var img=Image.new()
		if img.load_svg_from_string(SCENE,2.4)==OK:
			img.generate_mipmaps()
			vista=ImageTexture.create_from_image(img)
	var view=TextureRect.new()
	view.mouse_filter=Control.MOUSE_FILTER_IGNORE
	view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	view.position=Vector2(13,78)
	view.size=Vector2(600,355)
	view.texture=vista
	p.add_child(view)
	view.draw.connect(func():
		for i in range(-4,5):
			var bolt=Vector2(300,210)+Vector2.from_angle(-PI*.5+i*.39)*190
			view.draw_circle(bolt,6.8,DARK,true,-1,true)
			view.draw_circle(bolt-Vector2(1,1),4.4,PAPER,true,-1,true)
	)
	var icon=Art.icon(u,p,id,Rect2(72,111,482,260))
	icon.pivot_offset=icon.size*.5
	if u.s.motion:
		icon.rotation=-.07
		icon.scale=Vector2.ONE*.85
		var tween=icon.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(icon,"scale",Vector2.ONE,.28)
		tween.tween_property(icon,"rotation",0.,.31)
	var hint=""
	if qty:
		hint="Pozostało ×%d   •   Bez klucza"%qty
		if Loot.bound(u.s,id)>0:hint="Masz ×%d   •   Ta nagroda zostanie na Twoim profilu"%qty
		UI.button(u,p,Rect2(64,498,498,80),u.open_owned.bind(id),"Otwórz 1 skrzynkę",42,HONEY).name="OpenOne"
	elif id in Loot.STANDARD:
		hint="Brak w ekwipunku   •   Szansa za czas gry  %d%%"%Daily.DROP[Loot.STANDARD.find(id)]
		UI.button(u,p,Rect2(64,498,498,80),u.offer.bind(id,true),"Zobacz pakiety w sklepie",34,Bar.PALE)
	else:
		hint="Nagroda za pierwszy lot na 1 km w tygodniu"
		UI.button(u,p,Rect2(64,498,498,80),u.hub_back,"‹  "+u.router.return_name(u),35,Bar.PALE)
	UI.label(u,p,hint,Rect2(25,439,576,54),27,Bar.PALE)

func _contents(id:String):
	var p=UI.panel(manifest,Rect2(1009,120,566,602),PAPER,22,5,6)
	var sets=Loot.sets_for(id)
	UI.label(u,p,"Jeden relikt z %d"%[sets.size()*6],Rect2(28,6,503,64),46,DARK,"marker","left")
	UI.label(u,p,"Szansa na daną rzadkość",Rect2(29,66,503,42),29,TEAL,"body","left")
	for i in 6:
		var y=114+i*48
		var tint=Loot.COLORS[i]
		var prob=Loot.weights(id)[i]/10000.
		var row=UI.button(u,p,Rect2(19,y-2,528,47),u.offer.bind(id,false),"",25,Color.TRANSPARENT)
		row.add_theme_stylebox_override("hover",UI.plate(Color("#f4cf5840"),10,2,0,TEAL))
		row.tooltip_text="Liczba reliktów tej rzadkości  •  %d\nKliknij, żeby zobaczyć szanse na konkretne nagrody."%sets.size()
		row.draw.connect(func():
			var gem=PackedVector2Array([Vector2(7,18),Vector2(15,8),Vector2(34,8),Vector2(42,18),Vector2(24,38),Vector2(7,18)])
			row.draw_colored_polygon(gem,tint)
			row.draw_colored_polygon(PackedVector2Array([gem[0],gem[1],gem[2],Vector2(30,18)]),tint.lightened(.52))
			row.draw_colored_polygon(PackedVector2Array([gem[3],gem[4],Vector2(30,18)]),tint.darkened(.38))
			row.draw_line(gem[0],gem[3],DARK,2,true)
			row.draw_polyline(gem,DARK,3,true)
		)
		UI.label(u,p,Loot.RARITY[i],Rect2(80,y,159,43),26,DARK,"body","left")
		UI.panel(p,Rect2(237,y+12,184,18),Color("#e4d7b8"),7,0,0)
		UI.panel(p,Rect2(237,y+12,maxf(3.,prob*368.),18),tint,7,0,0)
		UI.label(u,p,Loot.odds(id,i),Rect2(427,y,111,43),27,TEAL,"body","right")
	var extra=UI.panel(p,Rect2(21,411,524,82),Bar.BLUE,13,3,0)
	Art.icon(u,extra,"s%02d"%(sets[0]*4+3),Rect2(8,3,96,76))
	UI.label(u,extra,"Dodatkowy strój",Rect2(111,4,272,40),29,HONEY,"body","left")
	UI.label(u,extra,"Osobne losowanie",Rect2(111,41,287,32),23,MINT,"body","left")
	UI.label(u,extra,"1%",Rect2(398,5,99,69),49,PAPER,"marker","right")
	UI.button(u,p,Rect2(21,510,524,67),u.offer.bind(id,false),"Wszystkie nagrody i szanse",31,Bar.PALE)

func _daily():
	var d=Daily.progress(u.s)
	today=d.day
	var p=UI.panel(self,Rect2(27,742,1545,136),DARK,18,4,5)
	UI.label(u,p,"Za aktywną grę",Rect2(22,10,280,60),37,HONEY,"marker","left")
	UI.label(u,p,"Dziś  %d / %d   •   %d min"%[d.taken,Daily.MINUTES.size(),floori(d.ms/60000.)],Rect2(23,67,274,49),27,Bar.PALE,"body","left")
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
	UI.label(u,p,"Reset o 00:00 UTC",Rect2(1178,73,338,45),24,Bar.PALE,"body","right")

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
		UI.label(u,p,"Wybierz skrzynkę i otwórz ją, żeby zobaczyć tu swoją nagrodę.",Rect2(92,577,1098,61),31,UI.INK)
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
			var jump=UI.button(u,band,Rect2(x,1,415,77),u.locate_item.bind(id),"",24,Color.TRANSPARENT)
			jump.add_theme_stylebox_override("hover",UI.plate(Color("#f4cf582b"),11,3,0,TEAL))
			jump.tooltip_text="Pokaż w ekwipunku"
			Art.icon(u,band,id,Rect2(x,3,79,73))
			UI.label(u,band,item.name,Rect2(x+87,1,312,43),29,UI.INK,"marker","left")
			var tag=Loot.RARITY[item.rank]+("   •   Nowy" if id in entry.new_items else "   •   Duplikat")
			UI.label(u,band,tag,Rect2(x+87,41,302,33),22,TEAL,"body","left")
			UI.label(u,band,"›",Rect2(x+374,3,39,66),42,TEAL)

func _close():
	history.hide()
	history.queue_free()
	history=null

func _input(e):
	if not e is InputEventKey or not e.pressed or e.echo:return
	if is_instance_valid(history):
		if e.keycode==KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_close()
		return
	if e.keycode in [KEY_UP,KEY_DOWN]:
		get_viewport().set_input_as_handled()
		var i=types.find(u.cargo_choice)
		_select(types[posmod(i+(1 if e.keycode==KEY_DOWN else -1),types.size())])
