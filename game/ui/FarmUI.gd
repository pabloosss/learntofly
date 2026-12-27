extends RefCounted

## Przyciski, napisy i tabliczki wspólne dla stodoły i opcji.
const INK = Color("#29182a")
const PAPER = Color("#fff1d2")
const HONEY = Color("#ffd852")
const SKY = Color("#197ca6")
const LIGHT = Color("#fffbe7")
const RED = Color("#ee3b34")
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
		label(u,b,value,Rect2(7,-2,b.size.x-14,b.size.y),px,ink)
	return b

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
