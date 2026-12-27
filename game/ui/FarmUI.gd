extends RefCounted

## Przyciski, napisy i tabliczki wspólne dla stodoły i opcji.
const INK = Color("#29182a")
const PAPER = Color("#fff1d2")
const HONEY = Color("#ffd852")
const SKY = Color("#197ca6")
const LIGHT = Color("#fffbe7")
const RED = Color("#ee3b34")
# Znaczenie kolorów jest wspólne dla całego menu. Zielony kupuje i zakłada,
# żółty oznacza wybór, czerwony wysyła w powietrze.
const BUY = Color("#7ce9bd")
const TEAL = Color("#145b62")
const GREEN = Color("#3ab58b")
const SAND = Color("#f3deb2")
const TRACK = Color("#dfc59e")
const GREY = Color("#7b6860")
const WARN = Color("#a72a26")
const ORANGE = Color("#ec964c")
static var typeface: FontVariation

static func mount(u, scene:Control) -> void:
	# Szeroki kadr wypełnia 16:9, w tym boczne pasy obok logicznego 1280 × 800.
	scene.size = Vector2(1600,900)
	scene.scale = Vector2.ONE * (800.0/900.0)
	scene.position = Vector2(-96.0/1.35,0)
	scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	u.add_child(scene)

static func label(u, root, value:String, box:Rect2, px:int, colour=INK, face="body", align="center") -> Label:
	var font: Font = u.fonts[face]
	if face == "body":
		if typeface == null:
			typeface = FontVariation.new()
			typeface.base_font = font
			typeface.variation_embolden = .72
		font = typeface
	px = u.Page.fit_size(font,value,px,box.size.x - 6,14)
	var l = u.txt(root,value,box,px,face,colour,align)
	l.add_theme_font_override("font",font)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.size = box.size
	l.position = box.position
	return l

static func plate(fill:Color, radius:int=14, edge:int=5, depth:int=5, border:Color=INK) -> StyleBoxFlat:
	var p = StyleBoxFlat.new()
	p.set_corner_radius_all(radius)
	p.set_border_width_all(edge)
	p.border_color = border
	p.bg_color = fill
	p.shadow_offset = Vector2(0, depth)
	p.shadow_size = 2 if depth>3 else 1 if depth else 0
	p.shadow_color = Color("#160d258a")
	p.corner_detail = 10
	p.anti_aliasing = true
	p.anti_aliasing_size = 1
	return p

static func panel(root, box:Rect2, fill:Color=PAPER, radius:int=14, edge:int=5, depth:int=5) -> Panel:
	var c = Panel.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = box.position
	c.size = box.size
	c.pivot_offset = c.size*.5
	c.add_theme_stylebox_override("panel",plate(fill,radius,edge,depth))
	if edge>=3 and depth and radius>=9:
		c.draw.connect(_enamel.bind(c,fill,radius,edge))
	root.add_child(c)
	return c

static func button(u, root, box:Rect2, callback:Callable, value="", px=36, fill:Color=PAPER, ink:Color=INK) -> Button:
	var b = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.clip_text = true
	b.position = box.position
	b.size = box.size
	b.pivot_offset = b.size/2
	var empty = StyleBoxEmpty.new()
	b.add_theme_stylebox_override("focus",empty)
	if fill.a > 0:
		b.draw.connect(_enamel.bind(b,fill,14.,5.))
		b.add_theme_stylebox_override("normal",plate(fill))
		b.add_theme_stylebox_override("hover",plate(fill.lightened(.13),14,5,5,HONEY))
		b.add_theme_stylebox_override("pressed",plate(fill.darkened(.05),14,5,1,HONEY))
	else:
		for key in ["normal","hover","pressed"]:
			b.add_theme_stylebox_override(key,empty)
	b.pressed.connect(func():
		u.sound("click")
		callback.call()
	)
	root.add_child(b)
	if value:
		b.accessibility_name = value
		label(u,b,value,Rect2(7,-2,b.size.x-14,b.size.y),px,ink)
	return b

# Ciemna tablica ma barwę bieżącego aktu.
static func deep(u) -> Color:
	return Color("#0e3549") if u.s.act==2 else Color("#4a1e33")

static func text_block(u, root, value:String, box:Rect2, px:int, colour=INK, align="center") -> Label:
	# Dłuższy opis. Zmniejszamy krój, dopóki akapit nie zmieści się w polu.
	var l = u.txt(root,value,box,px,"body",colour,align)
	var font = l.get_theme_font("font")
	while px>17 and font.get_multiline_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,box.size.x-3,px).y>box.size.y+3:
		px -= 1
	l.add_theme_font_size_override("font_size",px)
	l.size = box.size
	return l

static func meter(root, box:Rect2, ratio:float, fill:Color=GREEN, ghost:float=0.0) -> Control:
	# Jaśniejszy odcinek pokazuje zmianę po zakupie.
	var c = Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = box.position
	c.size = box.size
	var r = clampf(ratio,0.,1.)
	var g = clampf(ghost,0.,1.)
	c.draw.connect(func():
		var h = c.size.y
		var round_edge = int(h*.42)
		c.draw_style_box(plate(TRACK,round_edge,0,0),Rect2(Vector2.ZERO,c.size))
		if g>r:c.draw_style_box(plate(HONEY,round_edge,0,0),Rect2(0,0,maxf(h,c.size.x*g),h))
		if r>0:c.draw_style_box(plate(fill,round_edge,0,0),Rect2(0,0,maxf(minf(h,c.size.x),c.size.x*r),h))
		if g<r and g>0:c.draw_style_box(plate(Color("#e77a58"),round_edge,0,0),Rect2(c.size.x*g,0,c.size.x*(r-g),h))
		var rim = plate(Color.TRANSPARENT,round_edge,3,0)
		rim.draw_center = false
		c.draw_style_box(rim,Rect2(Vector2.ZERO,c.size))
	)
	root.add_child(c)
	return c

