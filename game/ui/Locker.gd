extends Control
## Stan filtrów pozostaje w sesji. Zapis profilu zmienia się dopiero po
## wybraniu nowości, zmianie zestawu lub zatwierdzeniu przetopu.
const UI=preload("res://ui/FarmUI.gd")
const Bar=preload("res://ui/KitBar.gd")
const Loot=preload("res://progression/Loot.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Guide=preload("res://ui/RelicGuide.gd")
const Costumes=preload("res://render/Costumes.gd")
const SORTS=["Kolekcja","Nazwa A–Z","Rzadkość","Liczba sztuk","Najnowsze"]
const SHOW=["Wszystkie","Posiadane","Nowe","Duplikaty"]
const COLLECTIONS=["Cały album","Pełne","Rozpoczęte","Brakujące"]
const PAPER=Bar.PAPER
const TEAL=Bar.SEA
const MINT=Bar.MINT
const DARK=Bar.INK
const WOOD=Color("#814128")
var u
var tab:int
var grid:Control
var note:Control
var field:LineEdit
var sort_id=0
var mode=0
var tier=-1
var category=-1
var sheet=0
var selected=""
var read_new=""
var picks={}
var modal:Panel
var committing=false
var pages=1
var filters=[]
var page_size=12
var line_y=121

func setup(game,section:int):
	u=game
	tab=section
	Bar.header(u,self,tab)
	if tab==0:
		page_size=9
		line_y=264
		mode=1
		sort_id=4
	elif tab==5:mode=1
	var view=u.locker_views.get(tab,{})
	mode=view.get("mode",mode)
	tier=view.get("tier",-1)
	category=view.get("category",-1)
	sort_id=view.get("sort",sort_id)
	sheet=view.get("sheet",0)
	selected=view.get("selected","")
	_search(view.get("query",""))
	grid=Control.new()
	grid.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(grid)
	var rect=Rect2(1032,262,545,616) if tab==0 else Rect2(1004,119,570,755)
	note=UI.panel(self,rect,UI.PAPER,20,6,7)
	if u.locker_focus!="":
		var id=u.locker_focus
		u.locker_focus=""
		var swap=u.locker_swap
		u.locker_swap=false
		_focus(id)
		if swap and is_inside_tree() and tab==0 and u.s.closet.active.size()==5:_swap_menu()
	else:_refresh()

func _draw():
	Bar.background(self)

func _search(query:String):
	field=LineEdit.new()
	field.placeholder_text="Nazwa lub efekt…" if tab in [0,5] else "Szukaj…"
	field.clear_button_enabled=true
	field.max_length=60
	field.position=Vector2(24,line_y)
	field.size=Vector2(304,62)
	field.add_theme_font_override("font",u.fonts.body)
	field.add_theme_font_size_override("font_size",28)
	field.add_theme_color_override("font_color",UI.INK)
	field.add_theme_color_override("caret_color",TEAL)
	field.add_theme_color_override("font_placeholder_color",Color("#726153"))
	field.add_theme_color_override("clear_button_color",UI.INK)
	field.add_theme_color_override("selection_color",UI.HONEY)
	field.add_theme_stylebox_override("normal",UI.plate(UI.LIGHT,12,5,0))
	field.add_theme_stylebox_override("focus",UI.plate(Color.TRANSPARENT,12,4,0,TEAL))
	add_child(field)
	field.text=query
	field.text_changed.connect(func(_value):_reset())
	field.text_submitted.connect(func(_value):field.release_focus())
	for i in 3:
		var b=UI.button(u,self,Rect2(339+i*219,line_y,211,61),_dropdown.bind(i),"",26,Bar.SLATE)
		b.tooltip_text=["Widok","Rodzaj kolekcji" if tab==4 else "Rzadkość","Sortowanie"][i]
		filters.append(UI.label(u,b,"",Rect2(9,1,166,57),26,UI.LIGHT))
		b.draw.connect(func():
			b.draw_colored_polygon(PackedVector2Array([Vector2(177,26),Vector2(194,26),Vector2(185,36)]),UI.HONEY)
		)

func _dropdown(index:int):
	if is_instance_valid(modal):return
	var choices=[COLLECTIONS if tab==4 else SHOW,["Typ skrzyni","Stałe","Sezonowe"] if tab==4 else ["Rzadkość"]+Loot.RARITY.slice(0,5 if tab==5 else 6),SORTS][index]
	var current=[mode,tier+1,sort_id][index]
	_overlay()
	modal.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed:_close()
	)
	var options=range(choices.size())
	if tab==4 and index==2:options.erase(2)
	var menu=UI.panel(modal,Rect2(334+index*219,line_y+66,226,66+options.size()*55),DARK,16,4,6)
	menu.mouse_filter=Control.MOUSE_FILTER_STOP
	UI.label(u,menu,["Pokaż","Kolekcje" if tab==4 else "Rzadkość","Sortuj wg"][index],Rect2(9,5,208,44),27,Bar.PALE,"marker")
	for row in options.size():
		var i=options[row]
		var txt=choices[i]
		if index==1 and i==0:txt="Wszystkie"
		UI.button(u,menu,Rect2(7,51+row*55,212,53),_filter.bind(index,i),txt,26,UI.HONEY if i==current else UI.PAPER)

