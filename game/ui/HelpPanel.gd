extends Control

## Sterowanie lotem i menu na jednej stronie, także dla pada.
const UI = preload("res://ui/FarmUI.gd")
const Shell = preload("res://ui/Shell.gd")
var u

func setup(game, _arg: int) -> void:
	u = game
	Shell.scenery(u,self)
	UI.label(u,self,"Jak grać?",Rect2(250,30,1100,96),72,UI.HONEY,"marker")
	UI.button(u,self,Rect2(28,40,196,64),u.router.act.bind(u,"back"),"‹  Wróć",30).name = "Back"
	var goal = UI.panel(self,Rect2(60,138,1480,74),UI.PAPER,16,5,5)
	UI.label(u,goal,"Rozbij po kolei siedem przeszkód i doleć do oazy. Zarobione pieniądze wydajesz w warsztacie na lepsze części.",Rect2(20,0,1440,72),27,UI.TEAL)
	var c = u.controls
	_table(Rect2(60,232,730,606),"W locie",[
		[c.key_caption(0)+" / "+c.key_caption(1),"gałka","Dziób w górę i w dół. Przytrzymaj, żeby zrobić obrót."],
		[c.key_caption(2),"B","Wyrównaj lot"],
		[c.key_caption(3),"A","Dopalacz. Fajerwerki odpalasz pojedynczo."],
		[c.key_caption(4),"X","Wybicie na końcu rampy, gdy zaświeci się zielone pole"],
		["Mysz","","Lewy przycisk wskazuje kierunek, prawy wyrównuje"],
		["Esc","Start","Pauza"],
		["F","","Paliwo dla partnera w LAN"]])
	_table(Rect2(810,232,730,606),"W menu",[
		["1–5","LB RB","Zakładki na górnym pasku"],
		["Q E","LT RT","Podzakładki"],
		["Strzałki","krzyżak","Wybór pola. Działają też W A S D."],
		["Enter","A","Kup, załóż, potwierdź"],
		["R","X","Druga czynność, na przykład otwórz wszystkie"],
		["Spacja","Y","Start. Po locie leci jeszcze raz."],
		["Tab  Esc","View  B","Ekipa i powrót"]])

func _table(box: Rect2, title: String, rows: Array) -> void:
	var p = UI.panel(self,box,UI.PAPER,18,5,6)
	var head = UI.panel(p,Rect2(5,5,box.size.x-10,62),UI.ORANGE,13,0,0)
	UI.label(u,head,title,Rect2(22,0,300,62),38,UI.INK,"marker","left")
	UI.label(u,p,"Klawiatura",Rect2(18,72,130,30),19,UI.GREY)
	UI.label(u,p,"Pad",Rect2(156,72,110,30),19,UI.GREY)
	for i in rows.size():
		var row = UI.panel(p,Rect2(14,104+i*70,box.size.x-28,64),UI.SAND if i%2==0 else Color("#f9e8c6"),11,0,0)
		row.draw.connect(func():
			for k in 2:
				if rows[i][k]=="":continue
				var font = u.fonts.body
				var w = maxf(32,font.get_string_size(tr(rows[i][k]),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+17.6)
				UI.keycap(row,font,Vector2([70,196][k]-w*.5,16),tr(rows[i][k]),UI.INK,32.)
		)
		UI.text_block(u,row,rows[i][2],Rect2(262,4,box.size.x-306,56),23,UI.INK,"left").vertical_alignment = VERTICAL_ALIGNMENT_CENTER
