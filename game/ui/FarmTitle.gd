extends Control

## Podwórko na ekranie tytułowym. Rysunki są wektorowe, importowane do 4K.
## Po utworzeniu sceny poruszamy tylko przegubami i oddzielnymi warstwami.
const UI = preload("res://ui/FarmUI.gd")
const Mill = preload("res://enemies/Windmill.gd")
const FIELD = preload("res://ui/farm/Field.svg")
const TITLE = preload("res://ui/farm/Logo.svg")
const MECHANIC = preload("res://ui/farm/Mechanic.svg")
const PARTS = preload("res://ui/farm/Moving.svg")
const SIGNS = [
	["Kontynuuj","continue",-1.6],["Nowa gra","new",-.6],["Zapisy","saves",-.25],
	["Kurnik","hub",1.2],["Multiplayer","team",.55],["Ustawienia","settings",-.5],["Wyjście","quit",.85]
]
const AXLE = Vector2(850,544)
const HINGE = Vector2(830,316)
const PASS_TIME = 1426.0/53.0
static var tower_image: ImageTexture
static var rotor_image: ImageTexture

var scene: Node2D
var cloud: Node2D
var sock: Node2D
var rotor: Node2D
var head: Node2D
var tool: Node2D
var sparks: Node2D
var eyes: Array[Node2D] = []
var flock: Array[Node2D] = []
var wings: Array[Node2D] = []
var arm: Array[Line2D] = []
var neck: Array[Line2D] = []
var pupils: Array[Node2D] = []
var leaves: Array[Node2D] = []
var nut: Node2D
var surprise: Node2D
var pointed: Button
var attention := 0.0
var gaze := Vector2(.64,-.77)
var elapsed := 0.0

func setup(u, has_save:bool):
	scene=Node2D.new()
	scene.scale=size/Vector2(1182,665)
	add_child(scene)
	_image(scene, FIELD, Rect2(0,0,1182,665))
	cloud=_piece(scene, Rect2(310,310,204,102), Vector2(411,359), Vector2(633,85))
	_windmill()
	sock=_piece(scene, Rect2(420,215,132,76), Vector2(433,267), Vector2(1056,208))
	_stork(.82)
	_stork(1.0)
	if u.s.motion:_autumn()
	_mechanic()
	_image(scene,TITLE,Rect2(0,0,460,230))
	_signs(u,has_save)
	_pose(0.0)
	set_process(u.s.get("motion",true))

func _image(parent, texture:Texture2D, box:Rect2):
	var sprite=Sprite2D.new()
	sprite.centered=false
	sprite.texture=texture
	sprite.position=box.position
	sprite.scale=box.size/texture.get_size()
	parent.add_child(sprite)

# Na arkuszu każdy element ma własną oś w jednostkach SVG.
func _piece(parent, box:Rect2, pivot:Vector2, pos:Vector2) -> Node2D:
	var joint=Node2D.new()
	joint.position=pos
	parent.add_child(joint)
	var sprite=Sprite2D.new()
	sprite.centered=false
	sprite.texture=PARTS
	sprite.region_enabled=true
	sprite.region_rect=Rect2(box.position*4,box.size*4)
	sprite.region_filter_clip_enabled=true
	sprite.position=box.position-pivot
	sprite.scale=Vector2.ONE*.25
	joint.add_child(sprite)
	return joint

static func _mill_part(dim:Vector2i, body:String) -> ImageTexture:
	var im=Image.new()
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d"><g fill="none" stroke-linecap="round" stroke-linejoin="round">%s</g></svg>'
	im.load_svg_from_string(svg % [dim.x,dim.y,body],3.5)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

func _windmill():
	if tower_image==null:
		tower_image=_mill_part(Vector2i(260,320), Mill.HOUSING)
		rotor_image=_mill_part(Vector2i(248,248), '<g transform="translate(124 124)">'+Mill.rotor(0)+'</g>')
	var tower=Node2D.new()
	scene.add_child(tower)
	tower.position=Vector2(481,291)
	tower.scale=Vector2.ONE*.967
	_image(tower,tower_image,Rect2(-Mill.AXLE,Vector2(260,320)))
	rotor=Node2D.new()
	tower.add_child(rotor)
	_image(rotor,rotor_image,Rect2(-124,-124,248,248))

