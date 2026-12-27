extends "res://ui/Page.gd"

const UI = preload("res://ui/FarmUI.gd")

func story(u, clip=-1):
	var end=u.page=="ending" if clip<0 else clip>0
	var polar=end and u.s.act==2 and u.s.finished if clip<0 else clip==2
	var p=u.paper(Rect2(77,131,525,494),-6.0,"photo","tape")
	u.pic(p,"running" if not end else ("polar" if polar else "oasis"),Rect2(17,18,491,351))
	u.txt(p,"Jesień na farmie" if not end else ("Biegun południowy" if polar else "Pozdrowienia z oazy!"),Rect2(12,377,500,91),54,"hand",BLUE,"center")
	var q=u.paper(Rect2(566,74,625,652),3.0,"plain","pin")
	u.txt(q,"Akt I     •     Na południe" if not end else ("Finał     •     Biegun" if polar else "Akt II     •     Antarktyda"),Rect2(30,34,565,55),35,"thin",TEAL,"center")
	var title="Jeszcze dolecę!" if not end else ("Koniec mapy!" if polar else "Ale tu gorąco!")
	u.txt(q,title,Rect2(16,87,593,104),73 if not end else 61,"marker",BLUE,"center")
	var copy="Bociany odleciały do ciepłych krajów. Kiedy zobaczyły mój pierwszy start, ze śmiechu pogubiły pióra.\n\nMam deskę, trzy gwoździe i całą jesień. Zbuduję maszynę i dogonię je w oazie!"
	if end:
		copy="Doleciałem! Po trzech dniach w tym upale mam dość. Na Antarktydzie na pewno jest chłodniej.\n\nW oazie zbuduję nową rampę. Cały mój sprzęt czeka na farmie. Zawsze mogę tam wrócić!"
	if end and not polar and clip<0 and u.s.has("old_polar"):
		copy="Czas na nową trasę! Mój sprzęt i pieniądze z poprzedniej wersji czekają na farmie.\n\nZ oazy ruszam od zera. Zostają mi medale, relikty i bonusy. Do farmy wrócę w zakładce Wyprawa."
	if polar:
		copy="Docieram na biegun południowy. Ze śniegu wystaje tabliczka. „Tu kończy się mapa”.\n\nWbijam obok własną. „Kurczaki potrafią latać”. Teraz lecę po 30 i 36 km. Każdy stopień prestiżu daje mi o 5% więcej pieniędzy!"
	u.txt(q,copy,Rect2(51,195,523,267),29,"body",INK)
	u.pic(q,"route",Rect2(43,459,542,89))
	if clip>=0:
		u.btn(q,"Wróć do sklepu",Rect2(115,538,401,87),u.go.bind("shop",10),48,"go")
	elif end and not polar:
		u.btn(q,"Zostaję w Akcie I",Rect2(27,544,247,78),u.switch_act.bind(1),32,"box")
		u.btn(q,"Na Antarktydę!",Rect2(286,537,308,90),u.switch_act.bind(2),41,"go")
	else:
		u.btn(q,"Do warsztatu!" if not end else "Biję rekordy!",Rect2(115,538,401,87),u._story_next,48,"go")
	var slip=u.paper(Rect2(106,644,410,84),-2.0,"yellow")
	u.txt(slip,"Spacja   •   dalej",Rect2(12,3,382,76),38,"hand",INK,"center")

# Pauza jest oknem, więc Esc i B zawsze wracają do lotu.
func pause(u):
	var root=Control.new()
	UI.mount(u,root)
	var veil=UI.modal(root,u._pause,Color("#12081a8c"))
	veil.set_meta("fly",u._pause)
	var p=UI.panel(veil,Rect2(540,262,520,372),UI.PAPER,20,6,6)
	UI.panel(p,Rect2(6,6,508,82),UI.ORANGE,13,0,0)
	UI.label(u,p,"Lot trwa  ·  LAN" if u.team.online() else "Pauza",Rect2(20,6,480,82),50,UI.INK,"marker")
	var go=UI.button(u,p,Rect2(80,116,360,84),u._pause,"Leć dalej",40,UI.BUY)
	go.name="Resume"
	go.set_meta("nav_start",true)
	UI.button(u,p,Rect2(80,224,360,66),u.go.bind("work"),"Przerwij lot",31,UI.LIGHT).name="Quit"
	UI.label(u,p,"Przerwany lot nie daje wypłaty.",Rect2(20,302,480,48),23,UI.GREY)
	return root
