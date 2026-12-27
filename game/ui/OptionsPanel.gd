extends Control

## Opcje komputera są dostępne przed wybraniem zapisu i z warsztatu.
const UI = preload("res://ui/FarmUI.gd")
const Shell=preload("res://ui/Shell.gd")
const GREEN=Color("#166457")
const MUTED=Color("#76503a")
const TABS=["Obraz","Gra","Dźwięk","Sterowanie","Język"]
var section:=0
var screen_info:Label
var elapsed=1.0
var window:Panel

func setup(u,tab):
	if OS.has_feature("web") and tab==0:tab=1
	section=tab
	Shell.scenery(u,self)
	UI.panel(self,Rect2(167,30,1266,730),UI.PAPER,22,6,8)
	var head=UI.panel(self,Rect2(173,36,1254,96),UI.ORANGE,16,0,0)
	UI.label(u,head,"Ustawienia",Rect2(24,0,250,96),50,UI.INK,"marker","left")
	for i in 5:
		if i==0 and OS.has_feature("web"):continue
		_option(u,Rect2(462+i*161,50,151,68),TABS[i],tab==i,u.go.bind("settings",i),28).name="Tab%d"%i
	var close=UI.button(u,self,Rect2(1290,50,118,68),u.router.act.bind(u,"back"),"Wróć",29)
	close.name="Back"
	match tab:
		0:_display(u)
		1:_game(u)
		2:_audio(u)
		3:_bindings(u)
		4:_language(u)
	set_process(tab==0)
	var row=[["Zapisy",u._show_slots.bind(false)],["Jak grać?",u.go.bind("help")]]
	if u.settings_origin[0]!="title":row.append(["Menu główne",u.go.bind("title")])
	if not OS.has_feature("web"):row.append(["Wyjście z gry",u._quit_game])
	var w=(1266.-18*(row.size()-1))/row.size()
	for i in row.size():UI.button(u,self,Rect2(167+i*(w+18),782,w,70),row[i][1],row[i][0],30).name="Row%d"%i

func sub_step(n:int):
	var first=1 if OS.has_feature("web") else 0
	get_parent().go("settings",wrapi(section+n,first,5))

func _option(u,r,text,active,cb,px=34):
	return UI.button(u,self,r,cb,text,px,UI.HONEY if active else UI.SAND)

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
	for i in 4:
		var value=[0,1080,1440,2160][i]
		var title=["Auto","Full HD  1080p","QHD  1440p","4K  2160p"][i]
		_option(u,Rect2(603+190*i,283,181,68),title,o.resolution==value,_change_video.bind(u,"resolution",value),30)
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
	_tag(u,646,"Wygładzanie menu")
	for i in 2:
		_option(u,Rect2(601+i*383,646,371,64),["Włączona","Wyłączona"][i],o.smooth==(i==0),_change_video.bind(u,"smooth",i==0))

func _monitor(u):
	var w=u.get_window()
	var res=DisplayServer.screen_get_size(w.current_screen)
	var hz=u.video.refresh(w)
	var monitor="Ekran   %d × %d"%[res.x,res.y] if res.x>0 else "Brak odczytu monitora"
	if hz>0:monitor+="  ·  %d Hz"%hz
	var render=w.content_scale_size if u.video.resolution else Vector2i(w.get_visible_rect().size*w.get_stretch_transform().get_scale())
	if u.video.language=="en":monitor=monitor.replace("Ekran","Display").replace("Brak odczytu monitora","Display unavailable")
	screen_info.text="%s      /      Gra   %d × %d  ·  %d FPS"%[monitor,render.x,render.y,Engine.get_frames_per_second()]
	if u.video.language=="en":screen_info.text=screen_info.text.replace("Gra","Game")

func _process(dt):
	elapsed+=dt
	if elapsed>=1.0:
		elapsed=0.0
		_monitor(get_parent())

func _game(u):
	var rows=[["audio","Efekty dźwiękowe",""],["motion","Animacje postaci, pojazdów i menu",""]]
	var in_game=u.settings_origin[0]!="title"
	if in_game:rows.append(["assist","Pomoc przy celu","Łagodnie obniża lot, gdy miniesz właściwą wysokość."])
	for i in rows.size():
		var key=rows[i][0]
		var y=176+i*96
		var band=UI.panel(self,Rect2(202,y,1196,84),UI.SAND if i%2==0 else Color("#f9e8c6"),13,0,0)
		var lone=rows[i][2]==""
		UI.label(u,band,rows[i][1],Rect2(24,0 if lone else 4,840,84 if lone else 46),32,UI.INK,"body","left")
		if not lone:UI.label(u,band,rows[i][2],Rect2(24,45,840,32),22,GREEN,"body","left")
		var b=UI.button(u,band,Rect2(960,9,216,64),u._toggle.bind(key),"Włączone" if u.s[key] else "Wyłączone",28,UI.BUY if u.s[key] else UI.PAPER)
		b.name="Set_"+key
	if in_game:
		UI.label(u,self,"Zapis %d. Postęp zapisuje się po każdym locie i zakupie."%(u.save_slot+1),Rect2(226,646,720,70),26,MUTED,"body","left")
		UI.button(u,self,Rect2(1058,646,340,72),_ask_reset.bind(u),"Zacznij od zera",28,Color("#ffc8a5")).name="Reset"