static func tick(root, pos:Vector2, px:float, colour:Color=TEAL):
	var c = Node2D.new()
	c.position = pos
	c.draw.connect(func():c.draw_polyline(PackedVector2Array([Vector2(0,px*.5),Vector2(px*.36,px*.86),Vector2(px,px*.08)]),colour,px*.17,true))
	root.add_child(c)

# Zaznaczenie z żółtą obwódką. Ta sama tabliczka jest wtedy celem klawisza Enter.
static func select(b:Button, chosen:bool, fill:Color=PAPER):
	var tint = HONEY if chosen else fill
	b.add_theme_stylebox_override("normal",plate(tint))
	b.add_theme_stylebox_override("hover",plate(tint.lightened(.13),14,5,5,HONEY))

static func dashed(root, box:Rect2, colour:Color):
	var c = Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = box.position
	c.size = box.size
	c.draw.connect(func():
		var e = c.size
		for line in [[Vector2(8,0),Vector2(e.x-8,0)],[Vector2(e.x,8),Vector2(e.x,e.y-8)],[Vector2(e.x-8,e.y),Vector2(8,e.y)],[Vector2(0,e.y-8),Vector2(0,8)]]:
			c.draw_dashed_line(line[0],line[1],colour,3,11,true,true)
	)
	root.add_child(c)
	return c

# Okno nad ekranem. Esc i przycisk B wywołują close, a kursor nie wychodzi poza okno.
static func modal(root, close:Callable, tint:Color=Color("#12081abf")) -> Panel:
	var veil = panel(root,Rect2(0,0,1600,900),tint,0,0,0)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.z_index = 30
	veil.add_to_group("menu_modal")
	veil.set_meta("close",close)
	return veil

# Tabliczka klawisza lub przycisku pada. Zwraca zajętą szerokość.
static func keycap(c, font:Font, pos:Vector2, value:String, ink:Color=LIGHT, h:float=30.) -> float:
	var px = int(h*.7)
	var arrows = value=="move" or value=="updown" or value=="side"
	var w = {"move":h*2.5,"updown":h*1.45,"side":h*1.45}.get(value,0.) if arrows else maxf(h,font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+h*.55)
	var box = plate(Color(ink,.10),7,2,0,Color(ink,.72))
	c.draw_style_box(box,Rect2(pos,Vector2(w,h)))
	if not arrows:
		var size = font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
		c.draw_string(font,pos+Vector2((w-size.x)*.5,h*.5+px*.34),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)
		return w
	var dirs = {"move":[Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2.RIGHT],"updown":[Vector2.UP,Vector2.DOWN],"side":[Vector2.LEFT,Vector2.RIGHT]}[value]
	for i in dirs.size():
		var p = pos+Vector2(w*(i+.5)/dirs.size()+(0. if dirs.size()==2 else (1.5-i)*2.),h*.5)
		var d:Vector2 = dirs[i]*h*.23
		var side = d.orthogonal()*.95
		c.draw_colored_polygon(PackedVector2Array([p+d,p-d*.75+side,p-d*.75-side]),ink)
	return w

# Krótkie pociągnięcia światła po tej samej stronie tabliczek co na modelach.
# Rysowane przez samą kontrolkę, więc nie zasłaniają napisów ani pól kliknięcia.
static func _enamel(c:Control,fill:Color,radius:float,edge:float):
	var w=c.size.x
	var h=c.size.y
	if w<52 or h<34 or fill.a<.85:return
	var pressed=c is Button and c.button_pressed
	var hover=c is Button and c.is_hovered() and not c.disabled and not pressed
	var inset=minf(maxf(edge+5.,radius),minf(w,h)*.43)
	var shine=Color("#fffde2",.12 if pressed else .67 if hover else .43)
	var shade=Color("#270f30",.24 if pressed else .15)
	var y=edge+2.5
	var bot=h-y
	var band=clampf(h*.11,3.,8.)
	var left=Vector2(inset,y)
	var right=Vector2(w-inset,y)
	c.draw_line(left,right,shine if not pressed else shade,3,true)
	c.draw_arc(Vector2(inset,inset),inset-y,PI,PI*1.5,9,shine,3,true)
	c.draw_arc(Vector2(w-inset, h-inset),inset-y,0,PI*.5,9,shade,3,true)
	c.draw_line(Vector2(inset,bot),Vector2(w-inset,bot),shade,3,true)
	if c is Button and w>92:
		var tip=lerpf(inset,w-inset,.65 if hover else .43)
		c.draw_colored_polygon(PackedVector2Array([left,Vector2(tip,y),Vector2(tip-band,y+band),Vector2(edge+3,y+band+2)]),Color("#fffced",.22 if hover else .115))
		c.draw_line(Vector2(tip+6,y+band),Vector2(tip+band+5,y),shine,3,true)
		c.draw_line(Vector2(inset+3,bot-2),Vector2(w-inset,bot-2),Color("#52132515"),3,true)
	elif w>420 and h>260:
		c.draw_line(Vector2(y,inset),Vector2(y,h-inset),Color("#ffefd31f"),3,true)
		c.draw_line(Vector2(w-y,inset),Vector2(w-y,h-inset),Color("#28103820"),3,true)
