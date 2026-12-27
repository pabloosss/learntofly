extends Control

## Szafka jest tylko widokiem. Wybór przetopu nie zmienia stanu magazynu.
const UI=preload("res://ui/FarmUI.gd")
const Loot=preload("res://progression/Loot.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Costumes=preload("res://render/Costumes.gd")
const TABS=["Relikty","Garderoba","Skrzynki","Specjalne","Kolekcje","Przetapianie"]
const SORTS=["Kolekcja","Nazwa A–Z","Rzadkość","Liczba sztuk","Najnowsze"]
const SHOW=["Wszystkie","Posiadane","Nowe","Duplikaty"]
const COLLECTIONS=["Cały album","Pełne","Rozpoczęte","Brakujące"]
const PER_PAGE=12
const TEAL=Color("#125b62")
const MINT=Color("#92e7ad")
const WOOD=Color("#87422b")
const DARK=Color("#48202a")
var u
var tab:int
var grid:Control
var note:Control
var field:LineEdit
var sort_btn:Label
var mode_btn:Label
var tier_btn:Label
var sort_id=0
var mode=0
var tier=-1
var sheet=0
var selected=""
var read_new=""
var picks={}
var modal:Panel
var committing=false

func setup(game,section:int):
	u=game
	tab=section
	UI.button(u,self,Rect2(27,20,147,65),u.hub_back,"Wróć",34)
	UI.label(u,self,"Ekwipunek",Rect2(194,12,216,80),50,UI.HONEY,"marker")
	for i in TABS.size():
		var b=UI.button(u,self,Rect2(430+192*i,20,181,65),u.go.bind("locker",i),TABS[i],34,UI.HONEY if i==tab else UI.PAPER)
		if i==tab:
			b.rotation=-.024
			b.add_theme_stylebox_override("normal",UI.plate(UI.HONEY,14,5,6))
		if i==5:b.tooltip_text="Zamień 10 reliktów na szansę zdobycia rzadszego"
	var bar=UI.panel(self,Rect2(25,118,957,80),Color("#c77440"),16,4,3)
	field=LineEdit.new()
	field.placeholder_text="Szukaj w szafce…"
	field.clear_button_enabled=true
	field.max_length=60
	field.position=Vector2(12,10)
	field.size=Vector2(312,60)
	field.add_theme_font_override("font",u.fonts.body)
	field.add_theme_font_size_override("font_size",28)
	field.add_theme_color_override("font_color",UI.INK)
	field.add_theme_color_override("caret_color",TEAL)
	field.add_theme_color_override("font_placeholder_color",Color("#876253"))
	field.add_theme_color_override("clear_button_color",UI.INK)
	field.add_theme_color_override("selection_color",UI.HONEY)
	field.add_theme_stylebox_override("normal",UI.plate(UI.LIGHT,12,5,0))
	field.add_theme_stylebox_override("focus",UI.plate(Color.TRANSPARENT,12,4,0,TEAL))
	bar.add_child(field)
	field.text_changed.connect(func(_value):_reset())
	field.text_submitted.connect(func(_value):field.release_focus())
	mode_btn=_cycle(bar,337,186,_mode,"Filtr posiadania")
	if tab in [2,4]:tier_btn=_cycle(bar,536,187,_tier,"Filtr kolekcji")
	else:tier_btn=_cycle(bar,536,187,_tier,"Filtr rzadkości")
	sort_btn=_cycle(bar,736,208,_sort,"Kolejność przedmiotów")
	grid=Control.new()
	grid.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(grid)
	note=UI.panel(self,Rect2(1004,119,570,749),UI.PAPER,20,6,9)
	if tab==2 and u.s.chests>0:mode=1
	if tab==0 and Loot.items(0).any(func(id):return Loot.count(u.s,id)>0):mode=1
	_reset()

func _draw():
	draw_rect(Rect2(0,0,1600,900),DARK)
	for j in 17:
		var x=j*100-50
		draw_rect(Rect2(x+2,0,96,900),[WOOD,Color("#713428"),Color("#7f3b2a")][j%3])
		draw_rect(Rect2(x+2,0,6,900),Color("#ffa14952"))
		for k in 3:
			var points=PackedVector2Array()
			for i in 25:points.append(Vector2(x+22+k*24+5*sin(i*.5+j*3+k*.8),i*40))
			draw_polyline(points,Color("#4f151732"),4,true)
	draw_rect(Rect2(0,0,1600,104),DARK)
	draw_rect(Rect2(0,100,1600,6),UI.INK)
	for j in 3:
		var y=388+196*j
		draw_style_box(UI.plate(Color("#c46a33"),9,4,4),Rect2(16,y,975,21))
		draw_rect(Rect2(26,y+4,954,4),Color("#ffac58"))

func _cycle(p,x,w,cb,hint):
	var b=UI.button(u,p,Rect2(x,10,w,56),cb)
	b.tooltip_text=hint
	return UI.label(u,b,"",Rect2(8,0,w-16,56),28)

func _mode():
	selected=""
	mode=(mode+1)%SHOW.size()
	_reset()

func _sort():
	sort_id=(sort_id+1)%SORTS.size()
	if sort_id==2 and tab in [2,4]:sort_id=3
	_reset()

func _tier():
	tier+=1
	if tier>=(2 if tab in [2,4] else (5 if tab==5 else 6)):tier=-1
	_reset()

func _reset():
	read_new=""
	mode_btn.text=(COLLECTIONS[mode] if tab==4 else SHOW[mode])+"  ›"
	tier_btn.text=("Rzadkość" if tier<0 else Loot.RARITY[tier])+"  ›"
	if tab in [2,4]:tier_btn.text=["Stałe","Sezonowe","Typ skrzyni"][tier]+"  ›"
	sort_btn.text=SORTS[sort_id]+"  ›"
	sheet=0
	_refresh()

func _wipe(p):
	for c in p.get_children():
		p.remove_child(c)
		c.queue_free()

func _amount(id):
	if tab==5:return Loot.available(u.s,id)-picks.get(id,0)
	if tab==4:
		return Loot.pool(id).filter(func(part):return Loot.count(u.s,part)>0).size()
	return Loot.count(u.s,id)

func _list():
	var found=[]
	var text=field.text.strip_edges().to_lower()
	var rank=_rank()
	for id in Loot.items(0 if tab==5 else tab):
		var item=Loot.info(id)
		if tab==5 and (item.rank==5 or Loot.available(u.s,id)<1 or (rank>=0 and rank!=item.rank)):continue
		if tab in [2,4]:
			if tab==2 and Loot.count(u.s,id)==0:
				if id not in Loot.TYPES or (id==Loot.SEASON and not Loot.season_active()):continue
			if tier>=0 and int(item.set_id in [7,11])!=tier:continue
		elif tier>=0 and item.rank!=tier:continue
		if tab==4:
			var n=_amount(id)
			if mode==1 and n<Loot.pool(id).size():continue
			if mode==2 and (n==0 or n==Loot.pool(id).size()):continue
			if mode==3 and n>0:continue
		else:
			if mode==1 and not _amount(id):continue
			if mode==2 and id not in u.s.closet.fresh and id!=read_new:continue
			if mode==3 and Loot.count(u.s,id)<2:continue
		if not text.is_empty() and not (item.name+" "+item.desc).to_lower().contains(text):continue
		found.append(id)
	match sort_id:
		1:found.sort_custom(func(a,b):return Loot.info(a).name.naturalnocasecmp_to(Loot.info(b).name)<0)
		2:found.sort_custom(func(a,b):return Loot.info(a).rank>Loot.info(b).rank)
		3:found.sort_custom(func(a,b):return _amount(a)>_amount(b))
		4:found.sort_custom(func(a,b):return u.s.closet.order.find(a)>u.s.closet.order.find(b))
	return found

func _turn(n):
	sheet+=n
	_refresh()

func _refresh():
	_wipe(grid)
	_wipe(note)
	var found=_list()
	var pages=maxi(1,ceili(float(found.size())/PER_PAGE))
	sheet=clampi(sheet,0,pages-1)
	var batch=found.slice(sheet*PER_PAGE,(sheet+1)*PER_PAGE)
	if selected not in batch:selected="" if not batch else batch[0]
	for k in batch.size():_tile(batch[k],k)
	if batch.is_empty():
		var msg="Brak pasujących przedmiotów"
		if tab==5:msg="Potrzebujesz wolnych reliktów. Zdejmij aktywne lub zmień filtry."
		UI.label(u,grid,msg,Rect2(46,437,915,86),38,UI.LIGHT)
	if sheet>0:UI.button(u,grid,Rect2(51,814,156,56),_turn.bind(-1),"‹  Wstecz",29)
	if sheet<pages-1:UI.button(u,grid,Rect2(795,814,156,56),_turn.bind(1),"Dalej  ›",29)
	UI.label(u,grid,"Strona  %d / %d      •      Wyniki  %d"%[sheet+1,pages,found.size()],Rect2(217,808,565,62),31,UI.LIGHT)
	if tab==5:_furnace()
	elif selected:_details()
	else:
		u.pic(note,"crate",Rect2(168,167,228,198))
		UI.label(u,note,"Pusto tu!",Rect2(35,388,500,91),55,UI.INK,"marker")
		UI.button(u,note,Rect2(80,545,410,80),u.go.bind("shop"),"Sklep ze skrzynkami",35,UI.HONEY)

func _tile(id,k):
	var item=Loot.info(id)
	var count=_amount(id)
	var rim=Loot.COLORS[item.rank] if item.kind in ["skin","relic"] else Color("#dc8638")
	var b=UI.button(u,grid,Rect2(29+(k%4)*241,214+floori(k/4.0)*196,226,176),_choose.bind(id))
	var paper=UI.LIGHT if count or tab==4 else Color("#dac4a6")
	var active=(id==selected if tab!=5 else id in picks)
	b.add_theme_stylebox_override("normal",UI.plate(paper,14,6,4,UI.HONEY if active else UI.INK))
	b.add_theme_stylebox_override("hover",UI.plate(UI.LIGHT,14,6,4,UI.HONEY))
	b.draw.connect(func():
		b.draw_rect(Rect2(14,124,198,5),rim)
		if active:b.draw_circle(Vector2(111,65),57,Color("#ffd02e60"),true,-1,true)
	)
	var icon=Art.icon(u,b,id,Rect2(37,13,152,106))
	if count<=0 and tab!=4:icon.modulate.a=.6
	var tag="×%d"%count if count else "—"
	if tab==4:tag="%d / %d"%[count,Loot.pool(id).size()]
	var stock=UI.panel(b,Rect2(153,8,66,34),DARK,9,0,0)
	UI.label(u,stock,tag,Rect2(2,0,62,34),24,UI.LIGHT)
	if id in u.s.closet.fresh or Loot.equipped(u.s,id) or id in picks:
		var title="NOWE"
		if Loot.equipped(u.s,id):title="AKTYWNE"
		if id in picks:title="+%d"%picks[id]
		var flag=UI.panel(b,Rect2(6,7,82,33),UI.HONEY if title=="NOWE" else MINT,7,2,1)
		flag.rotation=-.046
		UI.label(u,flag,title,Rect2(3,0,76,33),22)
	UI.label(u,b,Loot.THEME[item.set_id] if tab==4 else item.name,Rect2(10,130,206,38),29)
	b.tooltip_text=item.name+"   •   "+item.desc

func _choose(id):
	selected=id
	read_new=id if mode==2 else ""
	if id in u.s.closet.fresh:
		var previous = u.s.duplicate(true)
		Loot.seen(u.s, id)
		if not u._store_loot(previous):
			return
	if tab==5:
		if _amount(id)>0 and _sum()<10:picks[id]=picks.get(id,0)+1
		else:u.note("Kliknij część w piecu, żeby ją wyjąć.")
	_refresh()
	if u.s.get("motion",true):
		var t=note.create_tween()
		note.scale=Vector2(.982,.982)
		t.tween_property(note,"scale",Vector2.ONE,.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _toggle(id):
	var previous = u.s.duplicate(true)
	var error = Loot.toggle(u.s, id)
	if error:
		u.note(error)
		return
	if u._store_loot(previous):
		_refresh()

func _details():
	var item=Loot.info(selected)
	var owned=Loot.count(u.s,selected)
	var worn=Loot.equipped(u.s,selected)
	var tint=Loot.COLORS[item.rank] if item.kind in ["relic","skin"] else UI.HONEY
	var mat=UI.panel(note,Rect2(17,16,536,266),tint.lerp(UI.PAPER,.66),14,4,0)
	mat.draw.connect(func():
		for j in 16:
			var p=Vector2(268,129)
			var a=Vector2.from_angle(j*TAU/16.0)
			mat.draw_colored_polygon(PackedVector2Array([p,p+a*126,p+a.rotated(.16)*126]),Color("#fffdf05a"))
	)
	if tab==1:Costumes.preview(u,mat,Rect2(108,11,320,244),selected,"primp")
	else:Art.icon(u,mat,selected,Rect2(111,24,314,217))
	var kind=Loot.RARITY[item.rank] if tab in [0,1] else TABS[tab]
	var stamp=UI.panel(mat,Rect2(9,8,138,39),tint,8,3,2)
	stamp.rotation=-.05
	UI.label(u,stamp,kind,Rect2(4,0,130,39),25,UI.INK if tint.get_luminance()>.33 else UI.LIGHT)
	var caption="Sztuk  %d"%owned if owned else "Podgląd"
	if tab==4:caption="Zebrano  %d / %d"%[_amount(selected),Loot.pool(selected).size()]
	UI.label(u,mat,caption,Rect2(329,8,190,43),26,DARK,"body","right")
	UI.label(u,note,Loot.THEME[item.set_id] if tab==4 else item.name,Rect2(24,286,522,67),45,UI.INK,"marker")
	var desc=item.desc
	if tab==4:desc="Zestaw ze skrzynki sezonowej." if item.set_id==7 else "Ten zestaw znajdziesz w skrzynkach drewnianych, srebrnych i złotych."
	elif Loot.bound(u.s,selected)>0:desc+="\nNiehandlowe   ×%d"%Loot.bound(u.s,selected)
	u.txt(note,desc,Rect2(29,354,512,81),26,"body",TEAL,"center")
	if tab==0:
		UI.label(u,note,"Aktywne relikty   %d / 5   •   Kliknij, aby zdjąć"%u.s.closet.active.size(),Rect2(25,440,520,39),26)
		for j in 5:
			var r=Rect2(35+j*102,485,91,80)
			if j<u.s.closet.active.size():
				var id=u.s.closet.active[j]
				var b=UI.button(u,note,r,_toggle.bind(id),"",24,MINT)
				b.tooltip_text="Zdejmij • "+Loot.info(id).name
				Art.icon(u,b,id,Rect2(9,7,73,65))
			else:
				var blank=UI.panel(note,r,Color("#ead3b1"),12,3,0)
				UI.label(u,blank,str(j+1),Rect2(0,0,90,80),34,Color("#9c7156"))
	elif tab==4:
		var pool=Loot.pool(selected)
		for j in pool.size():
			var id=pool[j]
			var icon=Art.icon(u,note,id,Rect2(37+j%5*101,436+floori(j/5.0)*70,90,64))
			if not Loot.count(u.s,id):icon.modulate.a=.33
	else:
		var hint="Kolekcja   •   "+Loot.THEME[item.set_id] if item.set_id in range(8) else "Klasyczne kolory koguta"
		if tab==2:hint="Możesz otworzyć skrzynię teraz lub zachować na później."
		if tab==3:hint="Przedmiot specjalny"
		UI.label(u,note,hint,Rect2(31,467,508,62),26,DARK)
	if selected=="c0" and worn:UI.label(u,note,"Klasyczne upierzenie",Rect2(30,592,510,71),32,TEAL)
	elif tab in [0,1] and owned:
		UI.button(u,note,Rect2(30,592,510,71),_toggle.bind(selected),"Zdejmij" if worn else "Załóż",38,MINT if not worn else UI.HONEY)
	elif tab in [2,4] or (tab in [0,1] and item.set_id>=0):
		var box=selected if tab==2 else (Loot.SEASON if item.set_id==7 else "wood")
		var title="Otwórz • zobacz szanse" if tab==2 and owned else "Zawartość i szanse"
		if tab!=2 and box=="wood":title="Szanse w drewnianej skrzynce"
		UI.button(u,note,Rect2(30,592,510,71),u.offer.bind(box,false,0 if tab==2 else item.set_id),title,35,UI.HONEY)
	else:UI.label(u,note,"Kolekcja osobista",Rect2(30,592,510,71),32,TEAL)
	if tab==4 or tab==2:UI.button(u,note,Rect2(30,682,220,48),u.go.bind("cargo" if tab==2 else "shop"),"Ładownia" if tab==2 else "Sklep",26)
	else:UI.label(u,note,"Egzemplarz lokalny" if owned else "Brak w szafce",Rect2(25,680,222,48),24,TEAL)
	if owned:UI.button(u,note,Rect2(267,682,273,48),u.trade_info.bind(selected),"Steam • wymiana i rynek",25)

func _rank():
	return -1 if picks.is_empty() else Loot.info(picks.keys()[0]).rank

func _sum():
	var amount=0
	for n in picks.values():amount+=n
	return amount

func _remove(id):
	picks[id]-=1
	if picks[id]<=0:picks.erase(id)
	_refresh()

func _cancel():
	picks.clear()
	tier=-1
	_reset()

func _furnace():
	var rank=_rank()
	UI.label(u,note,"Piec reliktów",Rect2(30,14,510,68),53,DARK,"marker")
	var hint="Wybierz 10 reliktów jednej rzadkości."
	if rank>=0:hint=Loot.RARITY[rank]+"   →   "+Loot.RARITY[rank+1]
	UI.label(u,note,hint,Rect2(30,82,510,46),31,TEAL)
	UI.label(u,note,"Aktywne i mityczne relikty są chronione.",Rect2(30,129,510,40),25,DARK)
	var chimney=UI.panel(note,Rect2(30,185,510,261),Color("#77413b"),17,6,5)
	chimney.draw.connect(func():
		for x in [9,500]:
			for y in [13,248]:chimney.draw_circle(Vector2(x,y),5,Color("#ffd984"),true,-1,true)
	)
	var ids=[]
	for id in picks:
		for n in picks[id]:ids.append(id)
	for i in 10:
		var r=Rect2(18+i%5*96,16+floori(i/5.0)*95,88,84)
		if i<ids.size():
			var id=ids[i]
			var b=UI.button(u,chimney,r,_remove.bind(id),"",23,UI.PAPER)
			Art.icon(u,b,id,Rect2(6,6,76,72))
			b.tooltip_text="Wyjmij • "+Loot.info(id).name
		else:UI.panel(chimney,r,DARK,12,3,0)
	UI.label(u,chimney,"W piecu   %d / 10   •   Kliknij relikt, aby go wyjąć"%ids.size(),Rect2(14,208,482,43),25,UI.LIGHT)
	UI.label(u,note,"50%   •   Jeden losowy relikt wyżej",Rect2(24,472,522,57),32,TEAL)
	UI.label(u,note,"50%   •   Tracisz wszystkie 10 reliktów",Rect2(24,525,522,53),30,Color("#a23122"))
	if ids.size()==10:UI.button(u,note,Rect2(36,605,500,69),_confirm,"Przetop",40,UI.HONEY)
	else:UI.label(u,note,"Dołóż jeszcze   %d / 10"%(10-ids.size()),Rect2(35,598,500,65),34,DARK)
	UI.button(u,note,Rect2(145,686,280,46),_cancel,"Opróżnij piec",27)

func _close():
	modal.queue_free()
	modal=null

func _confirm():
	if is_instance_valid(modal):return
	modal=UI.panel(self,Rect2(0,0,1600,900),Color("#1a0918c9"),0,0,0)
	modal.mouse_filter=Control.MOUSE_FILTER_STOP
	var p=UI.panel(modal,Rect2(455,252,690,396),UI.PAPER,20,7,10)
	UI.label(u,p,"Przetopić 10 reliktów?",Rect2(30,26,630,74),50,DARK,"marker")
	UI.label(u,p,"50% szans na jeden relikt • "+Loot.RARITY[_rank()+1],Rect2(26,118,638,48),33,TEAL)
	UI.label(u,p,"50% szans na porażkę. Wszystkie 10 sztuk przepadnie.",Rect2(26,177,638,48),29,Color("#992827"))
	var bound=picks.keys().any(func(id):return Loot.bound(u.s,id)>0)
	UI.label(u,p,"Wynik również będzie niehandlowy." if bound else "Tej operacji nie można cofnąć.",Rect2(26,225,638,44),27,DARK)
	UI.button(u,p,Rect2(34,292,289,72),_close,"Anuluj",36)
	UI.button(u,p,Rect2(363,292,289,72),_commit,"Przetop 10",36,Color("#ff9769"))

func _commit():
	if committing or _sum()!=10 or not is_instance_valid(modal):return
	committing=true
	_close()
	u.melt(picks.duplicate())
	if is_inside_tree():
		committing=false
		_cancel()

func _input(e):
	if is_instance_valid(modal) and e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close()
