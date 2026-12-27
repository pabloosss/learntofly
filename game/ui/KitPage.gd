extends Control

## Wspólna góra i karty zakładki Ekwipunek.
const UI = preload("res://ui/FarmUI.gd")
const Loot = preload("res://progression/Loot.gd")
const Art = preload("res://ui/TreasureArt.gd")
const Guide = preload("res://ui/RelicGuide.gd")
const Costumes = preload("res://render/Costumes.gd")
var u

func top(game, current: int) -> void:
	u = game
	u.shell.subtabs([["Relikty",u.go.bind("locker",0)],["Skrzynki",u.go.bind("cargo"),u.s.chests],["Garderoba",u.go.bind("locker",1)],["Album",u.go.bind("locker",2)]],current)

func layer(root: Control = self) -> Control:
	var c = Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size = root.size
	root.add_child(c)
	return c

func wipe(root) -> void:
	for child in root.get_children():
		root.remove_child(child)
		child.queue_free()

func roll(root, box: Rect2) -> Control:
	# Przewijana półka. Rozmiar treści ustawia strona po ułożeniu kafelków.
	var list = ScrollContainer.new()
	list.position = box.position
	list.size = box.size
	list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(list)
	var shelf = Control.new()
	shelf.mouse_filter = Control.MOUSE_FILTER_PASS
	list.add_child(shelf)
	return shelf

# Kafelek przedmiotu. Kolor dolnego paska to rzadkość.
func tile(root, id: String, box: Rect2, state: Dictionary) -> Button:
	var item = Loot.info(id)
	var fill = Color("#ffe58b") if state.get("chosen",false) else Color("#c9f3dd") if state.get("worn",false) else UI.PAPER
	if state.get("missing",false) and not state.get("chosen",false):fill = Color("#cdb79a")
	var b = UI.button(u,root,box,state.pick,"",24,fill)
	b.name = "Item_"+id
	b.accessibility_name = item.name
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.set_meta("pick",state.pick)
	if state.has("accept"):b.set_meta("accept",state.accept)
	var line = Loot.COLORS[item.rank] if item.kind in ["relic","skin"] else UI.HONEY
	b.draw.connect(func():
		var strip = UI.plate(line,8,0,0)
		b.draw_style_box(strip,Rect2(5,box.size.y-14,box.size.x-10,9))
	)
	var h = box.size.y
	var sub: String = state.get("sub","")
	var art_h = h-(75. if sub else 52.)
	var art = Art.icon(u,b,id,Rect2(18,5,box.size.x-36,art_h))
	if state.get("missing",false):art.modulate = Color(.35,.25,.35,.55)
	UI.label(u,b,item.name,Rect2(5,art_h+3,box.size.x-10,31),23)
	if sub:UI.label(u,b,sub,Rect2(5,art_h+29,box.size.x-10,27),20,UI.TEAL)
	if state.get("count",0)>1:UI.label(u,b,"×%d"%state.count,Rect2(box.size.x-61,4,54,29),21,UI.INK,"body","right")
	if state.get("worn",false):UI.tick(b,Vector2(12,12),19)
	elif state.get("fresh",false):
		var flag = UI.panel(b,Rect2(7,7,56,27),UI.RED,8,0,0)
		UI.label(u,flag,"Nowy",Rect2(0,-2,56,28),18,UI.LIGHT)
	return b

# Prawa karta: obraz na tle w kolorze rzadkości, nazwa, działanie i jeden przycisk.
func card(root, id: String, box: Rect2) -> Panel:
	var item = Loot.info(id)
	var p = UI.panel(root,box,UI.PAPER,18,5,5)
	var tint: Color = Loot.COLORS[item.rank] if item.kind in ["relic","skin"] else UI.HONEY
	var mat = UI.panel(p,Rect2(16,16,box.size.x-32,196),tint.lerp(UI.PAPER,.5),13,4,0)
	mat.draw.connect(func():
		var c = mat.size*.5
		for j in 9:mat.draw_circle(c,96.-j*9,Color("#fffdf01c"),true,-1,true)
	)
	Art.icon(u,mat,id,Rect2(mat.size.x*.5-110,8,220,180))
	UI.label(u,p,item.name,Rect2(12,218,box.size.x-24,54),40,UI.INK,"marker")
	var rank = Loot.RARITY[item.rank] if item.kind in ["relic","skin"] and item.set_id>=0 else "Klasyczny kolor" if item.kind=="skin" else "Przedmiot specjalny"
	UI.label(u,p,rank,Rect2(12,268,box.size.x-24,32),24,tint.darkened(.42))
	return p

func action(p: Panel, word: String, callback: Callable, fill: Color = UI.BUY) -> Button:
	var b = UI.button(u,p,Rect2(26,p.size.y-96,p.size.x-52,70),callback,word,32,fill)
	b.name = "Equip"
	return b

func toggle(id: String) -> bool:
	var previous = u.s.duplicate(true)
	var error = Loot.toggle(u.s,id)
	if error:
		u.note(error)
		return false
	if not u._store_loot(previous):return false
	u.sound("buy")
	return true

# Obejrzenie nowego przedmiotu zdejmuje z niego znaczek.
func read(id: String) -> bool:
	if id not in u.s.closet.fresh:return true
	var previous = u.s.duplicate(true)
	Loot.seen(u.s,id)
	return u._store_loot(previous)
