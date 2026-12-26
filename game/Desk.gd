extends Control
# Wspólny papier, typografia i dźwięki dla wszystkich ekranów.
const INK = "#30363b"
const BLUE = "#32566d"
const TEAL = "#285c52"
const RED = "#a23f32"
var s = {}
var page = ""
var fonts = {
	"hand":preload("res://fonts/Caveat_700Bold.ttf"),
	"thin":preload("res://fonts/Caveat_400Regular.ttf"),
	"marker":preload("res://fonts/Bangers-Regular.ttf"),
	"body":preload("res://fonts/PatrickHand-Regular.ttf")}
var art = {}
var toast
var noises = {}

const Draft=preload("res://Drafting.gd")

func _draw():
	if page!="flight":Draft.table(self,page)

func _sheet(c, kind, fix):
	var w=c.size.x
	var h=c.size.y
	var basis=Color({"grid":"#f1fbff","book":"#fffcf0","lined":"#f8f8ee","yellow":"#fff0ad","photo":"#fffef7"}.get(kind,"#fffcf2"))
	var shape=PackedVector2Array([Vector2(1,0),Vector2(w*.33,1),Vector2(w-2,-1),Vector2(w,h*.67),Vector2(w-3,h-10),Vector2(w-14,h),Vector2(w*0.78,h-1),Vector2(0,h),Vector2(2,h*.33)])
	for i in range(7):
		c.draw_set_transform(Vector2(2.0+i*0.7,3.0+i*1.1))
		c.draw_colored_polygon(shape,Color("#271e1721"))
	c.draw_set_transform(Vector2.ZERO)
	Draft.panel(c,w,h,kind)
	var cols=PackedColorArray()
	for pt in shape:
		cols.append(basis.darkened(0.055*pt.y/h+0.012*pt.x/w))
	c.draw_polygon(shape,cols)
	c.draw_polyline(shape,Color("#4b41302b"),1.1,true)
	if kind=="grid":Draft.graph(c,Rect2(3,2,w-7,h-4),Color("#4488a82b"),24)
	if kind=="lined" or kind=="yellow":
		for y in range(24,int(h)-4,36):c.draw_line(Vector2(3,y),Vector2(w-4,y),Color("#9a65441a"),1,true)
	if kind=="book":Draft.binding(c,w,h)
	if page=="work" and kind=="plain" and w>900:Draft.workpad(c)
	if kind=="photo" and fix=="tape":c.draw_rect(Rect2(10,12,w-22,h*.74),Color("#aa9880"),false,1,true)
	if page in ["intro","ending","archive"] and kind=="plain":
		# Kartka poczty lotniczej, z prążkowanymi krawędziami.
		for y in [6,h-16]:
			for i in 22:
				var x=12+i*27
				Draft.polygon(c,[x,y+8,x+6,y,x+22,y,x+16,y+8],Color("#bf5241" if i%2 else "#3c7182"))
		c.draw_rect(Rect2(17,21,w-36,h-43),Color("#8b66373b"),false,1.4,true)
		c.draw_line(Vector2(47,185),Vector2(w-53,185),Color("#c390573d"),1.7,true)
	if kind=="plain" and w>600 and page not in ["intro","archive","ending","work"]:
		c.draw_rect(Rect2(13,13,w-29,h-29),Color("#ac865235"),false,1.5,true)
	if kind!="book" and w>=300:
		Draft.polygon(c,[w-3,h-27,w-22,h-2,w-25,h-24],Color("#4a332d1e"))
		Draft.polygon(c,[w-3,h-27,w-3,h-10,w-14,h,w-24,h-1],Color("#dec9a2"))
	Draft.backing(c,w,h,fix)

func paper(r, degrees=0.0, kind="plain", fix=""):
	var c=Control.new()
	c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	c.size=r.size
	c.pivot_offset=r.size*0.5
	c.position=r.position
	c.rotation_degrees=degrees
	c.draw.connect(_sheet.bind(c,kind,fix))
	add_child(c)
	if s.get("motion",true):
		c.position.y+=19
		c.rotation_degrees+=1.2
		var anim=c.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		anim.tween_property(c,"position",r.position,0.22)
		anim.tween_property(c,"rotation_degrees",float(degrees),0.25)
	return c

func txt(p,value,r,px=32,face="body",ink=INK,align="left"):
	var l=Label.new()
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font",fonts[face])
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",Color(ink))
	l.add_theme_constant_override("line_spacing",-3)
	l.horizontal_alignment={"left":0,"center":1,"right":2}[align]
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if face=="marker" and page in ["intro","archive","ending"] and px>=60:
		l.add_theme_color_override("font_color",Color("#235367"))
		l.add_theme_color_override("font_shadow_color",Color("#f2b34e"))
		l.add_theme_constant_override("shadow_offset_x",3)
		l.add_theme_constant_override("shadow_offset_y",4)
	l.text=str(value)
	l.position=r.position
	l.size=r.size
	p.add_child(l)
	return l