func _filter(key:int,value:int):
	_close()
	match key:
		0:mode=value
		1:tier=value-1
		2:sort_id=value
	_reset()

func _by_category(i):
	category=i
	_reset()

func _clear_filters():
	mode=1 if tab in [0,5] else 0
	category=-1
	tier=-1
	field.text=""
	_reset()

func _reset():
	sheet=0
	read_new=""
	selected=""
	_refresh()

func _wipe(p):
	for c in p.get_children():
		p.remove_child(c)
		c.queue_free()

func _amount(id):
	if tab==5:return Loot.available(u.s,id)-picks.get(id,0)
	if tab==4:return Loot.pool(id).filter(func(part):return Loot.count(u.s,part)>0).size()
	return Loot.count(u.s,id)

func _list():
	var found=[]
	var text=field.text.strip_edges().to_lower()
	var rank=_rank()
	for id in Loot.items(0 if tab==5 else tab):
		var item=Loot.info(id)
		if tab==5 and (item.rank==5 or Loot.available(u.s,id)<1 or (rank>=0 and rank!=item.rank)):continue
		if category>=0 and Guide.category(item)!=Guide.CATEGORIES[category]:continue
		if tab==4:
			if tier>=0 and int(item.set_id==7)!=tier:continue
			var n=_amount(id)
			if mode==1 and n<Loot.pool(id).size():continue
			if mode==2 and (n==0 or n==Loot.pool(id).size()):continue
			if mode==3 and n>0:continue
		else:
			if tier>=0 and item.rank!=tier:continue
			if mode==1 and tab!=5 and not _amount(id):continue
			if mode==2 and id not in u.s.closet.fresh and id!=read_new:continue
			if mode==3 and Loot.count(u.s,id)<2:continue
		if not text.is_empty():
			var hay=item.name+" "+item.desc
			if item.kind=="relic":hay+=" "+Guide.headline(item)+" "+Guide.detail(item)
			if item.set_id>=0:hay+=" "+Loot.THEME[item.set_id]
			if not hay.to_lower().contains(text):continue
		found.append(id)
	match sort_id:
		1:found.sort_custom(func(a,b):return Loot.info(a).name.naturalnocasecmp_to(Loot.info(b).name)<0)
		2:found.sort_custom(func(a,b):return Loot.info(a).rank>Loot.info(b).rank)
		3:found.sort_custom(func(a,b):return _amount(a)>_amount(b))
		4:found.sort_custom(func(a,b):return u.s.closet.order.find(a)>u.s.closet.order.find(b))
	return found

func _focus(id):
	if id not in _list():
		mode=1 if Loot.count(u.s,id)>0 else 0
		category=-1
		tier=-1
		field.text=""
	selected=id
	sheet=maxi(0,floori(_list().find(id)/float(page_size)))
	_choose(id)

func _turn(n):
	if sheet+n<0 or sheet+n>=pages:return
	sheet+=n
	_refresh()

