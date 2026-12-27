extends Control

## Zestaw za budżet w trybie klasycznym i Arcade. Zmiana części zwraca pełną cenę.
const UI = preload("res://ui/FarmUI.gd")
const Equipment = preload("res://progression/Equipment.gd")
const Shell = preload("res://ui/Shell.gd")
const ROWS = ["Pojazd","Skrzydła","Dopalacz","Gadżet","Rozbieg","Rampa","Paliwo"]
var u

func setup(game, _arg: int) -> void:
	u = game
	var state = u.modes.sheet(u.s)
	var classic = u.modes.mode=="classic"
	var free = state.budget-Equipment.total_cost(state)
	var p = UI.panel(self,Rect2(28,106,1138,732),UI.PAPER,18,5,5)
	for i in 7:_row(p,state,i,free)
	var side = UI.panel(self,Rect2(1184,106,391,634),UI.PAPER,18,5,5)
	UI.label(u,side,"Klasyczny" if classic else "Arcade",Rect2(20,10,351,62),46,UI.INK,"marker")
	UI.label(u,side,"Dzień %d"%state.day if classic else "Budżet  "+u.money(state.budget),Rect2(20,70,351,42),28,UI.TEAL)
	UI.panel(side,Rect2(20,126,351,130),UI.SAND,14,0,0)
	UI.label(u,side,"Zostało",Rect2(20,132,351,40),26,UI.GREY)
	UI.label(u,side,u.money(free),Rect2(20,170,351,74),54,UI.TEAL,"marker")
	UI.text_block(u,side,"Doleć do 6 000 m. Zarobki z lotów powiększają budżet." if classic else "Rekord  %s pkt\nLiczą się dystans, wysokość, czas i prędkość."%u.num(state.score),Rect2(26,278,339,130),26,UI.INK,"center")
	UI.text_block(u,side,"Zmiana części zwraca jej pełną cenę.",Rect2(26,410,339,68),24,UI.GREY,"center")
	UI.button(u,side,Rect2(26,484,339,58),u.modes.reset_parts.bind(u),"Zdejmij wszystko",28,UI.LIGHT).name = "Reset"
	UI.button(u,side,Rect2(26,556,339,58),u.go.bind("modes"),"Tryby lotu",28,UI.LIGHT).name = "Modes"
	Shell.arrow(u,self,"LECIMY!","Cel  ·  6 000 m" if classic else "Po punkty",u.go.bind("flight"))
	u.shell.hints([["move","część"],["accept","zmień"],["back","tryby"],["fly","leć"]])

func _row(p, state, i: int, free: int) -> void:
	var y = 12+i*102
	var setting = i>=4
	var n = state.levels[i-4] if setting else state.gear[i]
	var next = Equipment.step_index(i,n,1,u.progress.omega(u.s))
	var cost = 0
	if i%2==0:UI.panel(p,Rect2(12,y,1114,98),UI.SAND,13,0,0)
	UI.label(u,p,ROWS[i],Rect2(26,y+4,140,90),28,UI.TEAL,"body","left")
	if n>0:
		var less = UI.button(u,p,Rect2(172,y+20,62,56),u.modes.change_part.bind(u,i,-1),"−",36,UI.LIGHT)
		less.name = "Less%d"%i
		less.accessibility_name = "Tańsza część"
	if setting:
		var last = Equipment.max_level(i-4)
		cost = Equipment.cost_at_level(i-4,n)
		UI.meter(p,Rect2(260,y+36,380,26),float(n)/last)
		UI.label(u,p,"%d / %d"%[n,last],Rect2(656,y+20,130,58),28,UI.INK)
	else:
		var item = u.kit[i][n]
		cost = item.price
		u.gear_pic(p,item,Rect2(250,y+8,122,82))
		UI.label(u,p,item.name,Rect2(384,y+9,400,44),30,UI.INK,"body","left")
		UI.label(u,p,item.info,Rect2(384,y+50,400,36),23,UI.TEAL,"body","left")
	UI.label(u,p,u.money(cost),Rect2(790,y+20,130,58),27,UI.INK,"body","right")
	if next!=n:
		var diff = Equipment.next_price(state,i-4) if setting else u.kit[i][next].price-cost
		var more = UI.button(u,p,Rect2(938,y+20,176,58),u.modes.change_part.bind(u,i,1),"+  "+u.money(diff),27,UI.BUY if free>=diff else UI.TRACK)
		more.name = "More%d"%i
