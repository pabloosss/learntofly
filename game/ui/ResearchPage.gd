extends "res://ui/Page.gd"

## Plan jednej konstrukcji. Numery modułów są takie same jak w modelu badań.
const TABS = ["Pojazdy", "Skrzydła", "Dopalacze", "Gadżety"]
const ICONS = ["car", "glider", "rocket", "crate"]
const BODY = Rect2(21, 182, 270, 229)
const MODULE_SIZE = Vector2(247, 126)
const NEXT = Rect2(971, 145, 237, 126)
const ROMAN = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV"]
const GOLD = "#955619"

# Po badaniu zachowaj zaznaczenie, żeby od razu można było kupić moduł.
var resume := -1
var source := Vector2i(-1, -1)

func _tier(level: int) -> String:
	return "Tier " + (ROMAN[level] if level > 0 and level < ROMAN.size() else str(level))

func _name(item: Dictionary) -> String:
	match item.id:
		"none_boost": return "Mocowanie napędu"
		"none_load": return "Zaczep ładunku"
	return item.name

func _line(u, p, value: String, box: Rect2, px: int, color = INK, face = "body", align = "center") -> void:
	var size = fit_size(u.fonts[face], value, px, box.size.x - 3, 14)
	var label: Label = u.txt(p, value, box, size, face, color, align)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF

func _module(i: int) -> Rect2:
	return Rect2(Vector2(343 if i % 2 == 0 else 656, 145 if i < 2 else 336), MODULE_SIZE)

func _arrow(c, a: Vector2, b: Vector2, ready: bool) -> void:
	var ink = Color("#237f69" if ready else "#58788c")
	var elbow = (a.x + b.x) * .5
	var points = [a, Vector2(elbow, a.y), Vector2(elbow, b.y), b - Vector2(10, 0)]
	for i in 3:
		if points[i].is_equal_approx(points[i+1]):
			continue
		if ready:
			c.draw_line(points[i], points[i+1], ink, 4, true)
		else:
			c.draw_dashed_line(points[i], points[i+1], ink, 3, 6)
	c.draw_colored_polygon(PackedVector2Array([b, b + Vector2(-13,-8), b + Vector2(-13,8)]), ink)

func _paper(c, data: Dictionary) -> void:
	c.draw_line(Vector2(24, 76), Vector2(1209, 77), Color("#35627c88"), 2, true)
	c.draw_line(Vector2(944, 87), Vector2(944, 132), Color("#35627c66"), 2, true)
	for i in [0, 2]:
		var start = Vector2(BODY.end.x, BODY.get_center().y)
		var a = _module(i)
		var b = _module(i + 1)
		_arrow(c, start, Vector2(a.position.x - 3, a.get_center().y), data.owned)
		_arrow(c, Vector2(a.end.x, a.get_center().y), Vector2(b.position.x - 3, b.get_center().y), data.nodes[i].state in ["owned", "buy"])
	var last = _module(1)
	for i in data.children.size():
		var end = Vector2(NEXT.position.x - 3, NEXT.get_center().y + i * 191)
		_arrow(c, Vector2(last.end.x, last.get_center().y), end, data.nodes[1].state in ["owned", "buy"])
	c.draw_rect(Rect2(24, 489, 1188, 177), Color("#44311a2a"))
	c.draw_rect(Rect2(20, 485, 1188, 177), Color("#fff1b7"))
	c.draw_rect(Rect2(20, 485, 1188, 177), Color("#ab843797"), false, 1.4)
	c.draw_dashed_line(Vector2(807, 499), Vector2(808, 647), Color("#85683999"), 2, 6)
	for x in [57, 1167]:
		c.draw_set_transform(Vector2(x, 485), -.085 if x == 57 else .09)
		c.draw_rect(Rect2(-30, -9, 60, 19), Color("#e0c08eab"))
	c.draw_set_transform(Vector2.ZERO)