func _stork(factor:float):
	var bird=Node2D.new()
	bird.scale=Vector2.ONE*factor
	scene.add_child(bird)
	flock.append(bird)
	var wing_box=Rect2(192,314,110,77)
	var root=Vector2(281,380)
	var far=_piece(bird,wing_box,root,Vector2(9,-3))
	far.modulate=Color("#e2ccda")
	wings.append(far)
	_piece(bird,Rect2(192,214,220,80),Vector2(291,245),Vector2.ZERO)
	wings.append(_piece(bird,wing_box,root,Vector2(-1,1)))

func _eye(pos:Vector2, radius:float):
	var eye=Node2D.new()
	head.add_child(eye)
	eyes.append(eye)
	eye.position=pos
	eye.draw.connect(func():
		eye.draw_circle(Vector2.ZERO,radius,UI.INK,true,-1,true)
		eye.draw_circle(Vector2.ZERO,radius-4,UI.LIGHT,true,-1,true)
	)
	var pupil=Node2D.new()
	eye.add_child(pupil)
	pupils.append(pupil)
	pupil.draw.connect(func():
		pupil.draw_circle(Vector2.ZERO,5.1,UI.INK,true,-1,true)
		pupil.draw_circle(Vector2(1.6,-1.7),1.6,Color.WHITE,true,-1,true)
	)

func _autumn():
	for i in 3:
		var leaf=Node2D.new()
		scene.add_child(leaf)
		leaves.append(leaf)
		var fill=Color("#ef792c") if i==1 else Color("#ffb82e")
		leaf.draw.connect(func():
			var hull=PackedVector2Array([Vector2(-13,0),Vector2(-6,-6),Vector2(1,-6),Vector2(13,0),Vector2(3,6),Vector2(-6,5),Vector2(-13,0)])
			leaf.draw_colored_polygon(hull,fill)
			leaf.draw_polyline(hull,Color("#76332c"),1.7,true)
			leaf.draw_line(Vector2(-17,2),Vector2(5,-1),Color("#8c3822"),1.6,true)
		)

func _joint(points:PackedVector2Array, lines:Array[Line2D]):
	for i in 2:
		var line=Line2D.new()
		line.width=17 if i==0 else 9
		line.default_color=UI.INK if i==0 else UI.LIGHT
		line.antialiased=true
		line.joint_mode=Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode=Line2D.LINE_CAP_ROUND
		line.end_cap_mode=Line2D.LINE_CAP_ROUND
		line.points=points
		scene.add_child(line)
		lines.append(line)

func _mechanic():
	_image(scene, MECHANIC, Rect2(495,305,600,340))
	_joint(PackedVector2Array([Vector2(730,420),Vector2(768,360),HINGE]),neck)
	head=_piece(scene,Rect2(0,0,370,208),Vector2(230,146),HINGE)
	_eye(Vector2(57,-59),25)
	_eye(Vector2(22,-46),29)
	_joint(PackedVector2Array([Vector2(736,442),Vector2(704,487),Vector2(732,535)]),arm)
	tool=_piece(scene,Rect2(0,214,178,101),Vector2(140,267),AXLE)
	sparks=_piece(scene,Rect2(0,317,77,50),Vector2(30,339),Vector2(870,598))
	surprise=_piece(head,Rect2(0,317,77,50),Vector2(30,339),Vector2(103,-100))
	surprise.rotation=.32
	nut=Node2D.new()
	scene.add_child(nut)
	nut.draw.connect(func():
		var rim=PackedVector2Array()
		for i in 7:rim.append(Vector2.from_angle(PI*i/3.0)*17.0)
		nut.draw_colored_polygon(rim,Color("#ffb21f"))
		nut.draw_polyline(rim,UI.INK,3.8,true)
		nut.draw_line(rim[4]+Vector2(0,4),rim[5]+Vector2(0,4),UI.LIGHT,2.8,true)
		nut.draw_circle(Vector2.ZERO,7,UI.INK,true,-1,true)
	)