func _refresh():
	_wipe(grid)
	_wipe(note)
	filters[0].text=COLLECTIONS[mode] if tab==4 else SHOW[mode]
	filters[1].text="Rzadkość" if tier<0 else Loot.RARITY[tier]
	if tab==4:filters[1].text=["Stałe","Sezonowe","Typ skrzyni"][tier]
	filters[2].text=SORTS[sort_id]
	var found=_list()
	pages=maxi(1,ceili(float(found.size())/page_size))
	sheet=clampi(sheet,0,pages-1)
	var batch=found.slice(sheet*page_size,(sheet+1)*page_size)
	if selected not in batch:selected="" if not batch else batch[0]
	u.locker_views[tab]={"sort":sort_id,"mode":mode,"tier":tier,"category":category,"query":field.text,"sheet":sheet,"selected":selected}
	if tab==0:_belt()
	for k in batch.size():_tile(batch[k],k)
	if batch.is_empty():_empty()
	if sheet>0:UI.button(u,grid,Rect2(28,827,175,53),_turn.bind(-1),"‹  Poprzednia",26)
	if sheet<pages-1:UI.button(u,grid,Rect2(821,827,174,53),_turn.bind(1),"Następna  ›",26)
	var msg="Wyniki  %d"%found.size()
	if pages>1:msg="Strona %d z %d     •     "%[sheet+1,pages]+msg
	UI.label(u,grid,msg,Rect2(208,827,604,52),27,Bar.PALE)
	if tab==5:_furnace()
	elif selected:
		if tab==0:_relic()
		else:_details()
	else:
		Art.icon(u,note,Loot.preferred_box(u.s),Rect2(110,88,316,208))
		UI.label(u,note,"Jak zdobyć przedmioty?",Rect2(23,320,500,58),39,DARK,"marker")
		UI.label(u,note,"Graj aktywnie, żeby zdobywać skrzynki.",Rect2(24,388,497,45),27,TEAL)
		UI.label(u,note,"Każda daje relikt i 1% szansy na strój.",Rect2(24,430,497,45),27,TEAL)
		UI.button(u,note,Rect2(50,509,441,74),u.go.bind("cargo"),"Moje skrzynki   ×%d"%u.s.chests,33,UI.HONEY)

func _empty():
	var empty=tab==0 and not Loot.items(0).any(func(id):return Loot.count(u.s,id)>0)
	var label="Nie masz jeszcze reliktów" if empty else "Nic nie pasuje do filtrów"
	var action=_clear_filters
	var text="Wyczyść filtry"
	if empty:
		action=_show_all
		text="Obejrzyj wszystkie relikty"
	if tab==5:
		label="Nie masz wolnych reliktów tej rzadkości." if _rank()>=0 else "Brak wolnych reliktów do przetopienia."
		action=u.go.bind("locker",0)
		text="Moje relikty"
	UI.label(u,grid,label,Rect2(33,478,940,74),48,PAPER,"marker")
	UI.button(u,grid,Rect2(296,592,427,65),action,text,30,Bar.PALE)

func _show_all():
	mode=0
	category=-1
	tier=-1
	field.text=""
	_reset()

func _belt():
	var active=u.s.closet.active
	var rail=UI.panel(grid,Rect2(23,119,1554,126),DARK,17,4,5)
	UI.label(u,rail,"W locie",Rect2(21,9,180,56),41,UI.HONEY,"marker","left")
	UI.label(u,rail,"Aktywne  %d / 5"%active.size(),Rect2(22,64,178,42),27,Bar.PALE,"body","left")
	for i in 5:
		var x=211+266*i
		var r=Rect2(x,12,258,101)
		if i<active.size():
			var id=active[i]
			var item=Loot.info(id)
			var b=UI.button(u,rail,r,_focus.bind(id),"",24,Bar.BLUE)
			b.add_theme_stylebox_override("normal",UI.plate(Bar.BLUE,13,3,2,MINT))
			Art.icon(u,b,id,Rect2(7,13,72,72))
			UI.label(u,b,item.name,Rect2(82,9,167,40),24,UI.PAPER,"body","left")
			UI.label(u,b,Guide.headline(item),Rect2(81,48,169,42),24,MINT,"body","left")
			b.tooltip_text=Guide.detail(item)
		else:
			var p=UI.panel(rail,r,Color("#193144"),13,3,0)
			UI.label(u,p,"Miejsce %d"%[i+1],Rect2(12,21,234,58),28,Color("#7fa8bd"))
	for i in Guide.CATEGORIES.size()+1:
		var caption="Wszystkie bonusy" if i==0 else Guide.CATEGORIES[i-1]
		var x=24 if i==0 else 260+(i-1)*188
		var w=225 if i==0 else 179
		var current=category==i-1
		UI.button(u,grid,Rect2(x,342,w,51),_by_category.bind(i-1),caption,25,UI.HONEY if current else Bar.SLATE,DARK if current else UI.LIGHT)

