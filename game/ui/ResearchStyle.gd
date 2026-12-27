extends Control

## Wspólny blat kreślarski w przystani. Jednostki odpowiadają kadrowi 1600 × 900.
const Cards = preload("res://ui/ResearchCards.gd")
const UI = preload("res://ui/FarmUI.gd")
const TAB = ["Pojazdy","Skrzydła","Dopalacze","Gadżety"]
const ICON = ["car","glider","rocket","crate"]
const ROMAN = ["","I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII","XIV","XV","XVI","XVII"]
const INK = Color("#081922")
const PAPER = Color("#fff9df")
const MUTED = Color("#b1c9cd")
const GOLD = Color("#ffcd53")
const MINT = Color("#68efc7")
const EDGE = Color("#48717e")
const SAND = Color("#f8ae43")
const WARN = Color("#ffab87")
const SLATE = Color("#203c4a")
const SKY = Color("#89dafa")
const LIME = Color("#95e364")
var u
var slot:int
var parts:Array
var data:Array = []

func title_of(item:Dictionary) -> String:
	match item.id:
		"none_boost":return "Mocowanie napędu"
		"none_load":return "Zaczep ładunku"
	return u.workshop._name(u,item)

func lab_name(i:int) -> String:
	return title_of(parts[i])

func required_path(source:int,required:int) -> String:
	var titles=PackedStringArray()
	var branch=data[source]
	var n=required
	while n>=0:
		titles.append(branch.nodes[n].name)
		n=branch.nodes[n].prev
	titles.reverse()
	return "   →   ".join(titles)

func _layer(root,box:Rect2) -> Control:
	var p=Control.new()
	p.position=box.position
	p.size=box.size
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	return p

func text_line(p,value:String,r:Rect2,px:int,color=PAPER,align="left",face="body") -> Label:
	var l=UI.label(u,p,value,r,px,color,face,align)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l

func area(root,box:Rect2,action:Callable) -> Button:
	var b=UI.button(u,root,box,action,"",30,Color.TRANSPARENT)
	b.mouse_entered.connect(b.queue_redraw)
	b.mouse_exited.connect(b.queue_redraw)
	return b

# Płytki z przyciętymi narożnikami i jaśniejszym grzbietem.
static func plate(c,r:Rect2,bg:Color,rim:Color,weight=2.0,notch=10.0):
	var p=r.position
	var e=r.end
	var q=PackedVector2Array([p+Vector2(notch,0),Vector2(e.x,p.y),e-Vector2(0,notch),
			e-Vector2(notch,0),Vector2(p.x,e.y),p+Vector2(0,notch)])
	var top=bg.lightened(.092)
	var base=bg.darkened(.13)
	c.draw_polygon(q,PackedColorArray([top,top,base,base,base,bg]))
	q.append(q[0])
	c.draw_polyline(q,rim,weight,true)
	c.draw_line(p+Vector2(notch,3),Vector2(e.x-2,p.y+3),Color("#ffffff39"),2,true)
	c.draw_line(Vector2(p.x+2,e.y-4),e-Vector2(notch+2,4),Color("#100c214a"),3,true)
	if r.size.x>125 and r.size.y>=69:
		var left=p+Vector2(notch+5,4)
		c.draw_line(left,left+Vector2(r.size.x*.25,0),Color("#ffffdc57"),2.6,true)
		for j in 3:
			var end=e-Vector2(notch+8+j*7,4)
			c.draw_line(end-Vector2(4,0),end-Vector2(0,5),Color(rim,.52),2.3,true)

static func wire(c,points:Array,ink:Color,w:float=3.0):
	var path=PackedVector2Array(points)
	var end=path[-1]
	path[-1].x-=8
	c.draw_polyline(path,Color("#05111ac7"),w+4,true)
	c.draw_polyline(path,ink,w,true)
	c.draw_colored_polygon(PackedVector2Array([end,end+Vector2(-10,-6),end+Vector2(-10,6)]),ink)

static func check(c,p:Vector2,r:float):
	c.draw_circle(p+Vector2(0,1.5),r+3,INK,true,-1,true)
	c.draw_circle(p,r,MINT,true,-1,true)
	c.draw_arc(p,r-2,3.55,5.25,10,Color("#ffffdcbc"),2,true)
	c.draw_polyline(PackedVector2Array([p+Vector2(-.52,0)*r,p+Vector2(-.17,.37)*r,p+Vector2(.5,-.4)*r]),INK,3,true)