func _signs(u,has_save:bool):
	var top=230
	for i in SIGNS.size():
		var entry=SIGNS[i]
		if entry[1]=="quit" and OS.has_feature("web"):continue
		var featured=i==(0 if has_save else 1)
		var vacant=not has_save and i==0
		var w=287 if featured else 259
		var h=60 if featured else 49
		var button=UI.button(u,scene,Rect2(207-w*.5,top,w,h),u._title_action.bind(entry[1]),"",32,Color.TRANSPARENT)
		button.rotation_degrees=entry[2]
		if vacant:
			button.disabled=true
			button.mouse_default_cursor_shape=Control.CURSOR_ARROW
			button.add_theme_stylebox_override("disabled",StyleBoxEmpty.new())
		var sign=Node2D.new()
		button.add_child(sign)
		sign.draw.connect(_paint.bind(sign,button,featured))
		button.mouse_entered.connect(sign.queue_redraw)
		button.mouse_exited.connect(sign.queue_redraw)
		if not vacant:
			button.mouse_entered.connect(func():pointed=button)
			button.mouse_exited.connect(func():
				if pointed==button:pointed=null
			)
		button.button_down.connect(sign.queue_redraw)
		button.button_up.connect(sign.queue_redraw)
		var ink=UI.LIGHT if featured else (Color("#785445") if vacant else UI.INK)
		if entry[1]=="hub":
			button.tooltip_text="Ekwipunek, sklep, osiągnięcia i znajomi"
			sign.draw.connect(func():
				sign.draw_circle(Vector2(24,22),11,UI.INK,true,-1,true)
				sign.draw_circle(Vector2(24,22),7,Color("#5de5b5"),true,-1,true)
			)
		var caption=UI.label(u,sign,entry[0],Rect2(18,-3,w-39,h),45 if featured else 38,ink)
		caption.add_theme_color_override("font_outline_color",ink)
		caption.add_theme_constant_override("outline_size",2)
		top+=h+4

func _paint(c,b,featured:bool):
	var w=b.size.x
	var h=b.size.y
	var hot=not b.disabled and b.is_hovered()
	var face=Color("#ff3434" if featured else "#ffcf74")
	if b.disabled:face=Color("#c79565")
	if hot:face=face.lightened(.14)
	var points=PackedVector2Array([Vector2(0,13),Vector2(16,3),Vector2(w*.54,1),Vector2(w-30,2),Vector2(w-19,5),Vector2(w,h*.5),Vector2(w-21,h-4),Vector2(w-31,h),Vector2(15,h-1),Vector2(2,h-7),Vector2(8,h*.53)])
	c.draw_set_transform(Vector2(2,5))
	c.draw_colored_polygon(points,Color("#4c1b29"))
	c.draw_set_transform(Vector2(0,3 if b.button_pressed else 0))
	c.draw_colored_polygon(points,face)
	# Ścięte, ręcznie malowane deseczki. Włókna są przy samych krawędziach.
	c.draw_colored_polygon(PackedVector2Array([Vector2(4,h-9),Vector2(w*.59,h-10),Vector2(w-30,h-12),
		Vector2(w-4,h*.5),Vector2(w-21,h-4),Vector2(w-31,h),Vector2(15,h-1)]),Color("#98253647"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(18,6),Vector2(w-31,4),
		Vector2(w-19,10),Vector2(w*.75,8),Vector2(31,12),Vector2(6,16)]),Color("#fff6c650"))
	points.append(points[0])
	c.draw_polyline(points,UI.HONEY if hot else UI.INK,5.4,true)
	c.draw_polyline(PackedVector2Array([Vector2(7,15),Vector2(18,8),Vector2(w-36,6)]),Color("#fff6e793"),2.7,true)
	c.draw_line(Vector2(19,h-6),Vector2(w-30,h-5),Color("#9a402630"),3.0,true)
	c.draw_line(Vector2(8,h*.53),Vector2(19,h*.53),Color("#682834"),2.6,true)
	for x in [18,w-19]:
		var at:=Vector2(x,h*.53)
		c.draw_circle(at,4.5,UI.INK,true,-1,true)
		c.draw_circle(at,2.7,Color("#ffbc51" if featured else "#93989d"),true,-1,true)
		c.draw_circle(at+Vector2(1,-1),1.1,UI.LIGHT,true,-1,true)

func _process(delta):
	elapsed+=delta
	_pose(delta)

func _pose(dt:float):
	var t=elapsed
	rotor.rotation=deg_to_rad(44)+t*.75
	sock.rotation=.067*sin(t*4.6)+.015*sin(t*9.3)
	cloud.position.x=wrapf(633+t*9,-114,1296)
	for i in 2:
		var phase=t*4.8+i*1.6
		flock[i].position=Vector2(wrapf(1048-187*i+t*53,-122,1304),125-i*24+sin(phase)*5)
		wings[2*i].rotation=.49+.47*sin(phase+.29)
		wings[2*i+1].rotation=-.14+.52*sin(phase)
	for i in leaves.size():
		var leaf=leaves[i]
		var phase=fposmod(t*.091+i*.313,1.0)
		leaf.position=Vector2(296+940*phase+24*sin(phase*27),121+421*phase+73*i+28*cos(phase*33+i))
		leaf.rotation=.4+.75*sin(phase*30+i)
		leaf.scale.y=.25+.75*absf(sin(phase*23+i))
		leaf.modulate.a=smoothstep(.12,.22,phase)*(1.0-smoothstep(.81,.98,phase))
	_look_and_repair(t,dt)

