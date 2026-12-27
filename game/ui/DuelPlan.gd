extends Control

## Zmiana pilota w pojedynku. Kampania startuje bez tego ekranu.
const UI = preload("res://ui/FarmUI.gd")
const Shell = preload("res://ui/Shell.gd")
var u

func setup(game, _arg: int) -> void:
	u = game
	Shell.scenery(u,self)
	UI.button(u,self,Rect2(28,44,196,64),u.router.act.bind(u,"back"),"‹  Wróć",30).name = "Back"
	UI.label(u,self,"Leci gracz %d"%maxi(1,u.duo),Rect2(250,36,1100,110),86,UI.HONEY,"marker")
	for i in 2:
		var now = i==maxi(1,u.duo)-1
		var p = UI.panel(self,Rect2(150+i*670,176,630,330),UI.PAPER if now else UI.SAND,20,6,7)
		var head = UI.panel(p,Rect2(6,6,618,66),UI.HONEY if now else UI.ORANGE,14,0,0)
		UI.label(u,head,"Gracz %d"%(i+1),Rect2(20,0,578,66),40,UI.INK,"marker")
		u.pic(p,["photo","running"][i],Rect2(24,94,280,210))
		var value = "%s m"%u.num(u.first.distance) if i==0 and not u.first.is_empty() else "Twoja kolej!" if now else "Czeka"
		UI.label(u,p,value,Rect2(310,130,300,80),50 if i==0 and not now else 42,UI.TEAL,"marker")
		if i==0 and not now:UI.label(u,p,"tyle trzeba pobić",Rect2(310,210,300,42),25,UI.GREY)
	var gear = UI.panel(self,Rect2(150,532,1300,176),UI.deep(u),18,5,5)
	UI.label(u,gear,"Ten sam sprzęt dla obu",Rect2(24,10,700,44),29,UI.HONEY,"marker","left")
	UI.label(u,gear,"Wygrywa dłuższy dystans",Rect2(760,10,516,44),25,UI.PAPER,"body","right")
	for i in 4:
		var item = u.gear(i)
		var box = UI.panel(gear,Rect2(20+i*318,62,306,96),UI.PAPER,13,3,0)
		u.gear_pic(box,item,Rect2(10,10,92,74))
		UI.label(u,box,item.name,Rect2(110,0,186,94),24,UI.INK,"body","left")
	Shell.arrow(u,self,"LECIMY!","Gracz %d"%maxi(1,u.duo),u.go.bind("flight")).set_meta("nav_start",true)