func _paint_button(c,b,kind):
	var w=b.size.x
	var h=b.size.y
	if kind=="text":
		if b.is_hovered():c.draw_rect(Rect2(0,0,w,h),Color("#31a3a31b"))
		return
	var colors={"go":["#1486dc","#1556b8"],"back":["#ffe264","#ffa025"],"buy":["#c0ecd0","#87cdb7"],"warn":["#ffbeb2","#ec948a"],"active":["#b3e4ed","#80cddf"],"tab":["#fff4d4","#e7d8b8"],"box":["#fffef9","#f6f1e0"]}
	var key=colors.get(kind,colors.box)
	var a=Color(key[0])
	var z=Color(key[1])
	var travel=kind in ["go","back"]
	var depth=6 if travel else 2
	var path=PackedVector2Array([Vector2(1,6),Vector2(7,2),Vector2(w-9,1),Vector2(w-2,5),Vector2(w-1,h-8),Vector2(w-9,h-2),Vector2(w*.33,h-3),Vector2(8,h-1),Vector2(2,h-7)])
	c.draw_set_transform(Vector2(2,depth+1))
	c.draw_colored_polygon(path,Color("#4b301f40" if travel else "#5f44331f"))
	c.draw_set_transform(Vector2(0,depth))
	c.draw_colored_polygon(path,Color("#221c55" if kind=="go" else "#72344a" if kind=="back" else "#cdba92"))
	c.draw_set_transform(Vector2.ZERO)
	if b.is_hovered():
		a=a.lightened(.11)
		z=z.lightened(.13)
	var tones=PackedColorArray()
	for point in path:tones.append(a.lerp(z,point.y/h))
	c.draw_polygon(path,tones)
	path.append(path[0])
	c.draw_polyline(path,Color("#211935" if travel else "#51707a" if kind=="active" else "#504465a8"),4 if travel else 2.0,true)
	if travel:
		c.draw_line(Vector2(12,7),Vector2(w-11,6),Color("#e5ffffc9"),3.2,true)
		Draft.polygon(c,[5,14,9,10,w*.77,9,6,h*.52],Color("#ffffff1e"))
		if kind=="go":
			for x in [10,w-10]:
				for y in [12,h-12]:
					c.draw_circle(Vector2(x,y),2.65,Color("#ffcb68"),true,-1,true)
		c.draw_line(Vector2(11,h-6),Vector2(w-12,h-7),Color("#171c2246"),2,true)
	elif kind=="box" and b.is_hovered():
		c.draw_polyline(path,Color("#297e8a"),2.8,true)

func _hover(c,b,on):
	c.queue_redraw()
	if not s.get("motion",true): return
	var t=b.create_tween()
	t.tween_property(b,"scale",Vector2.ONE*(1.025 if on else 1.0),0.09)

func btn(p,value,r,cb,px=35,style="text"):
	var b=Button.new()
	b.focus_mode=Control.FOCUS_NONE
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.clip_text=true
	b.position=r.position
	b.size=r.size
	b.pivot_offset=r.size/2
	var face=fonts["marker" if style in ["go","back"] else "hand"]
	var fit=px
	while fit>15 and face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fit).x>r.size.x-14:
		fit-=1
	for k in ["normal","hover","pressed","focus","disabled","hover_pressed"]:
		b.add_theme_stylebox_override(k,StyleBoxEmpty.new())
	for k in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color"]:
		b.add_theme_color_override(k,Color("#fff9db" if style=="go" else INK))
	if style=="go":
		b.add_theme_color_override("font_outline_color",Color("#211935"))
		b.add_theme_constant_override("outline_size",3)
	b.add_theme_font_override("font",face)
	b.add_theme_font_size_override("font_size",fit)
	b.text=value
	var paint=Node2D.new()
	paint.show_behind_parent=true
	paint.draw.connect(_paint_button.bind(paint,b,style))
	b.add_child(paint)
	b.mouse_entered.connect(_hover.bind(paint,b,true))
	b.mouse_exited.connect(_hover.bind(paint,b,false))
	b.pressed.connect(func():
		sound("click")
		cb.call()
	)
	p.add_child(b)
	return b

const GearModel=preload("res://GearModel.gd")

func gear_pic(p,item,r):
	var a=GearModel.new()
	a.mouse_filter=Control.MOUSE_FILTER_IGNORE
	a.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	a.position=r.position
	a.size=r.size
	a.pivot_offset=r.size/2
	a.animate=s.get("motion",true) and r.size.x>230
	a.choose(item.id)
	p.add_child(a)
	return a

func pic(p,id,r):
	var a=TextureRect.new()
	a.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	a.mouse_filter=Control.MOUSE_FILTER_IGNORE
	a.position=r.position
	a.size=r.size
	a.pivot_offset=r.size/2
	if id=="none":
		txt(a,"—",Rect2(Vector2.ZERO,r.size),48,"hand","#899598","center")
	else:
		if not art.has(id):
			var file="bird/"+id.trim_prefix("bird") if id.begins_with("bird") else "art/"+id
			art[id]=load("res://"+file+(".webp" if id.begins_with("foe") else ".png"))
		a.texture=art[id]
		if id.begins_with("foe"):a.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.add_child(a)
	return a

