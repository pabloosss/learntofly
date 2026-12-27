extends Control

## Wspólne karty drzewka i strony modelu. Kremowa karta jest dostępna, miętowa
## należy do gracza, szara czeka na badania, a żółta to obecny wybór.
const Cards = preload("res://ui/ResearchCards.gd")
const UI = preload("res://ui/FarmUI.gd")
const TAB = ["Pojazdy","Skrzydła","Dopalacze","Gadżety"]
const ICON = ["car","glider","rocket","crate"]
const ROMAN = ["","I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII","XIV","XV","XVI","XVII"]
const OWNED = Color("#c5f3dc")
const SHUT = Color("#a9bfc6")
const PICK = Color("#ffe58b")
const COPPER = Color("#8a4700")
const SLATE = Color("#3e5560")
const ROUTE = Color("#7ba6b5")
const FOOT = Rect2(28,757,1158,85)
var u
var slot: int
var parts: Array
var data: Array = []

func title_of(item: Dictionary) -> String:
	match item.id:
		"none_boost":return "Mocowanie napędu"
		"none_load":return "Zaczep ładunku"
	return u.workshop._name(u,item)

func lab_name(i: int) -> String:
	return title_of(parts[i])

func required_path(source: int, required: int) -> String:
	var titles = PackedStringArray()
	var branch = data[source]
	var n = required
	while n>=0:
		titles.append(branch.nodes[n].name)
		n = branch.nodes[n].prev
	titles.reverse()
	return "  →  ".join(titles)

func layer(root, box: Rect2) -> Control:
	var p = Control.new()
	p.position = box.position
	p.size = box.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	return p

func line(p, value: String, r: Rect2, px: int, color=UI.INK, align="left", face="body") -> Label:
	return UI.label(u,p,value,r,px,color,face,align)

static func wire(c, points: Array, ink: Color, w := 5.) -> void:
	var path = PackedVector2Array(points)
	c.draw_polyline(path,UI.INK,w+5,true)
	c.draw_polyline(path,ink,w,true)

static func lock(c, p: Vector2, col: Color) -> void:
	c.draw_arc(p+Vector2(0,-2),5.5,PI,TAU,12,col,2.4,true)
	c.draw_rect(Rect2(p-Vector2(8,3),Vector2(16,12)),col)
	c.draw_circle(p+Vector2(0,2),1.9,UI.PAPER)

func picture(parent, item, box: Rect2):
	if item.art=="none":return u.pic(parent,ICON[slot],box)
	return u.gear_pic(parent,item,box)

func setup_cards(game, category: int) -> void:
	u = game
	slot = clampi(category,0,3)
	parts = u.kit[slot]
	for i in parts.size():data.append(Cards.page(u.s,slot,i))
	u.study_index = clampi(u.study_index,0,parts.size()-1)
	u.shell.subtabs(range(4).map(func(i):return [TAB[i],u.open_tree.bind(i,u.s.gear[i])]),slot)

static func paint(b: Button, state: String, chosen: bool) -> void:
	var fill = PICK if chosen else OWNED if state=="owned" else SHUT if state=="blocked" else UI.PAPER
	for key in ["normal","hover","pressed"]:
		b.add_theme_stylebox_override(key,UI.plate(fill.lightened(.1) if key=="hover" else fill,13,6 if chosen else 4,4,Color("#c98500") if chosen else UI.INK))

func card(root, box: Rect2, state: String, action: Callable) -> Button:
	var b = UI.button(u,root,box,action,"",30,Color.TRANSPARENT)
	paint(b,state,false)
	if state=="blocked":
		b.draw.connect(func():lock(b,Vector2(b.size.x-19,20),SLATE))
	return b

func status(part, owned: String) -> Array:
	match part.state:
		"owned":return [owned,UI.TEAL]
		"buy":return [u.money(part.price),COPPER]
	return [u.num(part.cost)+" PN",Color("#176a8e") if part.state=="research" else SLATE]