func _tile(id,k):
	var item=Loot.info(id)
	var count=_amount(id)
	var owned=count>0 or tab==4
	var active=(id==selected if tab!=5 else id in picks)
	var equipped=Loot.equipped(u.s,id)
	var rim=Loot.COLORS[item.rank] if item.kind in ["skin","relic"] else Bar.PALE
	var paper=Color("#fff6db") if owned else Color("#cbd9df")
	var box=Rect2(25+(k%4)*244,201+floori(k/4.0)*204,234,194)
	if tab==0:box=Rect2(25+(k%3)*330,407+floori(k/3.)*138,318,128)
	var b=UI.button(u,grid,box,_choose.bind(id),"",26,paper)
	b.name="Item_"+id
	b.add_theme_stylebox_override("normal",UI.plate(paper,14,5,4,UI.HONEY if active else DARK))
	b.add_theme_stylebox_override("hover",UI.plate(UI.LIGHT,14,5,4,UI.HONEY))
	var badge="Założony" if equipped else ("Nowy" if id in u.s.closet.fresh else "")
	if tab==0:
		b.draw.connect(func():
			b.draw_circle(Vector2(58,63),45,rim.lerp(paper,.5),true,-1,true)
			b.draw_line(Vector2(113,81),Vector2(298,81),Color("#8c67453a"),2,true)
		)
		var art=Art.icon(u,b,id,Rect2(12,16,92,92))
		if not owned:art.modulate.a=.46
		UI.label(u,b,item.name,Rect2(111,10,193,35),27,DARK,"body","left")
		UI.label(u,b,Guide.headline(item),Rect2(111,42,193,37),25,TEAL,"body","left")
		var tag=badge if badge else Loot.RARITY[item.rank] if owned else "Brak"
		var stamp=UI.panel(b,Rect2(111,88,123,29),MINT if equipped else UI.HONEY if badge else rim.lerp(UI.PAPER,.27),7,0,0)
		UI.label(u,stamp,tag,Rect2(2,0,119,29),21,DARK)
		if count>1:UI.label(u,b,"×%d"%count,Rect2(237,84,66,34),24,DARK,"body","right")
		b.tooltip_text=Guide.detail(item)
		return
	var icon=Art.icon(u,b,id,Rect2(23,15,186,122))
	if not owned:icon.modulate.a=.55
	var tag="×%d"%count if count else "—"
	if tab==4:tag="%d / %d"%[count,Loot.pool(id).size()]
	var stock=UI.panel(b,Rect2(159,9,66,34),DARK,9,0,0)
	UI.label(u,stock,tag,Rect2(2,0,62,34),24,UI.LIGHT)
	if id in picks:badge="+%d"%picks[id]
	elif equipped and tab==5:badge="W zapasie"
	if badge:
		var flag=UI.panel(b,Rect2(8,9,87,33),UI.HONEY if badge=="Nowy" else MINT,7,2,1)
		UI.label(u,flag,badge,Rect2(2,0,83,33),21)
	UI.panel(b,Rect2(13,137,208,5),rim,2,0,0)
	UI.label(u,b,Loot.THEME[item.set_id] if tab==4 else item.name,Rect2(11,144,210,41),29)
	b.tooltip_text=item.name+"   •   "+(Guide.headline(item) if tab==5 else item.desc)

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