func show_page(u, slot: int) -> void:
	if u.s.act != 2:
		u.go("work")
		return
	var index: int = u.study_index
	var data: Dictionary = u.research.page(u, slot, index)
	var item: Dictionary = u.kit[slot][index]
	var p = u.paper(Rect2(24, 81, 1232, 687), -.35, "grid")
	var lines = Node2D.new()
	p.add_child(lines)
	lines.draw.connect(_paper.bind(lines, data))
	for i in 4:
		u.btn(p, TABS[i], Rect2(9 + 173*i, -53, 166, 56), u.open_research.bind(i, u.s.gear[i]), 34, "active" if i == slot else "tab")
	u.btn(p, "Katalog", Rect2(842, -52, 169, 54), u.return_catalog.bind(slot, index), 33, "tab")
	u.btn(p, "Warsztat", Rect2(1021, -54, 199, 54), u.go.bind("work"), 34, "back")
	u.pic(p, "light", Rect2(21, 9, 57, 56))
	_line(u, p, "Plan badań", Rect2(85, 6, 235, 62), 53, BLUE, "hand", "left")
	_line(u, p, "Ta konstrukcja   %s PN" % u.num(data.pn), Rect2(340, 10, 300, 58), 30, TEAL)
	_line(u, p, "Wolne   %s PN" % u.num(data.free), Rect2(647, 10, 253, 58), 30, BLUE)
	u.pic(p, "crate", Rect2(965, 15, 47, 42))
	_line(u, p, u.money(u.s.cash), Rect2(1011, 10, 188, 58), 36, GOLD, "hand", "right")
	_line(u, p, "Droga do kolejnej konstrukcji" if not data.children.is_empty() else "Moduły główne", Rect2(343, 84, 560, 51), 37, BLUE, "hand")
	_line(u, p, "Moduły opcjonalne", Rect2(343, 277, 560, 53), 36, GREY, "hand")
	_line(u, p, "Następny tier", Rect2(971, 84, 237, 51), 35, BLUE, "hand")
	var detail = Control.new()
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var select = _select.bind(u, detail, slot, index, data)
	_root_card(u, p, slot, index, item, data, select)
	_modules(u, p, data, select)
	_branches(u, p, slot, data)
	p.add_child(detail)
	var focus = -1
	if source == Vector2i(slot, index):
		focus = resume
	elif data.owned and u.s.gear[slot] == index:
		for i in 4:
			if data.nodes[i].state in ["research", "buy"]:
				focus = i
				break
	source = Vector2i(-1,-1)
	select.call(focus)

func _root_card(u, p, slot: int, index: int, item: Dictionary, data: Dictionary, select: Callable) -> void:
	if data.parent >= 0:
		var parent: Dictionary = u.kit[slot][data.parent]
		var b = u.btn(p, "", Rect2(21, 90, 270, 78), u.open_research.bind(slot, data.parent), 32, "tab")
		_line(u, b, "Wróć do poprzednika", Rect2(9, 3, 252, 29), 22, GREY)
		_line(u, b, _name(parent), Rect2(9, 30, 252, 41), 29, BLUE, "hand")
	else:
		_line(u, p, "Początek linii", Rect2(21, 90, 270, 78), 35, TEAL, "hand")
	var root = u.btn(p, "", BODY, func(): select.call(-1), 32, "active")
	_line(u, root, _tier(data.tier), Rect2(12, 4, 246, 30), 24, BLUE, "marker")
	if item.art == "none":
		u.pic(root, ICONS[slot], Rect2(15, 39, 240, 102))
	else:
		u.gear_pic(root, item, Rect2(12, 31, 246, 115))
	_line(u, root, _name(item), Rect2(9, 146, 252, 39), 31)
	var status = _status(u, data.part)
	if u.s.gear[slot] == index:
		status = "Założone"
	elif data.locked:
		status = "Katalog Omega"
	_line(u, root, status, Rect2(10, 185, 250, 34), 25, TEAL if data.owned else BLUE)
	var list: Array = u.Equipment.part_order(slot)
	var k = list.find(index)
	_line(u, p, "%d / %d" % [k + 1, list.size()], Rect2(109, 420, 94, 44), 24, BLUE)
	for step in [-1, 1]:
		var other = list[posmod(k + step, list.size())]
		u.btn(p, "Wstecz" if step < 0 else "Dalej", Rect2(21 if step < 0 else 201, 420, 90, 44), u.open_research.bind(slot, other), 25, "tab")

func _status(u, part: Dictionary) -> String:
	match part.state:
		"owned": return "Kupione"
		"research": return "Zbadaj   %s PN" % u.num(part.cost)
		"buy": return "Kup   %s" % u.money(part.price)
	return "Zablokowane"

func _modules(u, p, data: Dictionary, select: Callable) -> void:
	for i in 4:
		var node: Dictionary = data.nodes[i]
		var style = {"owned":"buy", "blocked":"tab"}.get(node.state, "box")
		var b = u.btn(p, "", _module(i), func(): select.call(i), 32, style)
		var color = GREY if node.state == "blocked" else BLUE
		u.pic(b, "check" if node.state == "owned" else ("light" if i < 2 else "cog"), Rect2(13, 10, 34, 33))
		_line(u, b, _tier(node.tier), Rect2(55, 6, 176, 38), 24, color, "marker", "right")
		_line(u, b, node.name, Rect2(9, 42, 229, 42), 30, color if node.state == "blocked" else INK)
		_line(u, b, _status(u, node), Rect2(10, 85, 227, 33), 24, TEAL if node.state == "owned" else color)