func bar(p,r,n,total=10):
	var c=Node2D.new()
	c.position=r.position
	c.draw.connect(func():
		var length=r.size.x
		var tick=length/total
		for i in range(total):
			var x=i*tick
			var rect=Rect2(x+2,9,tick-4,23)
			c.draw_rect(rect,Color("#dedccc"))
			c.draw_rect(Rect2(x+2,10,tick-4,3),Color("#78675535"))
			var amount=clampf(n-i,0,1)
			if amount>0:Draft.quad(c,Rect2(rect.position,Vector2(rect.size.x*amount,rect.size.y)),Color("#66c5a3"),Color("#30958b"))
			c.draw_rect(rect,Color("#41585b"),false,1.55,true)
			c.draw_line(Vector2(x+4,30),Vector2(x+tick-4,30),Color("#fffff798"),1.4,true)
	)
	p.add_child(c)

func hint(b,l,copy,normal):
	b.mouse_entered.connect(func():l.text=copy)
	b.mouse_exited.connect(func():l.text=normal)

func note(value):
	if value=="":return
	if is_instance_valid(toast):toast.queue_free()
	toast=ColorRect.new()
	toast.color=Color("#243843f5")
	toast.position=Vector2(135,13 if page=="results" else 707)
	toast.size=Vector2(1010,77)
	toast.z_index=50
	toast.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(toast)
	txt(toast,value,Rect2(13,1,984,73),25,"body","#ffffeb","center")
	var t=toast.create_tween()
	t.tween_interval(3.0)
	t.tween_property(toast,"modulate:a",0.0,0.35)
	t.tween_callback(toast.queue_free)

func num(n):
	var x=absi(int(n))
	var ret=""
	while x>=1000:
		ret=" %03d"%[x%1000]+ret
		x=floori(x/1000.0)
	var dec=roundi(absf(n-int(n))*10.0)
	return ("-" if n<0 else "")+str(x)+ret+(",%d"%dec if dec>0 and dec<10 else "")

func money(n):
	return num(n)+" $"

# Podmuch o zmiennej głośności i wysokości, bez próbek zewnętrznych.
func flight_loop(kind):
	if not noises.has(kind):
		var wave=AudioStreamWAV.new()
		wave.mix_rate=16000
		wave.format=AudioStreamWAV.FORMAT_16_BITS
		wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wave.loop_end=32000
		var samples=PackedByteArray()
		samples.resize(wave.loop_end*2)
		var rng=RandomNumberGenerator.new()
		rng.seed=177 if kind=="wind" else 927
		var low=0.0
		var band=0.0
		for i in range(wave.loop_end):
			band=lerpf(band,rng.randf_range(-1,1),0.17)
			low=lerpf(low,band,0.034)
			var value=band-low
			if kind=="motor":
				# Równy szum dyszy, bez cyklicznego włączania nowej próbki.
				var t=float(i)/wave.mix_rate
				var rotor=sin(TAU*74*t+.20*sin(TAU*7*t))
				value=.87*band+.63*low+.13*rotor+.037*sin(TAU*147*t)
			samples.encode_s16(i*2,clampi(int(23100*value),-32767,32767))
		# Złączenie końca i początku szumu bez okresowego zaniku.
		var overlap=322
		for i in overlap:
			var j=wave.loop_end-overlap+i
			var blend=smoothstep(0,overlap-1,i)
			samples.encode_s16(2*j,roundi(lerpf(samples.decode_s16(2*j),samples.decode_s16(2*i),blend)))
		wave.loop_begin=overlap
		wave.data=samples
		noises[kind]=wave
	var loop=AudioStreamPlayer.new()
	loop.stream=noises[kind]
	loop.volume_db=-70
	add_child(loop)
	loop.play()
	return loop

func sound(kind):
	if not s.get("audio",true): return
	if not noises.has(kind):
		var params={"click":[0.055,660,0.11],"land":[0.30,102,0.34],"water":[0.42,210,0.84],"smack":[0.33,86,0.63],"win":[0.48,340,0.03],"start":[0.19,184,0.14],"buy":[0.12,825,0.07]}[kind]
		var clip=AudioStreamWAV.new()
		clip.mix_rate=22050
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		var samples=int(params[0]*22050)
		var bytes=PackedByteArray()
		bytes.resize(samples*2)
		var rand=RandomNumberGenerator.new()
		rand.seed=48
		var phase=0.0
		for i in range(samples):
			var t=float(i)/samples
			phase+=TAU*params[1]*(1+1.5*t if kind in ["win","buy","start"] else 1-0.8*t)/22050.0
			var wave=lerpf(sin(phase),rand.randf_range(-1,1),params[2])
			bytes.encode_s16(i*2,int(11600*wave*pow(1.0-t,1.9)*minf(1.0,i/60.0)))
		clip.data=bytes
		noises[kind]=clip
	var a=AudioStreamPlayer.new()
	add_child(a)
	a.stream=noises[kind]
	a.finished.connect(a.queue_free)
	a.play()