static func _beat(t:float, a:float, b:float, c:float, d:float) -> float:
	return smoothstep(a,b,t)*(1.0-smoothstep(c,d,t))

# Klucz puszcza, nakrętka przelatuje nad deską, odbija się od ziemi i wypada z kadru.
func _loose_nut(t:float):
	nut.visible=t>=0.0 and t<1.86
	if not nut.visible:return
	var fall=minf(t,1.216)
	var bounce=clampf(t-1.216,0.0,.43)
	var y=544.0-718*fall+648*fall*fall-258*bounce+600*bounce*bounce
	nut.position=Vector2(AXLE.x+211*fall+160*maxf(0.0,t-1.216),y)
	nut.rotation=t*13.0

func _look_and_repair(t:float,dt:float):
	# Rytm spojrzeń wynika z rzeczywistego przelotu stada nad warsztatem.
	var fly=fposmod(t+4.0,PASS_TIME)-4.0
	var sky=_beat(fly,-2.6,-2.39,-2.19,-1.96)+_beat(fly,-1.9,-1.71,.65,1.28)
	var slip=fposmod(t-3.65,PASS_TIME*.5)-1.25
	_loose_nut(slip)
	var pull=_beat(slip,-.74,-.08,-.03,.095)
	var recoil=_beat(slip,0,.12,.19,.53)
	var tracking=_beat(slip,.055,.23,1.62,2.2)
	var aside=_beat(slip,2.05,2.28,2.79,3.13)
	var startled=_beat(slip,.06,.12,.35,.52)
	var paused=_beat(slip,-.98,-.7,2.91,3.28)
	attention=lerpf(attention,1.0 if pointed!=null else 0.0,1.0-exp(-dt*10.0))
	var turn=sin(t*5.2)*(1.0-paused)*(1.0-sky)*(1.0-attention*.75)
	var away=maxf(aside,attention)*(1.0-maxf(recoil,tracking))
	var tilt=.56+.065*turn
	tilt=lerpf(tilt,-.08,sky)
	tilt=lerpf(tilt,.72,pull)
	tilt=lerpf(tilt,.33+.38*smoothstep(.65,1.27,slip),tracking)
	head.rotation=lerpf(tilt,.13,away)-.60*recoil
	head.position=HINGE+Vector2(3,2)*turn+Vector2(9,21)*pull+Vector2(-36,-27)*recoil+Vector2(-8,-10)*sky+Vector2(-18,1)*away
	for line in neck:
		line.set_point_position(1,Vector2(768,360)+(head.position-HINGE)*.48)
		line.set_point_position(2,head.position)
	surprise.visible=slip>=.04 and slip<.52
	surprise.scale=Vector2.ONE*(.45+.65*startled)
	surprise.modulate.a=startled
	var target=AXLE
	if sky>.25:target=flock[1].position
	if aside>.3:target=Vector2(350,350)
	var cursor=scene.get_local_mouse_position()
	if pointed!=null or cursor.distance_to(head.position)<222.:target=cursor
	if nut.visible:target=nut.position
	var aim=(target-head.position).rotated(-head.rotation)-Vector2(38,-52)
	gaze=gaze.lerp(aim.normalized(),1.0-exp(-dt*19.0))
	var cycle=fposmod(t,6.6)
	var blink=minf(1.0-.65*pull,clampf(minf(absf(cycle-2.28),absf(cycle-2.58))*16,.10,1.0))
	for i in 2:
		eyes[i].scale=Vector2(1.0,blink)*(1.0+.12*startled)
		pupils[i].position=gaze*(14+i*3)
		# Bliższe oko zachodzi na dalsze. Źrenica zostaje w odsłoniętej części.
		if i==0:pupils[i].position.x=maxf(-1.5,pupils[i].position.x)
		pupils[i].scale=Vector2.ONE*(1.0-.32*startled)
	tool.rotation=turn*.17-.36*pull+.24*recoil
	tool.position=AXLE+Vector2(-42,-19)*recoil+Vector2(-24,12)*tracking
	var wrist=tool.position+Vector2(-117,-7).rotated(tool.rotation)
	for line in arm:
		line.set_point_position(1,Vector2(704+turn*4-recoil*15,(wrist.y+440)*.5))
		line.set_point_position(2,wrist)
	sparks.modulate.a=maxf(smoothstep(.92,1.0,turn),_beat(slip,-.015,.035,.075,.22))