# Jedna czynność dla modelu (n = -1) lub modułu. Drzewko i strona modelu mają ten
# sam przycisk, więc Enter zawsze bada, kupuje albo zakłada wybraną rzecz.
func offer(index: int, n: int, on_tree: bool) -> Dictionary:
	var d = data[index]
	var part = d.part if n<0 else d.nodes[n]
	var out = {"caption":"","action":u.study_action.bind(slot,index,n),"tint":UI.BUY,"hint":"","detail":"","warn":false,"state":part.state}
	var source = d.parent if n<0 and d.parent>=0 else index
	var pn = part.pn if n<0 else d.pn
	match part.state:
		"blocked":
			out.tint = UI.PAPER
			if n<0:
				out.caption = "Pokaż, czego brakuje"
				out.hint = "Wymaga: "+lab_name(source)
				out.detail = required_path(source,d.required)
				out.action = u.open_research.bind(slot,source,d.required)
			elif not d.owned:
				out.caption = "Pokaż model"
				out.hint = "Najpierw kup tę konstrukcję"
				out.detail = lab_name(index)
				out.action = u.open_research.bind(slot,index,-1)
			else:
				out.caption = "Pokaż poprzedni"
				out.hint = "Najpierw zbadaj poprzedni moduł"
				out.detail = d.nodes[part.prev].name
				out.action = u.open_research.bind(slot,index,part.prev)
		"owned":
			if n<0 and u.s.gear[slot]!=index:
				out.caption = "Załóż"
				out.hint = "Masz już ten model"
				out.detail = "Założony zdobywa własne PN w locie."
			elif on_tree:
				out.caption = "Modyfikacje"
				out.tint = UI.HONEY
				out.hint = "Założone"
				out.detail = "Własne PN   "+u.num(d.pn)
				out.action = u.open_research.bind(slot,index,-2)
			else:
				out.caption = "Założone" if n<0 else "Zamontowano"
				out.hint = "Premie działają w każdym locie"
				out.detail = "Własne PN   "+u.num(d.pn)
				out.action = Callable()
		"buy":
			out.caption = ("Kup " if n<0 else "Zamontuj ")+u.money(part.price)
			out.hint = "Badanie ukończone"
			out.detail = "Po zakupie zostanie "+u.money(maxi(0,u.s.cash-part.price))
			if u.s.cash<part.price:
				out.detail = "Brakuje "+u.money(part.price-u.s.cash)
				out.warn = true
		"research":
			out.caption = "Zbadaj %s PN"%u.num(part.cost)
			out.hint = "%s PN z części  +  %s wolnych"%[u.num(mini(pn,part.cost)),u.num(maxi(0,part.cost-pn))]
			out.detail = "Potem kup za "+u.money(part.price)
			if pn+d.free<part.cost:
				out.hint = "Brakuje "+u.num(part.cost-pn-d.free)+" PN"
				out.detail = "Lataj z częścią: "+lab_name(source)
				out.warn = true
				if u.s.gear[slot]!=source:
					out.caption = "Pokaż: "+lab_name(source)
					out.tint = UI.PAPER
					out.action = u.open_tree.bind(slot,source)
	if out.warn and out.tint==UI.BUY:out.tint = UI.TRACK
	return out

func footer(root, index: int, n: int, title: String, effect: String, on_tree: bool, second := {}) -> void:
	var p = UI.panel(root,FOOT,UI.PAPER,16,5,5)
	var x = 18.
	if on_tree:
		picture(p,parts[index],Rect2(12,7,112,70))
		x = 134.
	line(p,title,Rect2(x,2,372,45),35,UI.INK,"left","marker")
	line(p,effect,Rect2(x,43,372,35),24,UI.TEAL)
	var o = offer(index,n,on_tree)
	var width = 1158.
	var main = 270.
	var left = x+382
	var room = width-main-left-26-(178 if not second.is_empty() else 0)
	line(p,o.hint,Rect2(left,5,room,38),24,UI.WARN if o.warn and o.hint.begins_with("Brakuje") else UI.INK)
	line(p,o.detail,Rect2(left,42,room,34),22,UI.WARN if o.detail.begins_with("Brakuje") else UI.GREY)
	if not second.is_empty():
		var b = UI.button(u,p,Rect2(width-main-190,14,168,55),second.action,second.caption,25,UI.LIGHT)
		b.name = "Second"
		b.set_meta("nav_skip",true)
	if o.action.is_valid():
		var b = UI.button(u,p,Rect2(width-main-14,12,main,58),o.action,o.caption,30,o.tint)
		b.name = "Main"
		b.set_meta("nav_skip",true)
	else:
		line(p,o.caption,Rect2(width-main-14,12,main,58),30,UI.TEAL,"center")
