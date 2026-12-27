extends Control

## Trzy miejsca na grę. Klawisze 1–3 wybierają je bezpośrednio.
const UI = preload("res://ui/FarmUI.gd")
const Shell = preload("res://ui/Shell.gd")
var u

func setup(game, _arg: int) -> void:
	u = game
	Shell.scenery(u,self)
	UI.label(u,self,"Nowa gra" if u.new_only else "Zapisy",Rect2(200,44,1200,100),76,UI.HONEY,"marker")
	UI.button(u,self,Rect2(28,44,196,64),u.router.act.bind(u,"back"),"‹  Wróć",30).name = "Back"
	var free = -1
	u.default_slot = -1 if u.new_only else u._last_slot()
	for i in u.SaveSlots.NAMES.size():
		var info = u._slot_info(i)
		if info.is_empty() and free<0:free = i
	if u.default_slot<0:u.default_slot = free
	for i in u.SaveSlots.NAMES.size():_card(i,u._slot_info(i))
	var msg = "Gra zapisuje się sama po każdym locie i zakupie. Zapis wyzerujesz w ustawieniach."
	if u.new_only:msg = "Wybierz wolne miejsce." if free>=0 else "Brak wolnych miejsc. Wczytaj grę i wyzeruj wybrany zapis w ustawieniach."
	UI.label(u,self,msg,Rect2(150,776,1300,50),28,UI.PAPER)

func _card(i: int, info: Dictionary) -> void:
	var data = info.get("data",{})
	var broken = info.get("damaged",false)
	var p = UI.panel(self,Rect2(104+i*474,168,444,580),UI.PAPER,20,6,7)
	var head = UI.panel(p,Rect2(6,6,432,70),UI.HONEY if i==u.save_slot else UI.ORANGE,14,0,0)
	head.draw.connect(func():UI.keycap(head,u.fonts.body,Vector2(18,19),str(i+1),UI.INK,32.))
	UI.label(u,head,"Zapis %d"%(i+1),Rect2(60,0,312,70),42,UI.INK,"marker")
	var art = UI.panel(p,Rect2(22,92,400,220),Color("#a9dfe9"),14,4,0)
	var picture = "crate"
	if not data.is_empty():picture = "polar" if data.act==2 else "running" if data.cleared>0 else "photo"
	var image = u.pic(art,picture,Rect2(20,10,360,200))
	if data.is_empty():image.modulate.a = .45
	if broken:
		UI.label(u,p,"Nie można wczytać",Rect2(14,326,416,56),36,UI.WARN,"marker")
		UI.label(u,p,"Brak sprawnej kopii zapasowej",Rect2(14,384,416,46),25,UI.INK)
		return
	if data.is_empty():
		UI.label(u,p,"Wolne miejsce",Rect2(14,344,416,60),38,UI.GREY,"marker")
	else:
		var act2 = data.act==2
		UI.label(u,p,"%s   •   Dzień %d"%["Akt II" if act2 else "Akt I",u.progress.day(data)],Rect2(14,322,416,48),31,UI.INK,"marker")
		UI.label(u,p,"Rekord  %s m"%u.num(data.get("polar" if act2 else "record",0)),Rect2(14,372,416,40),26,UI.TEAL)
		UI.label(u,p,"%s   •   %d medali"%[u.money(data.cash),data.badges.size()]+("   •   Kopia" if info.get("backup",false) else ""),Rect2(14,410,416,40),26,UI.TEAL)
	if u.new_only and not data.is_empty():
		UI.label(u,p,"Zajęte",Rect2(62,476,320,74),32,UI.GREY)
		return
	var word = "Wróć do gry" if i==u.save_slot else "Nowa gra" if data.is_empty() else "Wczytaj"
	var b = UI.button(u,p,Rect2(62,474,320,78),u._choose_slot.bind(i),word,36,UI.HONEY if data.is_empty() else UI.BUY)
	b.name = "Slot%d"%i
	if i==u.default_slot:b.set_meta("nav_start",true)