func _ask_reset(u):
	if is_instance_valid(window):return
	window=UI.modal(self,_close)
	var p=UI.panel(window,Rect2(410,228,780,424),UI.PAPER,22,6,7)
	var bar=UI.panel(p,Rect2(6,6,768,78),UI.ORANGE,15,0,0)
	UI.label(u,bar,"Wyzerować zapis %d?"%(u.save_slot+1),Rect2(20,0,728,78),46,UI.INK,"marker")
	UI.text_block(u,p,"Stracisz pieniądze, części, relikty, medale i oba akty z tego zapisu. Tej operacji nie można cofnąć.",Rect2(50,112,680,130),29,UI.WARN,"center")
	var no=UI.button(u,p,Rect2(50,300,320,78),_close,"Zostaw",34)
	no.name="Cancel"
	no.set_meta("nav_start",true)
	UI.button(u,p,Rect2(410,300,320,78),u._reset,"Wyzeruj",34,Color("#ff9769")).name="Confirm"

func _close():
	if is_instance_valid(window):window.queue_free()
	window=null

func _language(u):
	UI.label(u,self,"Język menu",Rect2(240,238,1120,85),55,GREEN,"marker")
	for i in 2:
		var locale=["pl","en"][i]
		_option(u,Rect2(430+380*i,355,360,93),["Polski","English"][i],u.video.language==locale,_locale.bind(u,locale),42)
	UI.label(u,self,"Wersja angielska obejmuje ustawienia i nawigację. Opisy i fabuła pozostają po polsku.",Rect2(248,493,1104,94),29,MUTED)

func _locale(u,code):
	u.video.language=code
	TranslationServer.set_locale(code)
	u.video.save(u)
	u.go("settings",4)

func _audio(u):
	var mute=not u.s.get("audio",true)
	var buses=["Master","Effects","Flight","Music"]
	for i in buses.size():
		var bus=buses[i]
		var y=206+105*i
		_tag(u,y,["Głośność ogólna","Efekty dźwiękowe","Lot i silnik","Muzyka"][i])
		var slider=HSlider.new()
		slider.position=Vector2(614,y+10)
		slider.size=Vector2(574,48)
		slider.value=u.video.levels[bus]
		var rail=UI.plate(UI.TRACK,9,3,0)
		rail.content_margin_top=10
		rail.content_margin_bottom=10
		slider.add_theme_stylebox_override("slider",rail)
		for key in ["grabber_area","grabber_area_highlight"]:
			slider.add_theme_stylebox_override(key,UI.plate(UI.HONEY if i==3 else Color("#44c6a6"),9,3,0))
		add_child(slider)
		var meter=UI.panel(self,Rect2(1214,y,135,68),GREEN,12,3,3)
		var value=UI.label(u,meter,str(int(slider.value))+"%",Rect2(0,0,135,68),31,UI.LIGHT)
		slider.value_changed.connect(func(v):
			u.video.volume(bus,roundi(v))
			value.text=str(roundi(v))+"%"
			u.video.save(u)
		)
		slider.drag_ended.connect(func(changed):
			if changed and i<2:u.sound("click")
		)
	UI.label(u,self,"Ścieżka muzyczna nie jest jeszcze dostępna.",Rect2(248,610,1104,49),27,MUTED)
	if mute:UI.label(u,self,"Efekty są wyłączone w zakładce Gra.",Rect2(248,665,1104,42),27,UI.RED)

var pending=-1
var hint:Label
var keycaps=[]

func _bindings(u):
	var names=["Dziób w górę","Dziób w dół","Wyrównanie","Dopalacz","Wybicie z rampy"]
	for i in names.size():
		var y=207+i*89
		_tag(u,y,names[i])
		var b=UI.button(u,self,Rect2(610,y,257,66),_listen.bind(i),"",30,UI.HONEY)
		keycaps.append(UI.label(u,b,u.controls.key_caption(i),Rect2(0,0,257,66),31))
	var memo=UI.panel(self,Rect2(903,207,436,294),Color("#d2ebdf"),18,4,4)
	hint=UI.label(u,memo,"",Rect2(15,9,406,71),30,GREEN)
	UI.label(u,memo,"A – Z   •   0 – 9   •   "+tr("Spacja"),Rect2(18,76,400,62),31)
	UI.label(u,memo,"Działają też strzałki i W.",Rect2(16,144,404,58),29,GREEN)
	UI.label(u,memo,"Pad: gałka, A, B, X, Start",Rect2(16,203,404,69),25,MUTED)
	UI.button(u,self,Rect2(919,559,400,77),_restore.bind(u),"Domyślne",37)
	UI.label(u,self,"Lewy przycisk myszy ustawia kierunek, prawy wyrównuje.",Rect2(247,651,1108,69),29,MUTED)
	hint.text="Kliknij klawisz, aby go zmienić. Esc anuluje."
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size",24)

func _restore(u):
	u.controls.restore(u.controls.DEFAULTS)
	u.video.save(u)
	u.go("settings",3)

func _listen(i):
	for n in keycaps.size():
		keycaps[n].text=get_parent().controls.key_caption(n) if n!=i else "…"
	pending=i
	hint.text="Naciśnij klawisz"

func _input(e):
	if pending<0 or not e is InputEventKey or not e.pressed or e.echo:return
	get_viewport().set_input_as_handled()
	var u=get_parent()
	if e.keycode!=KEY_ESCAPE:
		var used=u.controls.keys.find(e.keycode)
		if not u.controls.allowed(e.keycode) or (used!=-1 and used!=pending):
			hint.text="Klawisz zajęty lub zastrzeżony."
			return
		u.controls.keys[pending]=e.keycode
		u.video.save(u)
	u.go("settings",3)
