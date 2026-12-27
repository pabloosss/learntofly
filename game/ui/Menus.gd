extends "res://ui/Page.gd"

func story(u, clip=-1):
	var end=u.page=="ending" if clip<0 else clip>0
	var polar=end and u.s.finished if clip<0 else clip==2
	var p=u.paper(Rect2(77,131,525,494),-6.0,"photo","tape")
	u.pic(p,"running" if not end else ("polar" if polar else "oasis"),Rect2(17,18,491,351))
	u.txt(p,"Jesień na farmie" if not end else ("Biegun południowy" if polar else "Pozdrowienia z oazy!"),Rect2(12,377,500,91),54,"hand",BLUE,"center")
	var q=u.paper(Rect2(566,74,625,652),3.0,"plain","pin")
	u.txt(q,"Akt I     •     Na południe" if not end else ("Finał     •     Biegun" if polar else "Akt II     •     Antarktyda"),Rect2(30,34,565,55),35,"thin",TEAL,"center")
	var title="Jeszcze dolecę!" if not end else ("Koniec mapy!" if polar else "No i kto się śmieje?")
	u.txt(q,title,Rect2(16,87,593,104),73 if not end else 61,"marker",BLUE,"center")
	var copy="Bociany odleciały do ciepłych krajów. Kiedy zobaczyły mój pierwszy start, ze śmiechu pogubiły pióra.\n\nMam deskę, trzy gwoździe i całą jesień. Zbuduję maszynę i dogonię je w oazie!"
	if end:
		copy="Bocianom opadły dzioby. Jeden nawet spadł z leżaka!\n\nWracam na farmę po rozbieg. Tym razem za pustynią i oazą polecę dalej, nad ocean i lądolód. Czas na Ekspedycje!"
	if polar:
		copy="Docieram na biegun południowy. Ze śniegu wystaje tabliczka. „Tu kończy się mapa”.\n\nWbijam obok własną. „Kurczaki potrafią latać”. Teraz kolej na rekordy!"
	u.txt(q,copy,Rect2(51,195,523,267),29,"body",INK)
	u.pic(q,"route",Rect2(43,459,542,89))
	if clip>=0:
		u.btn(q,"Wróć do sklepu",Rect2(115,538,401,87),u.go.bind("bonus",10),48,"go")
	else:
		u.btn(q,"Do warsztatu!" if not end else ("Wracam na farmę" if polar else "Na Antarktydę!"),Rect2(115,538,401,87),u._story_next,48,"go")
	var slip=u.paper(Rect2(106,644,410,84),-2.0,"yellow")
	u.txt(slip,"Spacja   •   dalej",Rect2(12,3,382,76),38,"hand",INK,"center")

func _card(u, title):
	var p=u.paper(Rect2(173,59,934,687),-1.6,"plain","tape")
	u.txt(p,title,Rect2(52,26,661,91),64,"hand",BLUE)
	u.btn(p,"Wróć",Rect2(777,22,187,69),u.go.bind("work"),39,"back")
	return p

func settings(u):
	var p=_card(u, "Ustawienia")
	if u.page=="reset":
		u.txt(p,"Zacząć zapis %d od nowa?"%(u.save_slot+1),Rect2(45,180,840,96),57,"hand",RED,"center")
		u.txt(p,"Postęp i sprzęt w tym zapisie zostaną wyzerowane. Pozostałe zapisy zachowasz.",Rect2(126,292,680,103),32,"body",INK,"center")
		u.btn(p,"Zachowaj zapis",Rect2(75,481,365,86),u.go.bind("settings"),40,"go")
		u.btn(p,"Usuń i zacznij od nowa",Rect2(470,481,393,86),u._reset,34,"warn")
		return
	var rows=[["audio","Efekty dźwiękowe"],["motion","Animacje kartek"],["skip","Pomijaj plan w grze solo"],["assist","Pomoc w obniżaniu lotu przed celem"]]
	for i in range(rows.size()):
		var pair=rows[i]
		var y=138+79*i
		u.txt(p,pair[1],Rect2(60,y,565,61),31)
		u.btn(p,"Tak" if u.s[pair[0]] else "Nie",Rect2(669,y,185,61),u._toggle.bind(pair[0]),36,"active" if u.s[pair[0]] else "box")
	u.btn(p,"Jak grać?",Rect2(65,480,328,80),u.go.bind("help"),47,"go")
	u.btn(p,"Nowa gra",Rect2(526,480,328,80),u.go.bind("reset"),39,"warn")
	u.txt(p,"Zapis %d  ·  Po każdym locie i zakupie."%(u.save_slot+1),Rect2(64,583,510,66),31,"thin",BLUE)
	if not OS.has_feature("web"):
		u.btn(p,"Zakończ grę",Rect2(526,587,328,62),u._quit_game,36,"box")

func help(u):
	var p=_card(u, "Szkoła latania")
	var lines=[
		["Cel","Rozbij po kolei siedem przeszkód i doleć do oazy. Pokonane cele znikają na stałe."],
		["A / D    S","A podnosi dziób, D opuszcza. Przytrzymaj, żeby zrobić obrót o 360°. Puść, by zachować kąt. S wyrównuje."],
		["Mysz","Przytrzymaj lewy przycisk. Wskaż kierunek dookoła kurczaka. Prawy przycisk wyrównuje."],
		["Spacja","Trzymaj, żeby lecieć na rakiecie. Fajerwerki palą się do końca. Każdy impuls wymaga osobnego naciśnięcia."],
		["E","W aktywnych pojazdach wciśnij na końcu rampy, gdy pojawi się zielone pole."],
		["Siła","Portret u dołu wskazuje cel. Zielona obwódka oznacza gotowość. W kampanii słabszy cios też zostawia ślad."],
		["Esc","Pauza w locie solo. W LAN czas płynie dalej. F wysyła partnerowi porcję paliwa."]]
	for i in range(lines.size()):
		var y=111+i*78
		u.txt(p,lines[i][0],Rect2(51,y,167,76),33,"hand",RED)
		u.txt(p,lines[i][1],Rect2(237,y,649,76),24,"body",INK)

func pause(u):
	var p=u.paper(Rect2(375,219,530,362),-2.2,"plain","pin")
	u.txt(p,"Lot trwa • LAN" if u.team.online() else "Pauza",Rect2(19,31,490,85),55,"hand",BLUE,"center")
	u.btn(p,"Leć dalej",Rect2(91,127,344,79),u._pause,44,"go")
	u.btn(p,"Przerwij lot",Rect2(91,231,344,65),u.go.bind("work"),36,"warn")
	return p