func _relic():
	var item=Loot.info(selected)
	var qty=Loot.count(u.s,selected)
	var worn=Loot.equipped(u.s,selected)
	var color=Loot.COLORS[item.rank]
	var frame=UI.panel(note,Rect2(15,14,515,226),Bar.BLUE,15,4,0)
	frame.draw.connect(func():
		var p=Vector2(257,105)
		for j in 17:
			var dir=Vector2.from_angle(j*TAU/17)
			var r=Vector2(245,99)
			frame.draw_colored_polygon(PackedVector2Array([p,p+dir*r,p+dir.rotated(.16)*r]),Color(color,.2))
		frame.draw_arc(p,89,0,TAU,55,Color(color,.48),3,true)
		frame.draw_arc(p,96,-.3,1.43,18,Color(color,.6),3,true)
	)
	var tag=UI.panel(frame,Rect2(12,12,148,40),color.lerp(UI.PAPER,.19),10,3,1)
	UI.label(u,tag,Loot.RARITY[item.rank],Rect2(3,0,142,40),24,DARK)
	UI.label(u,frame,Loot.THEME[item.set_id],Rect2(356,9,142,40),27,Bar.PALE,"body","right")
	Art.icon(u,frame,selected,Rect2(153,4,210,197))
	UI.label(u,frame,"Masz ×%d"%qty if qty else "Podgląd",Rect2(17,169,123,42),25,UI.PAPER,"body","left")
	if worn:UI.label(u,frame,"W locie",Rect2(382,164,113,48),27,MINT,"marker","right")
	UI.label(u,note,item.name,Rect2(17,243,511,61),46,DARK,"marker")
	UI.label(u,note,Guide.headline(item),Rect2(17,302,511,51),37,TEAL)
	var info=Guide.detail(item)
	var tip=u.txt(note,info,Rect2(24,357,497,99),27,"body",DARK,"center")
	u.workshop._description(tip,info,27,99)
	var source="W skrzynkach drewnianych, srebrnych i złotych"
	if item.set_id==7:source="W skrzynce sezonowej"
	if qty:
		source="Aktywny w obu aktach" if worn else "Załóż relikt, aby włączyć premię."
		if qty>1:source="Duplikaty nie zwiększają bonusu. Możesz je przetopić." if item.rank<5 else "Duplikaty nie zwiększają bonusu."
	UI.label(u,note,source,Rect2(21,458,503,46),24,WOOD)
	if qty:
		var swap=not worn and u.s.closet.active.size()>=5
		var text="Zdejmij" if worn else "Zamień z aktywnym" if swap else "Załóż relikt"
		var b=UI.button(u,note,Rect2(27,512,491,78),_swap_menu if swap else _toggle.bind(selected),text,36,UI.HONEY if worn or swap else MINT)
		b.name="Equip"
		if Loot.bound(u.s,selected):b.tooltip_text="Przypisane do profilu   ×%d"%Loot.bound(u.s,selected)
	else:
		var box=Loot.SEASON if item.set_id==7 else "wood"
		UI.button(u,note,Rect2(27,512,491,78),u.offer.bind(box,false,item.set_id),"Zobacz szanse w skrzynce",31,UI.HONEY)

func _overlay():
	modal=UI.panel(self,Rect2(0,0,1600,900),Color("#061224ac"),0,0,0)
	modal.mouse_filter=Control.MOUSE_FILTER_STOP

func _swap_menu():
	if is_instance_valid(modal):return
	_overlay()
	var p=UI.panel(modal,Rect2(355,99,890,702),UI.PAPER,20,6,6)
	UI.label(u,p,"Który relikt zdjąć?",Rect2(35,12,820,76),51,DARK,"marker")
	var item=Loot.info(selected)
	UI.label(u,p,"Założysz   "+item.name+"   •   "+Guide.headline(item),Rect2(24,89,842,61),32,TEAL)
	for i in u.s.closet.active.size():
		var id=u.s.closet.active[i]
		var old=Loot.info(id)
		var b=UI.button(u,p,Rect2(30,156+i*88,830,81),_swap.bind(id,selected),"",27,Bar.BLUE)
		Art.icon(u,b,id,Rect2(14,6,72,68))
		UI.label(u,b,old.name,Rect2(106,0,249,80),30,UI.LIGHT,"body","left")
		UI.label(u,b,Guide.headline(old),Rect2(359,0,310,80),27,Bar.PALE,"body","left")
		UI.label(u,b,"Zamień",Rect2(676,0,133,80),29,UI.HONEY,"marker")
		b.tooltip_text=Guide.detail(old)
	UI.button(u,p,Rect2(277,611,336,68),_close,"Anuluj",32,Bar.PALE)

