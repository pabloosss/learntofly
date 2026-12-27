extends "res://ui/TripPage.gd"

const CARDS = [
	["Seria","tank","Rozbij jak najwięcej celów za jednym razem. Lecisz swoim sprzętem. Wypłata tylko za nowe medale i wyzwania."],
	["Klasyczny","kite","Przeleć 6 km bez przeciwników. Zaczynasz od deski i budujesz maszynę za zarobki z lotów. Osobna kasa i sprzęt."],
	["Arcade","rocket","Wybierz budżet i bij rekord punktów. Liczy się tylko zestaw, który za niego kupisz."]
]

func setup(game, _arg: int) -> void:
	top(game,2)
	u.modes.mode = ""
	for i in 3:
		var p = UI.panel(self,Rect2(28+521*i,182,505,560),UI.PAPER,18,5,5)
		var sky = UI.panel(p,Rect2(16,16,473,176),Color("#a9dfe9"),13,4,0)
		u.pic(sky,CARDS[i][1],Rect2(136,12,200,152))
		UI.label(u,p,CARDS[i][0],Rect2(20,198,465,62),47,UI.INK,"marker")
		UI.text_block(u,p,CARDS[i][2],Rect2(26,262,453,116),25,UI.INK,"center")
		if i<2:
			var record = "Rekord   %d / 7"%u.s.get("combo_best",0) if i==0 else "Rekord   %s m"%u.num(u.s.get("classic",{}).get("record",0))
			UI.label(u,p,record,Rect2(20,388,465,46),29,UI.TEAL)
			var b = UI.button(u,p,Rect2(84,450,337,78),u.modes.choose.bind(u,["series","classic"][i]),["Leć w serii","Złóż maszynę"][i],35,UI.BUY)
			b.name = "Mode%d"%i
			if i==0:b.set_meta("nav_start",true)
	for i in 3:
		var score = u.s.get("arcade"+str(i),{}).get("score",0)
		var b = UI.button(u,self,Rect2(1086+157*i,632,149,72),u.modes.choose.bind(u,"arcade",i),u.money(u.modes.BUDGETS[i]),29,UI.BUY)
		b.name = "Budget%d"%i
		UI.label(u,self,"%s pkt"%u.num(score),Rect2(1086+157*i,580,149,42),25,UI.TEAL)
	u.shell.hints([["move","tryb"],["accept","graj"],["sub","widok"],["back","warsztat"],["fly","leć w kampanii"]])
