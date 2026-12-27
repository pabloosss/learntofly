extends Control

## Jeden sklep: bonusy za PB po lewej, skrzynki po prawej. Cen w złotych nie
## pokazujemy, dopóki gra nie przyjmuje płatności.
const UI = preload("res://ui/FarmUI.gd")
const Art = preload("res://ui/TreasureArt.gd")
const Loot = preload("res://progression/Loot.gd")
const BonusArt = preload("res://ui/BonusArt.gd")
const Progression = preload("res://progression/Progression.gd")
var u
var chosen := 0
var tiles := []
var strip: Control
var season := false

func setup(game, arg: int) -> void:
	u = game
	chosen = clampi(arg,0,Progression.ITEMS.size()-1)
	UI.label(u,self,"Bonusy",Rect2(28,98,190,62),48,UI.HONEY,"marker","left")
	UI.label(u,self,"za PB z medali, trafień i rekordów w Arcade" if u.s.act==1 else "działają w lotach Aktu I",Rect2(212,106,560,50),26,UI.PAPER,"body","left")
	UI.label(u,self,"%s PB"%u.num(u.s.bp),Rect2(790,98,258,62),46,UI.BUY,"marker","right")
	for i in Progression.ITEMS.size():_tile(i)
	strip = Control.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip)
	_boxes()
	_paint()
	u.shell.hints([["move","towar"],["accept","kup"],["tabs","zakładki"],["back","warsztat"],["fly","leć"]])

func _full(i: int) -> bool:
	return u.s.perks[i]>=Progression.ITEMS[i][2].size()

func _tile(i: int) -> void:
	var item = Progression.ITEMS[i]
	var level = u.s.perks[i]
	var b = UI.button(u,self,Rect2(28+260*(i%4),166+192*floori(i/4.),240,174),_pick.bind(i),"",28)
	b.name = "Item%d"%i
	b.accessibility_name = item[0]
	b.set_meta("pick",_pick.bind(i))
	b.set_meta("accept",_buy.bind(i))
	if i==chosen:b.set_meta("nav_start",true)
	var art = BonusArt.icon(u,b,i,Rect2(60,8,120,82))
	if u.s.act==2:art.modulate = Color(.8,.78,.8,.75)
	UI.label(u,b,item[0],Rect2(8,90,224,38),27)
	if _full(i):
		UI.tick(b,Vector2(38,136),21)
		UI.label(u,b,"Pełny poziom" if i<8 else "Masz to",Rect2(62,126,152,36),24,UI.TEAL)
	else:UI.label(u,b,"%d PB"%item[2][level],Rect2(8,124,224,40),29,UI.TEAL if u.s.bp>=item[2][level] else UI.WARN,"marker")
	if item[2].size()>1:
		b.draw.connect(func():
			for k in item[2].size():
				b.draw_circle(Vector2(222,24+k*18),6.5,UI.INK,true,-1,true)
				b.draw_circle(Vector2(222,24+k*18),4,UI.GREEN if k<level else UI.TRACK,true,-1,true)
		)
	tiles.append(b)

func _pick(i: int) -> void:
	if chosen==i:return
	chosen = i
	_paint()

func _paint() -> void:
	for i in tiles.size():UI.select(tiles[i],false,Color("#ffe58b") if i==chosen else Color("#c9f3dd") if _full(i) else UI.PAPER)
	_detail()

func _buy(i: int) -> void:
	chosen = i
	if _full(i):
		_paint()
		return
	var missing = Progression.ITEMS[i][2][u.s.perks[i]]-u.s.bp
	if missing>0:u.note("Brakuje %d PB. Zdobędziesz je za medale i rekordy w Arcade."%missing)
	else:u.progress.buy(u,i)

func _effect(i: int, level: int) -> String:
	if i==0:return "Dzień %d na starcie"%(1-level)
	var percent = [0,5,-10,5,15,-10,-10.0/3.0,5][i]*level
	var value = ("%.1f"%percent).replace(".",",") if i==6 and level%3!=0 else str(roundi(percent))
	return Progression.ITEMS[i][4].capitalize()+"  "+("+" if percent>0 else "")+value+"%"

