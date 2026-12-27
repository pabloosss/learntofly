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
	p.shadow_size = 1 if depth else 0
	p.shadow_color = Color("#200f24a1")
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
