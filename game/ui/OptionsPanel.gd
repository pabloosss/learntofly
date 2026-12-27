extends Control

## Opcje komputera są dostępne przed wybraniem zapisu i z warsztatu.
const UI = preload("res://ui/FarmUI.gd")
const FARM=preload("res://ui/farm/Field.svg")
const GREEN=Color("#166457")
const MUTED=Color("#76503a")
var screen_info:Label
var elapsed=1.0

func _draw():
	draw_texture_rect(FARM,Rect2(0,0,1600,900),false)
	draw_rect(Rect2(0,0,1600,900),Color("#31203f58"))

func setup(u,tab):
	if OS.has_feature("web"):tab=1
	UI.panel(self,Rect2(167,43,1266,813),Color("#a6502b"),31,8,10)
	UI.panel(self,Rect2(179,55,1242,786),Color("#eb9d4f"),21,3,0)
	UI.panel(self,Rect2(202,167,1196,573),UI.PAPER,19,6,6)
	UI.label(u,self,"Ustawienia",Rect2(224,51,328,108),76,UI.INK,"marker","left")
	if not OS.has_feature("web"):
		_option(u,Rect2(662,73,208,72),"Obraz",tab==0,u.go.bind("settings",0))
		_option(u,Rect2(881,73,200,72),"Gra",tab==1,u.go.bind("settings",1))
	UI.button(u,self,Rect2(1176,73,204,72),u.go.bind(u.settings_origin),"Wróć",40,UI.HONEY)
	if tab==0:_display(u)
	else:_game(u)
	set_process(tab==0)
	if u.settings_origin=="work":
		UI.button(u,self,Rect2(211,755,244,67),u._show_slots.bind(false),"Zapisy  ·  "+str(u.save_slot+1),32)
		UI.button(u,self,Rect2(470,755,250,67),u.go.bind("title"),"Menu główne",32)
	else:
		UI.button(u,self,Rect2(211,755,244,67),u._show_slots.bind(false),"Zapisy",32)
	UI.button(u,self,Rect2(1130,755,257,67),u.go.bind("help"),"Jak grać?",33)
	if not OS.has_feature("web"):
		UI.label(u,self,"F11   •   pełny ekran",Rect2(745,754,345,68),30,UI.INK,"body")

func _option(u,r,text,active,cb,px=34):
	UI.button(u,self,r,cb,text,px,GREEN if active else UI.LIGHT,UI.LIGHT if active else UI.INK)

func _change_video(u,key,value):
	u.video.change(u,key,value)
	u.go("settings",0)

func _tag(u,y,title):
	UI.label(u,self,title,Rect2(251,y,328,68),37,UI.INK,"body","left")

func _display(u):
	var o=u.video
	var meter=UI.panel(self,Rect2(241,195,1117,68),Color("#d2ebdf"),12,3,0)
	screen_info=UI.label(u,meter,"",Rect2(15,-1,1087,68),32,GREEN)
	_monitor(u)
	_tag(u,283,"Rozdzielczość")
	for i in 3:
		var value=[0,1080,2160][i]
		var title=["Auto","Full HD  1920 × 1080","4K  3840 × 2160"][i]
		var x=[601,755,1077][i]
		_option(u,Rect2(x,283,[142,310,280][i],68),title,o.resolution==value,_change_video.bind(u,"resolution",value),30)
	_tag(u,374,"Tryb ekranu")
	_tag(u,465,"Synchronizacja pionowa")
	for i in 2:
		var x=601+i*383
		_option(u,Rect2(x,374,371,68),["Pełny ekran","Okno"][i],o.fullscreen==(i==0),_change_video.bind(u,"fullscreen",i==0))
		_option(u,Rect2(x,465,371,68),["Włączona","Wyłączona"][i],o.sync==(i==0),_change_video.bind(u,"sync",i==0))
	_tag(u,556,"Limit FPS")
	for i in o.CAPS.size():
		var cap=o.CAPS[i]
		var title=str(cap) if cap else ("Auto" if o.sync else "Brak")
		_option(u,Rect2(600+76*i,556,71,68),title,o.fps==cap,_change_video.bind(u,"fps",cap),29)
	var info="Auto z synchronizacją dopasowuje liczbę klatek do odświeżania monitora."
	if o.fps>0:info="Limit %d FPS. Odświeżanie monitora zmienisz w ustawieniach ekranu systemu."%o.fps
	elif not o.sync:info="Bez limitu FPS gra może mocniej obciążać komputer."
	if o.resolution==2160 and DisplayServer.screen_get_size(u.get_window().current_screen).x<3840:
		info="Gra rysuje w 4K i zmniejsza obraz do rozmiaru ekranu. Aby zwiększyć FPS, wybierz Full HD."
	UI.label(u,self,info,Rect2(249,640,1102,82),28,MUTED)

func _monitor(u):
	var w=u.get_window()
	var res=DisplayServer.screen_get_size(w.current_screen)
	var hz=u.video.refresh(w)
	var monitor="Ekran   %d × %d"%[res.x,res.y] if res.x>0 else "Brak odczytu monitora"
	if hz>0:monitor+="  ·  %d Hz"%hz
	var render=w.content_scale_size if u.video.resolution else Vector2i(w.get_visible_rect().size*w.get_stretch_transform().get_scale())
	screen_info.text="%s      /      Gra   %d × %d  ·  %d FPS"%[monitor,render.x,render.y,Engine.get_frames_per_second()]

func _process(dt):
	elapsed+=dt
	if elapsed>=1.0:
		elapsed=0.0
		_monitor(get_parent())

func _game(u):
	var rows=[["audio","Efekty dźwiękowe"],["motion","Dodatkowe animacje kurczaka i menu"]]
	if u.settings_origin=="work":rows.append_array([["skip","Pomijaj plan w grze solo"],["assist","Pomoc w obniżaniu lotu przed celem"]])
	for i in rows.size():
		var key=rows[i][0]
		var y=207+i*96
		UI.label(u,self,rows[i][1],Rect2(262,y,780,76),38,UI.INK,"body","left")
		_option(u,Rect2(1060,y,276,71),"Tak" if u.s[key] else "Nie",u.s[key],u._toggle.bind(key))
	if u.settings_origin=="work":
		UI.label(u,self,"Postęp zapisuje się po każdym locie i zakupie.",Rect2(262,606,707,80),30,MUTED,"body","left")
		UI.button(u,self,Rect2(990,608,346,75),u.go.bind("reset"),"Wyzeruj zapis %d"%(u.save_slot+1),33,Color("#ffc8a5"))
	else:
		UI.label(u,self,"Sterowanie",Rect2(263,434,504,79),54,UI.SKY,"hand","left")
		for i in 3:
			var row=[["A / D","Obrót w locie"],["Spacja","Dopalacz"],["S","Wyrównaj lot"]][i]
			var x=261+i*372
			var key=UI.panel(self,Rect2(x,545,133,66),UI.HONEY,12,4,4)
			UI.label(u,key,row[0],Rect2(0,-2,133,66),29)
			UI.label(u,self,row[1],Rect2(x+144,544,189,66),29,UI.INK,"body","left")