func _detail() -> void:
	for child in strip.get_children():
		strip.remove_child(child)
		child.queue_free()
	var i = chosen
	var item = Progression.ITEMS[i]
	var level = u.s.perks[i]
	var full = _full(i)
	var p = UI.panel(strip,Rect2(28,744,1020,96),UI.PAPER,16,5,4)
	UI.label(u,p,item[0],Rect2(18,6,300,46),33,UI.INK,"marker","left")
	if i<8:UI.label(u,p,_effect(i,level) if full else "Po zakupie:  "+_effect(i,level+1),Rect2(300,8,400,42),25,UI.TEAL,"body","right")
	UI.text_block(u,p,item[3],Rect2(18,50,690,40),21,UI.INK,"left")
	if not full:
		var cost = item[2][level]
		var can = u.s.bp>=cost
		var b = UI.button(u,p,Rect2(736,14,266,66),_buy.bind(i),"Kup za %d PB"%cost if can else "Brakuje %d PB"%(cost-u.s.bp),29,UI.BUY if can else UI.SAND)
		b.name = "Buy"
		return
	if i==8:_angle(p)
	elif i==10:
		var scenes = ["Jesień","Oaza","Biegun"]
		var count = 1+int(u.s.oasis_done)+int(u.s.finished or u.s.get("old_finished",false))
		for k in count:UI.button(u,p,Rect2(720+k*97,16,92,62),u.go.bind("archive",k),scenes[k],22,UI.HONEY).name = "Scene%d"%k
	else:
		UI.tick(p,Vector2(778,34),26)
		UI.label(u,p,"Pełny poziom" if i<8 else "Odblokowano",Rect2(806,14,196,66),28,UI.TEAL)

func _angle(p: Panel) -> void:
	var value = UI.label(u,p,"%+d°"%int(u.s.ramp_angle),Rect2(632,8,86,42),30,UI.TEAL,"marker")
	var slider = HSlider.new()
	slider.name = "Angle"
	slider.min_value = -10
	slider.max_value = 30
	slider.value = u.s.ramp_angle
	slider.position = Vector2(728,16)
	slider.size = Vector2(272,28)
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	p.add_child(slider)
	slider.value_changed.connect(func(v):
		u.s.ramp_angle = v
		value.text = "%+d°"%int(v)
		tiles[8].get_child(0).ramp = v
		tiles[8].get_child(0).queue_redraw()
	)
	slider.drag_ended.connect(func(changed):
		if changed:u.save_game()
	)
	slider.tree_exiting.connect(u.save_game)
	UI.button(u,p,Rect2(790,48,150,36),func():slider.value = 0.,"Przywróć 0°",20).name = "Zero"

func _boxes() -> void:
	season = Loot.season_active()
	UI.label(u,self,"Skrzynki",Rect2(1084,98,300,62),48,UI.HONEY,"marker","left")
	UI.button(u,self,Rect2(1386,104,188,50),u.go.bind("cargo"),"Moje  ×%d"%u.s.chests,26).name = "Mine"
	var tints = [Color("#ffc68a"),Color("#a9d8ff"),Color("#ffe36b")]
	for i in 3:
		var id = Loot.STANDARD[i]
		var b = UI.button(u,self,Rect2(1080,166+i*164,494,148),u.offer.bind(id),"",28)
		b.name = "Offer_"+id
		b.accessibility_name = Loot.info(id).name
		var mat = UI.panel(b,Rect2(5,5,172,138),tints[i],11,0,0)
		Art.icon(u,mat,id,Rect2(12,9,148,120))
		UI.label(u,b,Loot.TITLES[i],Rect2(192,6,290,46),36,UI.INK,"marker","left")
		var table = Loot.weights(id)
		UI.label(u,b,"Rzadki lub lepszy: %d%%"%roundi(100.-(table[0]+table[1])/100.),Rect2(192,47,290,34),23,UI.TEAL,"body","left")
		var plate = UI.panel(b,Rect2(192,86,284,46),UI.HONEY,11,3,0)
		UI.label(u,plate,"Szanse i nagrody",Rect2(0,-2,284,48),25)
	var p = UI.panel(self,Rect2(1080,660,494,78),UI.deep(u),15,4,4)
	if season:
		UI.label(u,p,"Zimowa poczta:  24 XII – 6 I",Rect2(18,0,290,76),23,UI.HONEY,"body","left")
		UI.button(u,p,Rect2(312,13,164,50),u.offer.bind(Loot.SEASON),"Zawartość",23,UI.BUY).name = "Season"
	else:UI.label(u,p,"Skrzynki dostajesz za cele, zadania i czas gry",Rect2(14,0,466,76),23,UI.HONEY)