func _swap(old:String,next:String):
	if not is_instance_valid(modal) or old not in u.s.closet.active or next!=selected:return
	var previous=u.s.duplicate(true)
	var target=u.s.closet.active.find(old)
	var err=Loot.toggle(u.s,old)
	if not err:err=Loot.toggle(u.s,next)
	if err:
		u.s=previous
		u.note(err)
		return
	u.s.closet.active.erase(next)
	u.s.closet.active.insert(target,next)
	_close()
	if u._store_loot(previous):
		u.sound("buy")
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
	var kind=Loot.RARITY[item.rank] if tab==1 else Bar.TABS[tab]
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
	if tab==4:
		var pool=Loot.pool(selected)
		for j in pool.size():
			var id=pool[j]
			var tile=UI.button(u,note,Rect2(37+j%5*101,436+floori(j/5.0)*70,90,64),u.locate_item.bind(id),"",20,Color.TRANSPARENT)
			tile.add_theme_stylebox_override("hover",UI.plate(Color("#eac76640"),9,2,0,TEAL))
			tile.tooltip_text=Loot.info(id).name
			var icon=Art.icon(u,tile,id,Rect2(1,1,88,62))
			if not Loot.count(u.s,id):icon.modulate.a=.33
	else:
		var hint="Kolekcja   •   "+Loot.THEME[item.set_id] if item.set_id in range(8) else "Klasyczne kolory koguta"
		if tab==3:hint="Przedmiot specjalny"
		UI.label(u,note,hint,Rect2(31,467,508,62),26,DARK)
	if selected=="c0" and worn:UI.label(u,note,"Klasyczne upierzenie",Rect2(30,592,510,71),32,TEAL)
	elif tab==1 and owned:
		UI.button(u,note,Rect2(30,592,510,71),_toggle.bind(selected),"Zdejmij" if worn else "Załóż",38,MINT if not worn else UI.HONEY)
	elif tab==4 or (tab==1 and item.set_id>=0):
		var box=Loot.SEASON if item.set_id==7 else "wood"
		var text="Szanse w skrzynce sezonowej" if item.set_id==7 else "Szanse w drewnianej skrzynce"
		UI.button(u,note,Rect2(30,592,510,71),u.offer.bind(box,false,item.set_id),text,32,UI.HONEY)
	else:UI.label(u,note,"Kolekcja osobista",Rect2(30,592,510,71),32,TEAL)
	if tab==4:UI.button(u,note,Rect2(30,678,510,55),u.go.bind("cargo"),"Moje skrzynki",27,Bar.PALE)
	elif owned and u.platform.ready_for("market"):UI.button(u,note,Rect2(30,678,510,55),u.trade_info.bind(selected),"Rynek Steam",26)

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
	else:UI.label(u,note,"Brakuje jeszcze   %d"%(10-ids.size()),Rect2(35,598,500,65),34,DARK)
	UI.button(u,note,Rect2(145,686,280,46),_cancel,"Opróżnij piec",27)

func _close():
	modal.hide()
	modal.queue_free()
	modal=null

func _confirm():
	if is_instance_valid(modal):return
	_overlay()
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
	if is_instance_valid(modal):
		if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_close()
		return
	if e is InputEventMouseButton and e.pressed and pages>1:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			get_viewport().set_input_as_handled()
			_turn(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
	if e is InputEventKey and e.pressed and not e.echo:
		if field.has_focus():
			if e.keycode==KEY_ESCAPE:
				field.release_focus()
				get_viewport().set_input_as_handled()
		elif e.keycode in [KEY_LEFT,KEY_RIGHT]:
			get_viewport().set_input_as_handled()
			_turn(1 if e.keycode==KEY_RIGHT else -1)
