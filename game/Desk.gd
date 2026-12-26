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

func _draw():
	if page=="flight": return
	var rng=RandomNumberGenerator.new()
	rng.seed=1234
	draw_rect(Rect2(0,0,1280,800),Color("#8e7054"))
	for i in range(6):
		var y=i*146.0-10
		draw_rect(Rect2(0,y,1280,145),Color("#a98762").lerp(Color("#80604a"),rng.randf()*0.7))
		draw_line(Vector2(0,y),Vector2(1280,y+0.1),Color("#44372e"),3)
		draw_line(Vector2(0,y+3),Vector2(1280,y+3),Color("#daba8c"),1)
		for j in range(26):
			var yy=y+rng.randf_range(3,144)
			var xx=rng.randf_range(-500,1150)
			var curve=PackedVector2Array()
			for k in range(38):
				curve.append(Vector2(xx+k*23,yy+sin(k*0.3)*2+sin(k*0.93)*0.9))
			draw_polyline(curve,Color("#4f3b2b18") if j%3 else Color("#ffdfae20"),rng.randf_range(1.0,2.4),true)
	for i in range(10):
		draw_rect(Rect2(i*5,i*5,1280-i*10,800-i*10),Color("#2a211a07"),false,10)

func _sheet(c, kind, fix):
	var w=c.size.x
	var h=c.size.y
	var basis=Color({"grid":"#f2f6f1","book":"#fffff4","lined":"#f8f8ee","yellow":"#ffefb6","photo":"#fffef7"}.get(kind,"#fcfaf3"))
	var shape=PackedVector2Array([Vector2(1,0),Vector2(w*.33,1),Vector2(w-2,-1),Vector2(w,h*.67),Vector2(w-3,h-10),Vector2(w-14,h),Vector2(w*0.78,h-1),Vector2(0,h),Vector2(2,h*.33)])
	for i in range(7):
		c.draw_set_transform(Vector2(2.0+i*0.7,3.0+i*1.1))
		c.draw_colored_polygon(shape,Color("#271e1721"))
	c.draw_set_transform(Vector2.ZERO)
	var cols=PackedColorArray()
	for pt in shape:
		cols.append(basis.darkened(0.055*pt.y/h+0.012*pt.x/w))
	c.draw_polygon(shape,cols)
	c.draw_polyline(shape,Color("#4b41302b"),1.1,true)
	if kind in ["grid","lined"]:
		for y in range(24,int(h)-4,24 if kind=="grid" else 38):
			c.draw_line(Vector2(3,y),Vector2(w-4,y),Color("#5587a531"),1)
		if kind=="grid":
			for x in range(24,int(w)-4,24):
				c.draw_line(Vector2(x,2),Vector2(x,h-2),Color("#5587a528"),1)
	if kind=="book":
		for i in range(46):
			c.draw_rect(Rect2(w/2-i-1,2,2*i+2,h-4),Color("#46362601"))
		c.draw_line(Vector2(w/2,1),Vector2(w/2,h-1),Color("#6f767670"),2)
		c.draw_line(Vector2(w/2+3,1),Vector2(w/2+3,h-1),Color.WHITE,1)
	if fix=="tape":
		c.draw_set_transform(Vector2(w*0.5,4),0.065)
		c.draw_rect(Rect2(-78,-17,156,34),Color("#e2cd99aa"))
		c.draw_rect(Rect2(-77,-15,154,29),Color("#fff7db33"),false,2)
	elif fix=="pin":
		var p=Vector2(w*.51,18)
		c.draw_circle(p+Vector2(3,5),14,Color("#36252255"),true,-1,true)
		c.draw_circle(p,12,Color("#7d382b"),true,-1,true)
		c.draw_circle(p-Vector2(1,2),10,Color("#cc4637"),true,-1,true)
		c.draw_circle(p-Vector2(4,5),4,Color("#ffb192"),true,-1,true)
	elif fix=="clip":
		c.draw_rect(Rect2(w*0.5-62,-14,124,39),Color("#434b4f"))
		c.draw_rect(Rect2(w*0.5-57,-8,114,11),Color("#a6afb0"))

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
	l.text=str(value)
	l.position=r.position
	l.size=r.size
	p.add_child(l)
	return l

func _paint_button(c,b,kind):
	var w=b.size.x
	var h=b.size.y
	var col={"go":"#82d3eb","back":"#f5a46d","buy":"#b3dfcf","warn":"#f4aea0","active":"#b0dce8","tab":"#eee7d3"}.get(kind,"#ffffff00")
	var path=PackedVector2Array([Vector2(2,4),Vector2(w*.31,2),Vector2(w-1,0),Vector2(w,h*.56),Vector2(w-3,h-3),Vector2(w*.4,h),Vector2(0,h-2),Vector2(2,4)])
	if kind in ["go","back"]:
		path=PackedVector2Array([Vector2(2,7),Vector2(16,6),Vector2(10,1),Vector2(w*.79,1),Vector2(w*.77,4),Vector2(w-5,0),Vector2(w-12,9),Vector2(w-1,6),Vector2(w-4,h-16),Vector2(w,h-7),Vector2(w*.83,h-4),Vector2(w*.83,h-7),Vector2(12,h),Vector2(18,h-4),Vector2(2,h-3),Vector2(8,h-12),Vector2(0,h-9)])
	c.draw_colored_polygon(path,Color(col))
	if kind=="box":
		c.draw_polyline(path,Color("#384450"),2.6,true)
		c.draw_polyline(PackedVector2Array([Vector2(-1,15),Vector2(-1,h+1),Vector2(w*0.45,h-2),Vector2(w+1,h-1),Vector2(w-2,-2),Vector2(1,1)]),Color("#3844508b"),1.2,true)
	elif kind=="go":
		c.draw_line(Vector2(16,1),Vector2(w-33,-2),Color(col),2.3,true)
		c.draw_line(Vector2(51,h+1),Vector2(w-6,h-3),Color(col),2,true)
	if b.is_hovered():
		c.draw_colored_polygon(path,Color("#4597ba24"))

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
		b.add_theme_color_override(k,Color("#153f52" if style=="go" else INK))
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
			art[id]=load("res://"+file+".png")
		a.texture=art[id]
	p.add_child(a)
	return a

func bar(p,r,n,total=10):
	var c=Node2D.new()
	c.position=r.position
	c.draw.connect(func():
		var length=r.size.x
		var tick=length/total
		if n>0:
			c.draw_rect(Rect2(0,8,n*tick,22),Color("#7ac4b2"))
			c.draw_line(Vector2(1,30),Vector2(tick*n,27),Color("#5fa690"),3,true)
		c.draw_line(Vector2(0,21),Vector2(length,19),Color("#717a7d"),1.8,true)
		for i in range(total+1):
			c.draw_line(Vector2(tick*i,4+sin(i)*3),Vector2(tick*i+cos(i)*1.5,35),Color("#435057"),2.8,true)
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