static func lock(c,p:Vector2,col:Color):
	c.draw_arc(p+Vector2(0,-2),5.5,PI,TAU,12,col,2.4,true)
	c.draw_rect(Rect2(p-Vector2(8,3),Vector2(16,12)),col)
	c.draw_circle(p+Vector2(0,2),1.9,INK)

func button(root,box:Rect2,word:String,action:Callable,tint=SLATE,px=28) -> Button:
	var b=area(root,box,action)
	b.accessibility_name=word
	var bright=tint in [GOLD,MINT,LIME]
	b.draw.connect(func():
		var fill:Color=tint.lightened(.13) if b.is_hovered() else tint
		var r=Rect2(Vector2.ZERO,b.size)
		plate(b,r,fill,PAPER if b.is_hovered() else (tint if bright else EDGE))
		if bright:b.draw_line(Vector2(1,b.size.y-3),b.size-Vector2(10,3),Color("#8829004a"),5)
	)
	text_line(b,word,Rect2(8,0,box.size.x-16,box.size.y),px,INK if bright else PAPER,"center","marker" if bright else "body")
	return b

func picture(parent,item,box:Rect2):
	if item.art=="none":return u.pic(parent,ICON[slot],box)
	return u.gear_pic(parent,item,box)

func setup(game,category:int,overview:bool):
	u=game
	slot=category
	parts=u.kit[slot]
	for i in parts.size():data.append(Cards.page(u.s,slot,i))
	var back=area(self,Rect2(18,16,215,67),u.go.bind("work") if overview else u.open_tree.bind(slot,u.study_index))
	back.draw.connect(func():
		var tint=GOLD if back.is_hovered() else PAPER
		back.draw_polyline(PackedVector2Array([Vector2(34,17),Vector2(16,33),Vector2(34,49)]),tint,5,true)
		back.draw_line(Vector2(17,33),Vector2(52,33),tint,5,true)
	)
	text_line(back,"Przystań" if overview else "Drzewko",Rect2(66,0,142,66),34,PAPER,"left","marker")
	for i in 4:
		var b=area(self,Rect2(244+i*209,0,207,96),u.open_tree.bind(i,u.s.gear[i] if slot!=i else u.study_index))
		b.draw.connect(func():
			if i==slot or b.is_hovered():
				b.draw_rect(Rect2(1,1,205,94),Color("#ffd56b14") if i==slot else Color("#ffffff0c"))
				b.draw_rect(Rect2(2,89,203,6),GOLD if i==slot else EDGE)
		)
		u.pic(b,ICON[i],Rect2(12,18,59,57))
		text_line(b,TAB[i],Rect2(77,0,123,93),31,GOLD if i==slot else PAPER)
	text_line(self,"Wolne PN",Rect2(1118,10,186,32),23,MUTED,"right")
	text_line(self,u.num(u.s.lab.free),Rect2(1140,37,164,50),39,SKY,"right","marker")
	text_line(self,"Gotówka",Rect2(1358,10,201,32),23,MUTED,"right")
	text_line(self,u.money(u.s.cash),Rect2(1343,37,218,50),39,GOLD,"right","marker")
	queue_redraw()

func _draw():
	u.Draft.quad(self,Rect2(0,0,1600,900),Color("#1a3b4b"),Color("#0c202a"))
	for i in 65:
		draw_line(Vector2(i*25,96),Vector2(i*25,738),Color("#90cacc12" if i%5==0 else "#90cacc08"),1)
	for i in 26:
		draw_line(Vector2(0,i*25+100),Vector2(1600,i*25+100),Color("#90cacc12" if i%5==0 else "#90cacc08"),1)
	for p in [Vector2(114,518),Vector2(1490,289)]:
		for r in [182,202,206]:
			draw_arc(p,r,0,TAU,96,Color("#8fd3de13"),2,true)
		for j in 60:
			var dir=Vector2.from_angle(j*TAU/60)
			draw_line(p+dir*(168 if j%5==0 else 175),p+dir*181,Color("#8fd3de22"),2,true)
	u.Draft.quad(self,Rect2(0,0,1600,97),Color("#123549"),INK)
	draw_line(Vector2(0,4),Vector2(1600,4),Color("#69d4ec38"),3,true)
	draw_rect(Rect2(0,95,1600,2),Color("#466675"))
	for x in [228,1094,1330]:
		draw_line(Vector2(x,21),Vector2(x,75),Color("#36505b"),2)
	u.Draft.quad(self,Rect2(0,740,1600,160),Color("#113040"),Color("#0a1b27"))
	draw_rect(Rect2(0,738,1600,3),EDGE)
	for j in 64:
		var x=j*25
		draw_line(Vector2(x,741),Vector2(x,753 if j%5==0 else 747),EDGE,2)