func _branches(u, p, slot: int, data: Dictionary) -> void:
	for i in data.children.size():
		var child: int = data.children[i]
		var item: Dictionary = u.kit[slot][child]
		var box = NEXT
		box.position.y += i * 191
		var b = u.btn(p, "", box, u.open_research.bind(slot, child), 30, "tab")
		u.gear_pic(b, item, Rect2(10, 9, 140, 73))
		_line(u, b, _tier(u.research.tier(slot, child)), Rect2(151, 25, 77, 37), 24, BLUE, "marker")
		_line(u, b, _name(item), Rect2(9, 81, 219, 39), 28)
	if data.children.is_empty():
		u.pic(p, "flag", Rect2(1004, 165, 166, 102))
		_line(u, p, "Koniec linii", Rect2(970, 265, 237, 60), 38, TEAL, "hand")
	elif data.children.size() == 1:
		u.txt(p, "Zbadaj oba górne moduły, by przejść dalej.", Rect2(980, 290, 216, 144), 24, "body", BLUE, "center")

func _confirm(u, slot: int, index: int, node: int) -> void:
	source = Vector2i(slot, index)
	resume = node
	u.study_action(slot, index, node)

func _select(node: int, u, p, slot: int, index: int, data: Dictionary) -> void:
	for child in p.get_children():
		p.remove_child(child)
		child.queue_free()
	var frame = BODY if node == -1 else _module(node)
	var ring = Node2D.new()
	p.add_child(ring)
	ring.draw.connect(func():
		ring.draw_rect(frame.grow(4), Color("#206d8b"), false, 3.2, true)
		ring.draw_rect(frame.grow(7), Color("#206d8b66"), false, 1.4, true)
	)
	var part: Dictionary = data.part if node == -1 else data.nodes[node]
	var item: Dictionary = u.kit[slot][index]
	var title: String = _name(item) if node == -1 else part.name
	var effect: String = item.info if node == -1 else part.effect
	var pn: int = part.pn if node == -1 else data.pn
	var button = _status(u, part)
	var action: Callable = _confirm.bind(u, slot, index, node)
	var style = "go"
	var hint = ""
	var tip = "Badania zużywają najpierw PN konstrukcji, potem wolne PN."
	if node == -1 and data.locked:
		hint = "Odblokuj katalog Omega za PB."
		button = "Sklep bonusowy"
		action = u.go.bind("bonus", 9)
	elif part.state == "blocked":
		style = "tab"
		if node == -1 and data.parent >= 0:
			hint = "Zbadaj górne moduły poprzednika."
			button = "Do poprzednika"
			action = u.open_research.bind(slot, data.parent)
		elif not data.owned:
			hint = "Najpierw kup tę konstrukcję."
			button = "Pokaż konstrukcję"
			action = _select.bind(-1, u, p, slot, index, data)
		else:
			hint = "Najpierw zbadaj poprzedni moduł."
			button = data.nodes[node - 1].name
			action = _select.bind(node - 1, u, p, slot, index, data)
	elif part.state == "owned":
		if node == -1 and u.s.gear[slot] != index:
			hint = "Sprzęt należy do Ciebie."
			button = "Załóż"
		else:
			hint = "Sprzęt założony" if node == -1 else "Moduł zamontowany"
			action = Callable()
			tip = "Za loty dostajesz PN dla każdej używanej konstrukcji."
	elif part.state == "buy":
		hint = "Technologia zbadana"
		if u.s.cash < part.price:
			hint = "Brakuje %s" % u.money(part.price - u.s.cash)
			action = Callable()
	elif part.state == "research":
		hint = "%s PN konstrukcji   +   %s wolnych PN" % [u.num(mini(pn, part.cost)), u.num(maxi(0, part.cost - pn))]
		if node == -1 and data.parent >= 0:
			effect += "   •   " + _name(u.kit[slot][data.parent]) + "   " + u.num(pn) + " PN"
		if pn + data.free < part.cost:
			hint = "Brakuje %s PN" % u.num(part.cost - pn - data.free)
			var train = data.parent if node == -1 and data.parent >= 0 else index
			tip = "Zdobądź PN w locie. Gdy ich zabraknie, badanie zużyje wolne PN."
			if u.s.gear[slot] != train:
				button = "Pokaż sprzęt do lotu"
				hint += "  •  Koszt %s PN" % u.num(part.cost)
				tip = "Zdobądź PN, zakładając ten sprzęt do lotu  •  " + u.kit[slot][train].name
				action = u.open_research.bind(slot, train)
				style = "tab"
			else:
				action = Callable()
	_line(u, p, title, Rect2(46, 494, 738, 55), 42, INK, "hand", "left")
	_line(u, p, effect, Rect2(46, 549, 738, 47), 30, TEAL, "body", "left")
	_line(u, p, tip, Rect2(46, 601, 738, 46), 25, BLUE, "body", "left")
	_line(u, p, hint, Rect2(824, 500, 364, 54), 25, RED if hint.begins_with("Brakuje") else BLUE)
	if action.is_valid():
		u.btn(p, button, Rect2(835, 558, 340, 76), action, 37, style)
	elif part.state == "owned":
		u.pic(p, "check", Rect2(965, 565, 80, 65))
	else:
		_line(u, p, button, Rect2(828, 557, 355, 79), 37, GREY, "hand")
