extends Control
## Canvas-only view. Coordinates are expressed in the 1280 × 800 game viewport.
var f = {}
var art = {}
static var _cache = {}
var birds = []
var hand:Font
var marker:Font
var body:Font
var ground:float
var ppm:float
var dist_scale:float
var origin:float
var travel:float
var clock:float
var rise:float
var actor:Vector2
var zoom:float
var polar:float
var sea:float
var desert:float
var oasis:float
var zone:String
var sky_ink:Color
var enemy={}
var equip=[]
var attached=false

# Wygładzamy kadr, a każdy plan tła rzutujemy z faktycznej pozycji.
# Ten sam odcinek trasy pozostaje na miejscu również po zawróceniu.
var previous_time=-1.0
var camera_speed=0.0
var scale_x=38.0
var anchor_x=500.0
var last_m=0.0
var ramp_lip=0.0
var card_id=-1
var card_time=-1.0
var warning_range=400.0
var passed_time=-1.0
var target_side=0.0
var marker_x=-1.0
var rotor_phase=0.0
var camera_vy=0.0
var throttle=0.0
const DATA = preload("res://Data.gd")
var landscape=preload("res://FlightLandscape.gd").new()
var sky=preload("res://FlightSky.gd").new()
const RAMP_LENGTH=1210.0
const BOTTOM=.71
var ramp_length=RAMP_LENGTH
var ramp_drop=534.0
var rail_pitch=.55
var rail_dip=115.0
const CRUISE_X=500.0
const START_X=302.0
const FLOOR_Y=671.0
const DARK=Color("#2b343a")
const WHITE=Color("#fffdf0")
const RED=Color("#bc4b40")
const SKY=Color("#79b5d4")
const CLEAR=Color.TRANSPARENT

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	hand=load("res://fonts/Caveat_700Bold.ttf")
	marker=load("res://fonts/Bangers-Regular.ttf")
	body=load("res://fonts/PatrickHand-Regular.ttf")
	for i in range(18):
		birds.append(load("res://bird/%d.png"%i))
	if _cache.is_empty():
		_landmark_art()
		sky.prepare(self)
		landscape.prepare(self)
		_characters()
		_cache=art
	else:
		art=_cache

func _line(a,b,c,d,col=DARK,w=2):
	draw_line(Vector2(a,b),Vector2(c,d),col,w,true)

func _poly(pts:Array,col:Color,outline:Color=CLEAR,thick:float=1.6):
	var arr=PackedVector2Array()
	for i in range(0,pts.size(),2):
		arr.append(Vector2(pts[i],pts[i+1]))
	if col.a>0:
		draw_colored_polygon(arr,col)
	if outline.a>0:
		if col.a>0:
			arr.append(arr[0])
		draw_polyline(arr,outline,thick,true)

func _box(x,y,w,h,col,edge=CLEAR,thick=1.6):
	var r=Rect2(x,y,w,h)
	draw_rect(r,col)
	if edge.a>0:
		draw_rect(r,edge,false,thick,true)

func _dot(x,y,r,col,edge=CLEAR,width=1.6):
	draw_circle(Vector2(x,y),r,col,true,-1,true)
	if edge.a>0:
		draw_circle(Vector2(x,y),r,edge,false,width,true)

func _oval(x,y,w,h,col):
	var arr=PackedVector2Array()
	for j in 28:
		var b=j*TAU/28.0
		arr.append(Vector2(x+cos(b)*w,y+sin(b)*h))
	draw_colored_polygon(arr,col)

func _grad(y,ht,from_col:Color,to_col:Color):
	var pts=PackedVector2Array([Vector2(0,y),Vector2(1280,y),Vector2(1280,y+ht),Vector2(0,y+ht)])
	draw_polygon(pts,PackedColorArray([from_col,from_col,to_col,to_col]))

func _text(s,x,y,sz,col=DARK,font:Font=null,align=0):
	if font==null:
		font=body
	var length=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x if align!=0 else 0
	draw_string(font,Vector2(x-align*.5*length,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func _reset():
	draw_set_transform(Vector2.ZERO)

func _move_canvas(x,y,rot=0,sc=1.0):
	draw_set_transform(Vector2(x,y),rot,Vector2(sc,sc))

func _blit(key,x,y,w,h,col=Color.WHITE):
	if art.has(key):
		draw_texture_rect(art[key],Rect2(x,y,w,h),false,col)

func _rand(n:float)->float:
	return fposmod(sin(531.78*n+71.72)*57133.0,1.0)

func _m(v):
	if v>=100000.0:
		return "%.1f km"%(v/1000.0)
	if v>=10000:
		return "%.2f km"%(v/1000.0)
	return "%d m"%maxi(0,roundi(v))

func _mill(x:float,y:float,s:float):
	_blit("mill",x-66*s,y-204*s,139*s,205*s)
	for i in 4:
		_move_canvas(x,y-151*s,clock*.83+PI/2*i,s*.81)
		_blit("sail",-23,-173,46,177)
	_reset()
	_dot(x,y-151*s,10*s,Color("#cd8a54"),DARK,2)

func _tree(x:float,y:float,s:float,shade:float):
	var a=Color("#76a678").darkened(shade)
	var b=Color("#4f886e").darkened(shade)
	_move_canvas(x,y,0,s)
	_box(-4,-38,8,42,b)
	_poly([0,-146,-23,-91,-16,-96,-33,-59,-22,-63,-46,-23,41,-24,22,-61,35,-57,15,-98,22,-93],a)
	_poly([0,-146,22,-93,15,-98,35,-57,22,-61,41,-24,-1,-21,-9,-34,15,-30,0,-66,9,-62,-1,-97,6,-94],b)
	_reset()

func _update_zone():
	var p=float(f.x)/(DATA.OASIS if f.act==1 else 5000000.0)
	var second=f.act==2
	if second:
		polar=smoothstep(.15,.55,p)
		if not f.foes.is_empty():
			p=maxf(.74,minf(.98,f.x/5000.0))
			polar=.96
		sea=1.0-smoothstep(.52,.9,p)
		oasis=1.0-smoothstep(0,.05,p)
		desert=0
		zone="Ocean Południowy" if p<.45 else ("Kra lodowa" if p<.81 else "Antarktyda")
	else:
		polar=0
		oasis=smoothstep(.971,.998,p)
		desert=smoothstep(.703,.807,p)
		sea=smoothstep(DATA.SEA_START-365,DATA.SEA_START+90,f.x)-smoothstep(DATA.SEA_END-90,DATA.SEA_END+365,f.x)
		zone="Łąki"
		if p>.081:zone="Pola wiatraków"
		if p>.148:zone="Lasy"
		if p>.273:zone="Wybrzeże"
		if f.x>DATA.SEA_START:zone="Morze"
		if f.x>=DATA.SEA_END:zone="Klify"
		if p>.774:zone="Pustynia"
		if p>.978:zone="Oaza"

# Wysokość w pikselach zachowuje dodatnie nachylenie również ponad chmurami.
# Przejście od 34 do 18 px/m nie zatrzymuje ruchu tła na dużej wysokości.
func _elevation(h:float):
	var past=maxf(0.0,h-10.0)
	return 34.0*minf(10.0,h)+18.0*past+144.0*(1.0-exp(-past/9.0))

func _lift_camera(elevation:float):
	var z=(elevation-278.0)/64.0
	return 64.0*(maxf(0,z)+log(1.0+exp(-absf(z))))

# Symulacja działa w 60 Hz. Widok przechowuje tylko dwa ostatnie stany.
# Pozycję kurczaka, kamery i wszystkie plany próbkujemy w tej samej chwili.
# Bez kopiowania tekstur, słowników celów i listy gości w LAN.
var earlier={}
var latest={}
var drawn_fraction=0.0
const TWEEN_KEYS=["t","ramp","x","y","vx","vy","speed"]

func record_step(state):
	earlier=latest
	latest=state.duplicate()
	drawn_fraction=0.0
	f=latest
	queue_redraw()

func freeze_motion():
	if latest.is_empty():return
	earlier={}
	f=latest
	queue_redraw()

func _sample_motion(fraction:float):
	if earlier.is_empty() or latest.over or latest.next!=earlier.next or latest.soft!=earlier.soft or latest.submerged!=earlier.submerged:
		return latest
	var sample=latest.duplicate()
	for k in TWEEN_KEYS:
		sample[k]=lerpf(earlier[k],latest[k],fraction)
	sample.angle=lerp_angle(earlier.angle,latest.angle,fraction)
	return sample

func _process(_dt):
	if earlier.is_empty() or latest.over:return
	var part=clampf(Engine.get_physics_interpolation_fraction(),0.0,1.0)
	if part<drawn_fraction:return
	drawn_fraction=part
	f=_sample_motion(part)
	queue_redraw()

# Rzutujemy faktyczną drogę. Zmiana kadru przy nawrocie może wykorzystać
# najwyżej 18% przesunięcia w danej klatce. Postój nie przesuwa świata.
func _pan(x0:float,u:float,dt:float,cut:bool):
	var step=absf(x0-last_m)*scale_x
	last_m=x0
	var reverse=smoothstep(1.0,24.0,-f.vx)
	var target=lerpf(CRUISE_X,760.0,reverse)
	if cut or u<1.0:
		anchor_x=target
	elif step>0.0:
		var drift=(target-anchor_x)*(1.0-exp(-3.3*dt))
		anchor_x+=clampf(drift,-.18*step,.18*step)
	# Tor ma wydłużony profil. Jego deski prowadzą postać do progu,
	# a przesunięcie pejzażu wynika z liniowego rozpędzania pojazdu.
	var initial_speed=f.get("run_speed",16.0)
	var remaining=.5*initial_speed*DATA.RAMP_TIME*(1.0-u*u)
	origin=anchor_x+remaining*scale_x
	travel=(x0-remaining)*scale_x+CRUISE_X-anchor_x
	var roll=_ramp_progress(u,initial_speed)
	var px=lerpf(START_X,anchor_x,smoothstep(.04,1,u))
	ramp_lip=px+(1.0-roll)*ramp_length if u<1.0 else _target_x(0.0)
	return Vector2(px,roll)

func _draw():
	if f.is_empty() or !is_node_ready():return
	clock=f.t+f.crash
	equip=f.get("ids",["","","",""])
	attached=f.get("lan",false) or not f.companions.is_empty()
	dist_scale=maxf(1.0,f.scale_dist)
	var u=clampf(f.ramp,0.0,1.0)
	var running=u<1
	var height=maxf(0.0,f.y)
	var x0=f.x/dist_scale
	var dt=clock-previous_time
	var cut=previous_time<0 or dt<0 or dt>.65
	if f.gear[1]=="fan":
		var rate=smoothstep(0,.035,f.get("rotor_fuel",1.0))
		rotor_phase=fmod(rotor_phase+maxf(0,dt)*rate,TAU)
	camera_speed=absf(f.vx)
	camera_vy=lerpf(camera_vy,0.0 if running or f.over else f.vy,1.0 if cut else 1.0-exp(-dt*5.5))
	throttle=lerpf(throttle,1.0 if f.boost else 0.0,1.0 if cut else 1.0-exp(-dt*8.0))
	scale_x=landscape.DENSITY
	zoom=.585
	var elevation=_elevation(height)
	# Podczas wznoszenia kurczak najpierw podnosi się w kadrze.
	# Przy opadaniu widać tę samą zmianę w przeciwnym kierunku.
	var drift=54.0*tanh(camera_vy/23.0)
	rise=_lift_camera(elevation)-smoothstep(6,21,height)*drift
	# Tor jest dłuższy od kadru. Na zjeździe śledzimy deskę, a na
	# wylocie tempo przewijania odpowiada prędkości startowej.
	ramp_length=RAMP_LENGTH+82.0*f.get("run_level",0)
	ramp_drop=534.0+2.7*(f.start_h-9.0)
	var camera=_pan(x0,u,dt,cut)
	rail_pitch=clampf(f.get("takeoff_slope",.55),-.08,1.05)
	rail_dip=clampf(.50*(1.0-BOTTOM)*ramp_length*rail_pitch,64,158)
	var roll=camera.y
	if running:
		rise+=(ramp_drop+212.0-(FLOOR_Y+rise-elevation))*pow(1.0-roll,2)
	ground=FLOOR_Y+rise
	ppm=elevation/height if height>.001 else 34.0
	var px=camera.x
	var py=ground-height*ppm-32
	if !running:
		py-=9*(1-smoothstep(DATA.RAMP_TIME,DATA.RAMP_TIME+.25,f.t))
		if f.vy<0 or f.get("soft",false):
			py+=12*(1-smoothstep(0,1.8,height))
		if f.y<0:
			py=ground-20+58*(1.0-exp(f.y/1.6))
	if f.over:
		var finish_move=7.0 if f.get("soft",false) else 36.0
		px+=finish_move*(1-pow(1-clampf(f.crash/.78,0,1),2))
		# Na mecie można wciąż być w powietrzu.
		if height<.15:py=ground
	if running:py=_rail(roll)
	if cut or running:
		card_id=-1
		sky.clear_trail()
	previous_time=clock
	actor=Vector2(px,py)
	enemy=f.foes[f.next] if f.next>=0 and f.next<f.foes.size() else {}
	_update_zone()
	sky_ink=WHITE if polar>.27 or height>=61 else Color("#1a3b46")
	sky.paint(self,height)
	landscape.paint(self)
	_track(ramp_length)
	_course()
	if not running and not f.over and not f.soft and not f.get("submerged",false):sky.rush(self)
	_others()
	_hero(roll)
	sky.water_view(self)
	if f.get("splash",0.0)>0:
		var age=0.65-f.splash
		for k in range(13):
			var d=1.0-age/0.65
			var x=actor.x-20-age*(95+_rand(k)*220)
			var y=ground-4-sin(age*PI/0.65)*(13+_rand(k*3)*68)
			_oval(x,y,d*7+1,d*3+1,Color(.89,.99,1,d))
	if f.get("pointer")!=null and not f.over and not running and not f.get("soft",false):
		var ray=Vector2.from_angle(-f.pointer)
		for j in range(5):
			var point=actor+ray*(91.0+19.0*j)
			_dot(point.x,point.y,3.8,WHITE,DARK,1.3)
		var end=actor+ray*193
		draw_arc(end,9.0,0,TAU,32,DARK,4.0,true)
		draw_arc(end,9.0,0,TAU,32,WHITE,1.9,true)
	_hud()

func _ramp_progress(u,speed):
	var end_speed=clampf(speed*scale_x*DATA.RAMP_TIME/ramp_length,.42,2.1)
	return u*u*((3.0-end_speed)+u*(end_speed-2.0))

func _rail(u):
	var lip=ground-_elevation(f.start_h)
	if u<BOTTOM:
		return lip+rail_dip-(ramp_drop+rail_dip)*pow(1-u/BOTTOM,2)
	# Pozioma styczna w dolinie, prawdziwy kąt wybicia na ostatniej desce.
	var t=(u-BOTTOM)/(1-BOTTOM)
	return lip+rail_dip*(1-t*t*(3-2*t))+rail_pitch*ramp_length*(1-BOTTOM)*t*t*(1-t)

func _slope(u):
	return atan2(_rail(u+.0001)-_rail(u-.0001),.0002*ramp_length)

func _timber(a,b,size,wood):
	draw_line(a,b,Color("#54372a"),size+4,true)
	draw_line(a,b,wood,size,true)
	var edge=(b-a).orthogonal().normalized()*size*.32
	draw_line(a+edge,b+edge,wood.lightened(.23),maxf(2,size*.19),true)

func _track(length):
	var lip=ramp_lip
	if lip< -130 or lip>length+1480 or _rail(0)>960:return
	var beam=Color("#69452f")
	var wood=Color("#c98548")
	var l=lip-length
	var y0=_rail(0)
	var spans=ceili(length/138.0)
	# Podwójne belki i stężenia. Nie rysuj odległych przęseł poza kadrem.
	for j in spans+1:
		var t=float(j)/spans
		var x=l+length*t
		if x< -165 or x>1360:continue
		var y=_rail(t)
		var lower=ground-7
		if y>lower:continue
		if j<spans:
			var dest=x+length/spans
			var right=_rail(float(j+1)/spans)
			var rows=clampi(ceili((lower-minf(y,right))/202.0),1,16)
			for k in rows:
				var top=lerpf(y+30,lower,float(k)/rows)
				var bot=lerpf(y+30,lower,float(k+1)/rows)
				var rt=lerpf(right+30,lower,float(k)/rows)
				var rb=lerpf(right+30,lower,float(k+1)/rows)
				if minf(top,rt)>810:break
				_timber(Vector2(x,top),Vector2(dest,rb),12,Color("#9a5d35"))
				_timber(Vector2(x,bot),Vector2(dest,rt),11,Color("#d49c60"))
				if k>0:_timber(Vector2(x,top),Vector2(dest,rt),13,wood)
		_timber(Vector2(x,y+21),Vector2(x,lower),23,wood)
		_box(x-15,y+39,30,17,Color("#727578"),DARK,2)
		_dot(x,y+47,4,Color("#dfce98"),DARK)
		_box(x-23,lower-12,46,16,Color("#8b8072"),DARK,2)
	# Chorągiewka w miejscu startu i obrotowy rękaw na progu.
	if l> -130:
		_move_canvas(l,y0,_slope(0))
		_box(-118,0,120,31,wood,beam,3)
		_line(-118,4,0,4,Color("#ffe3a2"),6)
		_reset()
		var tx=l-80
		_timber(Vector2(tx,y0-54),Vector2(tx,y0+51),14,wood)
		_timber(Vector2(tx,y0+43),Vector2(l,y0+109),11,wood)
		_line(tx,y0-92,tx,y0+17,beam,6)
		_poly([tx,y0-89,tx-68,y0-86,tx-51,y0-67,tx-71,y0-48,tx,y0-50],RED,DARK)
		_dot(tx,y0-94,5,Color("#ffd065"),DARK)
	var end=_rail(1)
	if lip<1490 and end<1050:
		_line(lip-14,end-175,lip-14,end+16,beam,6)
		_dot(lip-14,end-174,6,Color("#ffd156"),DARK)
		_move_canvas(lip-14,end-165,-.095+.074*sin(clock*6))
		_poly([0,-20,91,-8,91,9,0,20],Color("#c64636"),DARK,2)
		for j in [17,53]:
			var r=19-j*.119
			_poly([j,-r,j+17,2-r,j+17,r-2,j,r],WHITE)
		_reset()
	var n=ceili(length/37.0)
	for i in n:
		var a=l+length*i/n
		if a< -51 or a>1286:continue
		var b=l+length*(i+1)/n
		var y=_rail(float(i)/n)
		var y2=_rail(float(i+1)/n)
		var paint=Color("#d79555") if i%2 else Color("#c37b40")
		if i>=n-5:paint=Color("#bd4832") if i%2 else Color("#fff1c8")
		_poly([a,y,b,y2,b,y2+33,a,y+33],paint,beam,1.8)
		_line(a,y+5,b,y2+5,Color("#ffe5aa"),7)
		_line(a,y,b,y2,beam,3)
		_line(a,y+32,b,y2+32,beam,3)
		_dot((a+b)*.5,(y+y2)*.5+19,3.8,Color("#c8b698"),beam,1.4)

func _flag(x:float,s:String,col:Color):
	if x< -208 or x>1335 or ground>975:return
	_move_canvas(x,ground,-.018)
	_line(0,-168,0,0,Color("#574638"),4)
	_dot(0,-173,5,Color("#e2b451"),DARK)
	var w=maxf(105,hand.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x+43)
	_poly([2,-168,w,-175,w-16,-154,w,-135,2,-129],col,DARK)
	_text(s,(w-17)*.5,-145,25,WHITE,hand,1)
	_reset()

func _target_x(meters):
	return origin+(meters-f.x)*scale_x/dist_scale

func _course():
	var tick=100.0 if dist_scale<=1 else pow(10.0,ceil(log(dist_scale*75)/log(10)))
	var mark=maxf(tick,ceil((f.x-(origin+212)*dist_scale/scale_x)/tick)*tick)
	var stride=maxf(tick,ceil(220*dist_scale/scale_x/tick)*tick)
	for j in range(11):
		var m=mark+j*stride
		if m>=f.goal:break
		if absf(m-f.record)*scale_x/dist_scale<160:continue
		if not enemy.is_empty() and absf(m-enemy.x)*scale_x/dist_scale<161:continue
		_flag(_target_x(m),_m(m),Color("#477887"))
	if f.record>4 and (enemy.is_empty() or absf(f.record-enemy.x)*scale_x/dist_scale>275):
		_flag(_target_x(f.record),"Rekord "+_m(f.record),RED)
	if ground<1226 and _target_x(f.goal)<1490:
		var goal_x=_target_x(f.goal)
		_line(goal_x,ground-426,goal_x,ground,DARK,5)
		for y in range(4):
			for x in range(10):
				_box(goal_x+x*19,ground-425+y*19,19,19,DARK if (y+x)%2==0 else WHITE)
		_flag(goal_x,"META",Color("#327765"))
	if f.impact>f.crash and f.next>0 and f.next<=f.foes.size():
		var fallen=f.foes[f.next-1]
		_enemy(fallen,_boss_x(fallen.x),1.0-(f.impact-f.crash)*2.0)
	if not enemy.is_empty():
		var where=_boss_x(enemy.x)
		if where>=-610 and where<=1890:_enemy(enemy,where)

# Olbrzym stoi dalej od kamery niż chorągiewka. Gdy gracz do niego
# dolatuje, ostatnie metry są rzutowane bez skrótu perspektywicznego.
func _boss_x(meters):
	var d=_target_x(meters)-origin
	var beyond=maxf(0,absf(d)-136.0)
	var shift=.245*beyond+.755*65.0*(1.0-exp(-beyond/65.0))
	return origin+signf(d)*(minf(absf(d),136.0)+shift)

func _boss_size(foe):
	# Z poziomu gruntu widać twarz nawet największych przeciwników.
	# Powyżej otoczenia znika skrót perspektywiczny.
	var size=810.0+49.0*foe.index
	if foe.index==7:size=960.0+clampf((foe.power-220.0)*.62,0,145)
	return lerpf(minf(867.0,size),size,smoothstep(4,22,maxf(0.0,f.y)))

func _boss_top(foe,visual):
	# W pobliżu dolnej krawędzi stopy pozostają na ziemi, przy czubku
	# trafienie wypada dokładnie na pułapie podanym na karcie. Pomiędzy
	# tymi punktami widać twarz, również kilkaset metrów nad ziemią.
	var limit=ground-_elevation(foe.h)-32.0
	var foot=ground-visual
	var height=smoothstep(.15,.98,maxf(0.0,f.y)/foe.h)
	var focus=lerpf(350-.41*visual,actor.y-.20*visual,height)
	return clampf(focus,limit,maxf(limit,foot))

func _enemy(foe,where,breakage=-1.0):
	var idx=foe.index
	var visual=_boss_size(foe)
	var top=_boss_top(foe,visual)
	if top>832:return
	var base=top+visual
	var sy=visual/320.0
	var w=sy*260
	var tint=_enemy_tint(foe)
	if breakage>=0:
		_shatter(idx,where,top,w,visual,breakage,tint)
		return
	if ground<825:_oval(where,ground-2,w*.43,18,Color(.18,.15,.13,.26))
	# Podstawy widać przy locie tuż nad ziemią.
	if base<minf(826,ground-10):
		var c=[Color("#b17645"),Color("#bd8954"),Color("#77513c"),Color("#849299"),Color("#3689a0"),Color("#827665"),Color("#c48241"),Color("#94bdd4")][idx]
		var bw=w*(.12 if idx==0 else .35)
		var lower=minf(850,ground)
		_poly([where-bw,lower,where-.8*bw,base-64,where+.79*bw,base-64,where+bw,lower],c,c.darkened(.4),3)
	_move_canvas(where,base,.009*sin(clock*3.2+idx))
	_blit("enemy"+str(idx),-w*.5,-visual,w,visual,tint)
	_reset()
	if idx==1:
		var pivot=base-visual*.53
		for j in 4:
			_move_canvas(where,pivot,clock*2.37+PI*.5*j,sy*.85)
			_blit("sail",-23,-171,46,177)
		_reset()
		_dot(where,pivot,16*sy,Color("#e1a553"),DARK,3)

func _shatter(idx,x,top,w,h,t,tint):
	# Rozerwanie tekturowego celu po trafieniu. Odłamki są fragmentami
	# tej samej ilustracji. Każdy obraca się wokół swojego środka.
	var im=art["enemy"+str(idx)]
	var cell=Vector2(w/4,h/5)
	var tex=Vector2(im.get_size())/Vector2(4,5)
	var fade=1-smoothstep(.22,1,t)
	for row in 5:
		for col in 4:
			var id=idx*41+row*4+col
			var spin=(2*_rand(id+58)-1)*2.1*t
			var dir=Vector2((col-1.5)*93+(_rand(id)*146-73),-115+84*(row-2)-_rand(id+8)*140)
			var pos=Vector2(x+(col-1.5)*cell.x,top+(row+.5)*cell.y)+dir*t+Vector2(0,285*t*t)
			if pos.x< -230 or pos.x>1510 or pos.y< -230 or pos.y>1030:continue
			_move_canvas(pos.x,pos.y,spin,1-.34*t)
			draw_texture_rect_region(im,Rect2(-cell*.5,cell),Rect2(Vector2(col,row)*tex,tex),Color(tint,fade))
	_reset()

func _vehicle(which):
	var teal=Color("#4a9297")
	var orange=Color("#d9a25d")
	if equip[0]=="plank":
		_poly([-91,2,81,-4,88,11,-88,16],Color("#bb774a"),DARK,3)
		_line(-79,7,-51,6,Color("#6b4733"),2)
		_line(-17,11,45,7,Color("#734328"),1.5)
		_dot(66,4,3,Color("#694532"))
		return
	if equip[0]=="ski":
		_poly([-96,-5,83,-7,109,-24,112,-17,84,1,-93,4],Color("#c04e45"),DARK,2)
		_poly([-81,7,85,5,121,-13,124,-9,88,12,-82,15],Color("#479296"),DARK,2)
		return
	if equip[0]=="sled":
		_poly([-99,-6,111,-11,91,9,-86,16],Color("#eaf3f3"),DARK,2)
		_box(-105,-10,217,9,Color("#8ab9be"),DARK)
		return
	if which=="board":
		if equip[0]=="scoot":
			_line(77,-5,57,-79,DARK,5)
			_line(39,-78,74,-80,RED,6)
		_poly([-89,-9,-41,-6,60,-7,93,-16,95,-10,64,0,-68,2,-90,-4],teal,DARK,2.4)
		_line(-74,-6,82,-10,Color("#84cecc"),2)
	elif which=="car":
		_poly([-94,-1,-101,-29,-71,-32,-53,-18,45,-19,76,-14,98,-4,92,3,-85,4],Color("#c34739"),DARK,2.7)
		_line(-48,-14,44,-14,Color("#f6dab7"),4)
		_line(-69,-20,-78,-42,DARK,5)
		_box(-106,-46,38,7,Color("#bb4434"),DARK)
	elif which=="crate":
		_box(-71,-25,146,25,orange,DARK,2.6)
		_line(-68,-11,75,-12,Color("#8e5f3b"),2)
		_line(-63,-13,-46,-14,Color("#8e5f3b"),4)
	else:return
	for i in [-55,58]:
		_dot(i,7,11,Color("#34393c"),DARK,2.6)
		_dot(i,7,6,orange,DARK)
		_dot(i,7,2,DARK)

func _wing(which):
	if equip[1]=="napkin":
		_line(0,-7,-43,-96,DARK,2)
		_line(2,-3,26,-100,DARK,1.8)
		_poly([-106,-77,-27,-116,94,-110,53,-80,-23,-72],WHITE,DARK,2.1)
		_poly([-106,-77,-31,-98,94,-110,56,-82,-47,-78],Color("#ded5b4"),DARK,1.5)
		_line(-27,-116,-31,-98,DARK,1.5)
		_line(-40,-83,9,-86,Color("#b4a773"),3)
		_text("MASŁO",-28,-84,16,Color("#776556"),hand)
		return
	if equip[1]=="bag":
		_line(-13,-3,-56,-99,DARK,2)
		_line(8,-5,37,-95,DARK,2)
		_poly([-83,-86,-77,-145,-52,-139,-26,-144,70,-131,65,-77,-52,-73],Color("#cfa575"),DARK,2.4)
		_poly([-76,-145,-52,-139,-52,-73,-83,-86],Color("#996a48"),DARK)
		_text("CHLEB",-35,-93,26,Color("#814130"),marker)
		return
	if which=="fan":
		_line(-1,-18,-3,-100,DARK,4)
		_poly([-30,-85,-27,-103,-21,-108,22,-109,31,-102,34,-87],Color("#e7b554"),DARK,2.2)
		if equip[1] in ["dragon","heli","gyro"]:
			_poly([-96,-48,-82,-80,4,-94,60,-63,36,-47,-88,-36],Color("#c94a36"),DARK,2.3)
			_poly([9,-91,28,-85,49,-69,17,-71],Color("#d1ecf4"),DARK)
			_line(-64,-60,-165,-69,DARK,4)
			var rot=rotor_phase*32
			_line(-164-19*cos(rot),-69-19*sin(rot),-164+19*cos(rot),-69+19*sin(rot),DARK,5)
		var a=absf(cos(rotor_phase*42))*.8+.22
		_oval(0,-113,125,8,Color("#e6f4f57a"))
		_oval(0,-114,134*a,4,DARK)
		_oval(0,-114,133*a,2.2,Color("#568881"))
		_dot(-1,-114,7,RED,DARK,2)
	elif which=="glider":
		if equip[1] in ["alba","stork","condor","duck"]:
			_line(-5,1,-45,-84,DARK,3)
			_line(4,4,33,-78,DARK,3)
			var feathers=Color("#e2e8e4") if equip[1]!="condor" else Color("#768696").lerp(Color("#bedef4"),smoothstep(105,340,f.y))
			_poly([-154,-109,-44,-137,91,-94,43,-76,-46,-70,-98,-73,-80,-79,-116,-81,-98,-86,-133,-92,-117,-96],feathers,DARK,2.7)
			_poly([-154,-109,-44,-137,-83,-124,-120,-97],DARK)
			for i in 4:
				_line(-82+i*22,-109+i*2,-25+i*25,-73,DARK,1.8)
			return
		_line(-13,-3,-103,-107,DARK,2)
		_line(10,4,37,-100,DARK,2)
		_poly([-132,-114,20,-126,104,-93,-4,-80],Color("#7c9a9f"),DARK,2.6)
		_poly([-132,-114,20,-126,104,-93,-22,-105],Color("#73bcd0"),DARK,1.8)
		_poly([-87,-117,-62,-119,56,-98,25,-101],Color("#f0ece1"))
		_poly([-65,-118,-47,-120,77,-96,55,-98],RED)
		_line(-22,-104,20,-125,Color("#394950"),1.8)
		_line(-132,-114,20,-126,DARK,2.4)
		_line(20,-126,104,-93,DARK,2.4)
	elif which=="kite":
		_line(-1,-6,-48,-111,DARK,2)
		_line(-1,-6,31,-98,DARK,2)
		_poly([-113,-92,-22,-142,78,-112,-12,-83],Color("#f7d88e"),DARK,2)
		_poly([-113,-92,-22,-142,-19,-103],Color("#d46449"),DARK,1.5)
		_line(-113,-92,78,-112,DARK,2)
		_line(-22,-142,-12,-83,DARK,2)
		var shift=8*sin(clock*9.5)
		_poly([-113,-92,-142,-82+shift,-166,-96,-189,-91-shift,-211,-104],CLEAR,DARK,1.5)
		_poly([-155,-83+shift,-154,-96+shift,-145,-92+shift,-133,-96+shift,-135,-82+shift,-145,-88+shift],RED,DARK)

func _motor(which):
	if which=="none":return
	if f.boost:
		for j in range(10):
			var u=fposmod(j*.1+clock*1.93,1.0)
			_oval(-61-u*188,sin(u*14+j)*8,6+u*13,5+u*13,Color(1,1,1,.75-u*.72))
		if f.mode==2:
			for i in 12:
				var age=fposmod(clock*2.5+i*.38,1.0)
				var px=-88-160*age
				var py=sin(21*i)*54*age
				_line(px,py,px+12,py*.88,Color("#ffdd6e") if i%2 else WHITE,2.1)
		var plume=78+14*absf(sin(clock*33))
		_poly([-56,-6,-132,-7,-107,-5,-61-plume,4,-110,4,-126,12,-58,7],Color("#f79029"),Color("#d56922"))
		_poly([-57,-3,-89,-8,-116,2,-90,1,-103,5,-57,4],Color("#fff2ab"))
	_poly([-57,-8,-45,-5,-44,4,-57,8],Color("#586169"),DARK,2)
	if which=="jet":
		_poly([-49,-11,-13,-15,15,-8,15,9,-12,14,-48,10],Color("#92a3ae"),DARK,2.4)
		_line(-37,-10,-37,10,DARK,6)
		_oval(14,0,6,9,Color("#45525e"))
	elif which=="rocket" and f.mode==2:
		_poly([-55,-13,-5,-13,15,0,-5,13,-55,13],Color("#27677e"),DARK,2.2)
		for j in 3:
			var a=-46+j*14
			_poly([a,-12,a+6,-12,a-2,12,a-8,12],WHITE)
		_poly([-6,-18,18,0,-6,18],RED,DARK,2)
	elif which=="rocket":
		_poly([-39,-2,-51,-19,-36,-18,-21,-10],RED,DARK,2)
		_poly([-39,2,-51,19,-36,18,-21,10],RED,DARK,2)
		_poly([-47,-10,1,-10,22,0,1,10,-47,10],WHITE,DARK,2.2)
		_poly([0,-10,22,0,0,10],RED,DARK)
		_line(-32,-9,-32,9,RED,5)
	elif which=="soda":
		_poly([-47,-4,-33,-11,0,-11,5,0,0,10,-33,10,-47,4],Color("#8cc3bb"),DARK,2.1)
		_line(-19,-11,-19,10,RED,17)
		_line(-31,-7,-4,-7,WHITE,2)

func _payload(which):
	if which=="none":return
	if equip[3]=="meteor":
		_poly([-31,29,-17,12,16,15,28,30,7,51,-19,44],Color("#785247"),DARK,2.2)
		_poly([-13,15,-9,29,-17,34,-4,48],CLEAR,Color("#ffa34b"),4)
		return
	if equip[3] in ["anvil","diesel"]:
		_poly([-37,22,32,20,19,32,9,34,11,42,27,51,-22,50,-14,42,-15,36,-26,34],Color("#6f7a84"),DARK,2.4)
		return
	if equip[3] in ["potato","cornbag"]:
		_oval(-5,31,31,22,DARK)
		_oval(-5,31,28,20,Color("#d9ac73"))
		_line(-21,16,8,15,DARK,3)
		return
	if equip[3]=="brick":
		for i in 3:
			_box(-30,18+10*i,45,10,Color("#bd6c52"),DARK)
			_line(-21+8*i,18+10*i,-21+8*i,28+10*i,DARK,2)
		return
	match which:
		"rocket":
			_box(-30,17,50,24,Color("#b64434"),DARK,2.4)
			_line(-20,17,-20,41,WHITE,4)
			_line(11,17,11,41,WHITE,4)
			_line(-30,29,-42,35,DARK)
			_dot(-42,35,3+2*absf(sin(clock*21)),Color("#ffd460"))
		"umbrella":
			if f.vy<0:
				_line(-51,-6,-93,-125,DARK,3)
				_poly([-173,-95,-166,-128,-133,-150,-88,-160,-49,-154,-21,-136,-10,-112,-41,-122,-72,-113,-99,-115,-129,-102,-143,-108],RED,DARK,2.3)
				_poly([-131,-104,-129,-133,-108,-152,-90,-159,-100,-131,-91,-113],WHITE)
				_line(-91,-169,-88,-159,DARK,4)
			else:
				_poly([-47,7,-66,-12,-167,38,-110,35],RED,DARK,2)
				_line(-45,2,-169,39,DARK,2)
		"spring":
			_poly([-82,-2,-93,4,-81,9,-95,14,-82,18,-93,22,-81,26],CLEAR,DARK,3)
			_poly([-110,25,-69,25,-61,34,-113,35],Color("#ad6249"),DARK,2)
		"tank":
			_box(-27,18,40,26,Color("#8c9a60"),DARK,2)
			_box(-23,13,10,5,Color("#8c9a60"),DARK)
			_line(-22,21,6,41,DARK,2)
			_line(-22,41,6,21,DARK,2)

func _bird(n,x,y,w,cx,cy,mod=Color.WHITE):
	var im=birds[n]
	if im:
		var h=w*im.get_height()/im.get_width()
		draw_texture_rect(im,Rect2(x-w*cx,y-h*cy,w,h),false,mod)

func _others():
	for guest in f.companions:
		var x=_target_x(guest.x)
		var y=ground-guest.y*ppm-32
		var xc=clampf(x,75,1204)
		var yc=clampf(y,132,minf(ground-30,672))
		if x!=xc or y!=yc:
			var dir=Vector2(x-xc,y-yc).angle()
			_move_canvas(xc,yc,dir)
			_poly([14,0,-9,-12,-4,0,-9,12],Color("#c64142"),DARK)
		else:
			_move_canvas(x,y,-guest.angle,zoom)
			_bird(7,0,0,218,.44,.55,Color("#ecc5ffbf"))
		_reset()
		_text(guest.name,xc,yc-42,24,sky_ink,hand,1)

func _hero(u):
	var x=actor.x
	var y=actor.y
	var shade=Color(f.shade)
	if f.over and (f.x>=f.goal and f.next>=f.foes.size() or (f.act==2 and f.foes.size()>0 and f.next>=f.foes.size())):
		_move_canvas(x,y-26*absf(sin(f.crash*5)),0,zoom)
		_bird(0,0,0,166,.4,1.0,shade)
		_reset()
		for j in 17:
			var alpha=TAU*j/17
			var radius=95+180*f.crash
			_move_canvas(x+cos(alpha)*radius,y-160+sin(alpha)*radius+.5*f.crash*f.crash*230,alpha+f.crash*2)
			_box(-6,-4,17,7,[WHITE,RED,Color("#ffce52"),Color("#3a8b94")][j%4])
			_reset()
		return
	if f.over and f.get("soft",false):
		_touchdown(x,f.crash,shade)
		return
	if f.over:
		var a=smoothstep(0,.75,f.crash)
		var h=absf(sin(f.crash*13))*maxf(0,1-f.crash*2)*19
		_move_canvas(x,y-h,-.015,zoom)
		_bird(11,0,0,257,.44,.89,shade)
		_reset()
		for i in range(12):
			var xx=x+(1 if i%2 else -1)*(34+(i*19%63)*a*1.6)
			var yy=y-16-(i*41%82)*a
			_dot(xx,yy,(1-a)*18+1,Color(1,.99,.86,.92-.91*a))
		for i in range(3):
			_move_canvas(x+31+cos(clock*6+i*2.094)*44,y-62+sin(clock*6+i*2.094)*10,clock*5+i,.69)
			_poly([0,-19,5,-6,18,-8,8,3,13,16,0,9,-14,16,-8,2,-19,-7,-5,-6],Color("#ffdd45"),DARK)
		_reset()
		return
	if u<1:
		var angle=_slope(u)
		var p=actor+Vector2(0,-14*zoom).rotated(angle)
		_move_canvas(p.x,p.y,angle,zoom)
		_vehicle(f.gear[0])
		_reset()
		p+=Vector2(-13,-23 if f.gear[0]=="crate" else (-6 if f.gear[0]=="board" else -15)).rotated(angle)*zoom
		var stance=lerp_angle(angle+.04*sin(clock*16),-f.angle,smoothstep(.83,1.0,u))
		_move_canvas(p.x,p.y,stance,zoom)
		if f.gear[0]=="none":
			_bird(1+floori(clock*12)%4,0,29,176,.41,1,shade)
		else:
			_bird(0,0,0,150,.4,.974,shade)
		_reset()
		return
	if f.get("soft",false):
		_touchdown(x,0.0,shade)
		return
	_oval(x+5,ground+3,53,5,Color(.23,.18,.18,.22*(1-clampf(f.y/30.0,0,1))))
	var angle=-f.angle
	_move_canvas(x,y,angle,zoom)
	_wing(f.gear[1])
	var idx=7
	if f.get("stall",false) or f.vy< -9 and f.y<9:
		idx=8+floori(clock*9)%2
	elif clock<DATA.RAMP_TIME+.23 and f.angle>.34:
		idx=5
	elif fmod(clock,3.8)>.35 and fmod(clock,3.8)<.54:
		idx=6
	if idx<=7:
		_bird(idx,0,0,218 if idx==5 else 243,.46,.58,shade)
	else:
		_bird(idx,0,-6,214,.45,.54,shade)
	_payload(f.gear[3])
	var pos=actor+Vector2(-19,-3).rotated(angle)*zoom
	_move_canvas(pos.x,pos.y,angle,zoom)
	_motor(f.gear[2])
	_reset()
	if f.impact>0:
		var w=clampf(f.impact*2,0,1)
		for i in 15:
			var p=actor+Vector2.from_angle(i*TAU/15.0)*(104+_rand(i)*201*(1-w))
			_move_canvas(p.x,p.y,clock*12+i,w)
			_poly([0,-19,5,-6,18,-8,8,3,13,16,0,9,-14,16,-8,2,-19,-7,-5,-6],Color("#ffdd45"),DARK)
		_reset()

func _touchdown(x,t,shade):
	var settle=smoothstep(.03,.54,t)
	var lift=sin(PI*smoothstep(.19,.62,t))
	_oval(x,ground+1,49,6,Color(.22,.16,.12,.19))
	_move_canvas(x,ground-lift*13,-.04*(1-settle),zoom)
	if t<.24:
		_bird(16,0,0,242,.46,.91,shade)
	elif t<.38:
		_bird(14,0,0,197,.46,.92,shade)
	elif t<.52:
		_bird(12,0,0,175,.46,.94,shade)
	else:
		_bird(0,0,0,161,.46,.95,shade)
	_reset()
	for i in 8:
		var u=fposmod(clock*2.24+i*.126,1.0)
		var a=(1-u)*(1-settle)
		var y=ground-4-u*(9+14*_rand(i))
		var xx=x-41-u*(59+54*_rand(7+i))
		_oval(xx,y,7+7*u,4+4*u,Color(.99,.97,.86,.75*a))
		_line(xx-9,ground+3,xx+9,ground+2,Color(.29,.29,.21,.53*a),1.6)

func _hud_text(label,x,y,sz,col,font):
	var edge=Color("#142d4ac9") if col==WHITE else Color("#f3f5e878")
	draw_string_outline(font,Vector2(x,y),label,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,edge)
	_text(label,x,y,sz,col,font)

func _space_stamp():
	var t=clock-sky.entered
	if t<0 or t>=2.6:return
	var a=smoothstep(0,.18,t)*(1.0-smoothstep(1.95,2.6,t))
	var w=1.0+.22*exp(-t*5.0)*sin(13*t)
	var y=203 if card_time>=0 else 132
	_move_canvas(641,y-14*t,-.06,w)
	var title="KOSMOS!"
	var left=-.5*marker.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,51).x
	draw_string_outline(marker,Vector2(left,0),title,HORIZONTAL_ALIGNMENT_LEFT,-1,51,9,Color("#172846",a))
	_text(title,0,0,51,Color("#ffdd73",a),marker,1)
	for side in [-1,1]:
		_blit("spark",side*119-11,-33,22,29,Color(1,.93,.66,a))
	_reset()

func _spin_stamp():
	var seconds=f.get("spin_flash",0.0)
	if seconds<=0 or f.over:return
	var fade=smoothstep(0,.27,seconds)
	var t=1.15-seconds
	var label="360°!"
	var ypos=actor.y-116-31*t
	if (clock-sky.entered<2.6 or f.impact>0) and absf(actor.x-640)<200 and ypos<255:
		ypos=actor.y+138-18*t
	_move_canvas(actor.x+13,ypos,-.07,1.0+.14*sin(t*16)*exp(-t*5))
	var width=body.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x
	draw_string_outline(body,Vector2(-width*.5,0),label,HORIZONTAL_ALIGNMENT_LEFT,-1,36,8,Color(DARK,fade))
	_text(label,0,0,36,Color("#ffe98a",fade),body,1)
	var px=-width*.5-25
	draw_arc(Vector2(px,-13),12,-2.36,2.4,22,Color(DARK,fade),7,true)
	draw_arc(Vector2(px,-13),12,-2.36,2.4,22,Color("#ffe98a",fade),3,true)
	_poly([px-1,-12,px-6,1,px-16,-9],Color("#ffe98a",fade),Color(DARK,fade),2)
	var sparkle=1.0-smoothstep(.15,.55,t)
	if sparkle>0.0:
		for i in 3:
			var p=Vector2(12,-10)+Vector2.from_angle(-1.3+i*.72)*(43+t*39)
			_blit("spark",p.x-8,p.y-10,15,20,Color(1,.92,.53,sparkle))
	_reset()

# Podziałka co 10 m porusza się razem z wysokością. Kreski nikną na
# końcach, pozostawiając miejsce na przycisk pauzy i znacznik celu.
func _altimeter():
	var h=f.y
	if f.over or f.ramp<1 or h<=46:return
	var alpha=smoothstep(46,100,h)*smoothstep(DATA.RAMP_TIME,DATA.RAMP_TIME+.42,clock)
	var center=309.0
	for n in range(floori(h/10.0)-6,floori(h/10.0)+7):
		if n<0:continue
		var m=n*10
		var d=(h-m)*3.35
		var opacity=alpha*(1.0-smoothstep(117,182,absf(d)))
		if opacity<.01:continue
		var line=Vector2(1256,center+d)
		var whole=n%5==0
		var a=line-Vector2(25 if whole else 12,0)
		var tone=Color("#ffdd6c") if m==DATA.SPACE_HEIGHT else WHITE
		draw_line(a,line,Color(DARK,.63*opacity),5.0,true)
		draw_line(a,line,Color(tone,opacity),2.6 if whole else 1.8,true)
		if whole:
			var txt=str(m)
			var pos=a+Vector2(-body.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x-8,7)
			draw_string_outline(body,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,22,4,Color(DARK,.77*opacity))
			draw_string(body,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color(tone,opacity))
	_poly([1269,center-10,1251,center,1269,center+10],Color("#ffd35d",alpha),Color(DARK,alpha),2.2)

func _hud():
	_altimeter()
	var v=f.get("speed",Vector2(f.vx,f.vy).length())*3.6 if !f.over else 0
	var text=sky_ink
	_move_canvas(34,30,-.036)
	var meters=_m(absf(f.x)).split(" ")
	if f.x<=-.5:meters[0]="-"+meters[0]
	_hud_text(meters[0],0,46,51,text,marker)
	var w=marker.get_string_size(meters[0],HORIZONTAL_ALIGNMENT_LEFT,-1,51).x
	_hud_text(meters[1],w+7,49,39,text,hand)
	_poly([-3,56,36,53,141,55,50,57,0,60],text)
	var shown_h=floori(f.y)
	if not enemy.is_empty() and f.y>enemy.h and shown_h==enemy.h:shown_h+=1
	var height_label="Głębokość   %.1f m" % -f.y if f.y<0 else "Wysokość   "+_m(shown_h)
	_hud_text(height_label,1,88,28,text,hand)
	var row=119
	if f.get("hud_level",0)>0 and f.ramp>=1 and !f.over:
		_hud_text("Pion   %+.1f m/s"%f.vy,1,row,24,text,hand)
		row+=27
		if !f.get("submerged",false) and !f.soft:
			_hud_text("Opór   %.1f%%/s"%f.get("drag_pct",0.0),1,row,24,text,hand)
			row+=27
	if f.gear[1]=="fan" and !f.over:
		var charge=clampf(f.get("rotor_fuel",1.0),0,1)
		_hud_text("Wirnik",1,row,24,text,hand)
		_box(69,row-13,101,12,Color("#fff6dd"),DARK,2)
		if charge>0:_box(71,row-11,97*charge,8,RED if charge<.2 else Color("#297b74"))
		row+=28
	if f.get("series",false):
		_hud_text("Trafienia   %d / %d"%[f.next,f.foes.size()],1,row,26,text,hand)
		row+=31
	if f.get("spins",0)>0:
		# Trwałe oznaczenie wyniku, także po zniknięciu animacji obok pilota.
		_dot(14,row-8,15,DARK,WHITE,1.5)
		draw_arc(Vector2(14,row-8),9,-2.36,2.4,22,Color("#ffe98a"),2.4,true)
		_poly([13,row-8,9,row+3,3,row-5],Color("#ffe98a"))
		_hud_text("360°  ×%d"%f.spins,38,row+1,26,text,body)
	_reset()
	marker_x=-1.0
	_goal_card()
	_space_stamp()
	_spin_stamp()
	if f.ramp<1 and f.get("active_car",false):
		_move_canvas(644,132)
		_poly([-174,-30,162,-33,165,33,-175,31],Color("#fff6e2"),Color("#62584a"))
		_box(-146,7,293,14,Color("#d3cbc3"))
		_box(53,7,94,14,Color("#5eb375"))
		_box(-146,7,293,14,CLEAR,DARK)
		_box(-148+293*f.ramp,1,6,25,Color("#e96250"),DARK)
		var kick=f.get("kicked",false)
		_text(("Wybicie!" if kick else "E  ·  Wybij się na zielonym"),0,-3,26,Color("#136532") if f.ramp>=.68 else DARK,hand,1)
		_reset()
	if f.impact>0 and !f.over:
		_move_canvas(635,151,-.07,1+(f.impact*.2))
		draw_string_outline(marker,Vector2(-67,0),"TRAFIONY!",HORIZONTAL_ALIGNMENT_LEFT,-1,38,7,DARK)
		_text("TRAFIONY!",-67,0,38,Color("#ffe584"),marker)
		_reset()
	# Czerwona strefa zaczyna się przy limicie założonych skrzydeł.
	# Skala zależy od sprzętu, więc nie przeskakuje w trakcie rozpędzania.
	_move_canvas(1280,800)
	_poly([-316,8,-306,-54,-262,-85,-158,-101,-102,-138,15,-149,15,12],Color("#ac9272"),DARK,3.8)
	_poly([-308,10,-300,-49,-260,-79,-149,-93,-99,-132,14,-141,14,9],Color("#e9e1d1"),Color("#7f7766"))
	_line(-289,-32,-178,-36,Color("#afa487"))
	var mode=f.get("mode",0)
	var fuel_title=["Bez napędu","Paliwo","Fajerwerki","Impulsy"][mode]
	_text(fuel_title,-234,-50,22 if mode in [0,2] else 25,DARK,hand,1)
	if mode==0:
		_poly([-278,-25,-264,-35,-268,-23,-244,-25,-276,-10,-275,-20,-284,-19],CLEAR,Color("#6b6458"),2)
		_line(-283,-14,-244,-37,RED,3.8)
	elif mode==3:
		_text("× "+str(f.get("charges",0)),-186,-13,28,DARK,body,2)
		for j in 3:
			var tx=-284+13*j
			_poly([tx,-37,tx+9,-25,tx,-13],CLEAR,RED if f.get("charges",0)>0 else DARK,4)
	else:
		if mode==2:
			_poly([-295,-51,-300,-63,-291,-59,-285,-69,-282,-54],RED,DARK,1.3)
		else:
			_dot(-280,-55,5,Color("#448d97"),DARK)
	for i in range(10 if mode==1 or mode==2 else 0):
		var a=-287+11*i
		_box(a,-35,11,21,Color("#f9f0d7"))
		var ratio=clampf(float(f.fuel)*10-i,0,1)
		if ratio>0:
			_box(a,-35,11*ratio,21,Color("#c04a38") if f.fuel<.25 else Color("#448d97"))
		_box(a,-35,11,21,CLEAR,DARK,1.3)
	_reset()
	_dot(1184,722,87,Color("#5a5d63"),DARK,3)
	_dot(1184,722,80,Color("#cbc6b3"),DARK)
	_dot(1184,722,73,Color("#faf1d8"),DARK,2)
	var redline=maxf(1.0,f.get("cap",50.0)*3.6)
	var dial_max=maxf(120.0,ceilf(redline*1.35/40)*40)
	var limit_angle=PI*(-.68+1.36*redline/dial_max)
	var over_limit=v>redline
	draw_arc(Vector2(1184,722),62,limit_angle-PI/2,.18*PI,48,Color("#f5b5a4"),12,true)
	draw_arc(Vector2(1184,722),68,limit_angle-PI/2,.18*PI,48,Color("#bd382e"),3,true)
	for j in 25:
		var a=(-.68+j/24.0*1.36)*PI
		var d=Vector2(sin(a),-cos(a))
		draw_line(Vector2(1184,722)+d*68,Vector2(1184,722)+d*(54 if j%6==0 else 61),RED if a>=limit_angle else DARK,3 if j%6==0 else 1.65,true)
		if j%6==0:
			_text(int(j*dial_max/24.0),1184+43*d.x,728+43*d.y,16,DARK,body,1)
	_move_canvas(1184,722,(-.68+clampf(v/dial_max,0,1)*1.36)*PI)
	_poly([-3,10,0,-62,4,10],Color("#be352e"),Color("#94372b"),1.4)
	_reset()
	_dot(1184,722,5,DARK)
	_box(1142,752,84,26,Color("#a62d20") if over_limit else Color("#313943"),Color("#605c4b"))
	_text("%d km/h"%roundi(v),1184,772,19,WHITE,body,1)
	for j in [1103,1265]:
		_dot(j,789,4,Color("#967e60"),DARK)
		_line(j-2,791,j+2,787,DARK)
	_attitude()
	if clock<5.4 and !f.over and (marker_x<0 or marker_x>775):
		var action=["","     Spacja   przytrzymaj","     Spacja   odpal raz","     Spacja   jeden impuls"][mode]
		var caption="A / D   kąt lotu  ·  przytrzymaj do 360°      S   wyrównaj"+action
		var alpha=1-smoothstep(4.5,5.4,clock)
		var width=hand.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x
		_move_canvas(28,671 if attached else 736,-.025)
		_poly([-8,-8,width+42,-14,width+34,36,-9,42],Color(1,.985,.91,.92*alpha))
		_text(caption,width*.5+14,23,25,Color(DARK,alpha),hand,1)
		_reset()
	elif !f.over and !attached and (marker_x<0 or marker_x>315):
		_move_canvas(36,770,-.032)
		_hud_text(zone,0,0,33,DARK if f.y<1450 and polar<.35 else WHITE,hand)
		_reset()

func _enemy_tint(foe):
	match foe.name:
		"Baron Kieł": return Color("#b7e5ff")
		"Król Lodowca": return Color("#ffd5be")
	return Color.WHITE

# Portret jest wycinkiem tej samej tekstury, która stoi na trasie.
# Współrzędne w oryginalnym rysunku 260 × 320, osobne kadry dla twarzy.
func _portrait(foe):
	var idx=foe.index
	var face_y=[103,116,124,111,118,123,122,120][idx]
	var r=[102,114,115,117,112,111,111,118][idx]
	var points=PackedVector2Array()
	var uvs=PackedVector2Array()
	for i in 64:
		var dir=Vector2.from_angle(i*TAU/64.0)
		points.append(dir*46)
		uvs.append((Vector2(130,face_y)+dir*minf(r,face_y))/Vector2(260,320))
	draw_polygon(points,PackedColorArray([_enemy_tint(foe)]),uvs,art["enemy"+str(idx)])

# Karta z siłą i pułapem wyprzedza spotkanie. Na wysokości dodajemy zapas na
# nurkowanie. Raz znalezionego celu nie tracimy po zwolnieniu ani minięciu.
func _warning_distance(foe):
	var base=DATA.radar_distance(foe)
	var extra=maxf(0.0,f.y-foe.h)
	return maxf(base,maxf(absf(f.vx)*dist_scale*11.0,extra*1.65))

func _pin_position(world_x:float) -> Vector2:
	var d=_boss_x(world_x)-origin
	var room=1207.0-origin if d>0 else origin-73.0
	var near=minf(room*.62,402.0)
	var offset=absf(d)
	if offset>near:
		var sweep=room-near
		var beyond=offset-near
		var bend=minf(78.0,sweep*.42)
		var span=maxf(1,absf(_boss_x(f.x+warning_range)-origin)-near)
		var u=clampf(beyond/span,0,1)
		# Przy dalekich celach zostawiamy dużo miejsca na ruch portretu.
		offset=near+bend*(1-exp(-beyond/bend))+(sweep-bend)*sqrt(u)*smoothstep(0,.15,u)
	var x=origin+signf(d)*offset
	var y=729.0-137.0*smoothstep(730,875,x)-38.0*smoothstep(958,1120,x)
	if attached:y=minf(y,650.0)
	return Vector2(x,y)

func _encounter(dx,reveal):
	var low=f.y<=enemy.h
	var strong=f.power>=enemy.power
	var side=signf(dx)
	if side!=0 and target_side!=0 and side!=target_side:passed_time=clock
	if side!=0:target_side=side
	if dx*f.vx>0:passed_time=-1.0
	var missed=passed_time>=0
	var green=Color("#18745d")
	var danger=Color("#af392e")
	var rim=green if low and strong and not missed else danger
	var incoming=clampf(1.0-absf(dx)/warning_range,0,1)
	var pin=_pin_position(enemy.x)
	marker_x=pin.x
	var full_power=maxf(1,enemy.get("full_power",enemy.power))
	var remaining=clampf(enemy.power/full_power,0,1)
	# Dane zostają w stałym miejscu, żeby dało się je odczytać nawet
	# w ostatnich metrach, gdy portret przejeżdża przez cały ekran.
	_move_canvas(640,50-112*(1-reveal),-.012)
	_poly([-190,-32,191,-32,184,39,101,43,94,40,-160,45,-183,41],Color("#26344942"))
	_poly([-193,-36,189,-38,183,34,101,38,92,35,-157,40,-187,36],Color("#fff6dd"),DARK,2.1)
	_text(enemy.name,0,-6,32,DARK,hand,1)
	_line(-159,2,159,0,Color("#cfbba0"),1.4)
	if missed:
		_text("Cel za tobą!  Zawróć",0,28,25,danger,hand,1)
	else:
		_text("Siła  %d / %d"%[int(f.power),int(enemy.power)],-83,27,23,green if strong else danger,body,1)
		_line(-4,7,-4,30,Color("#cfbba0"),1.5)
		var aim="Do "+_m(enemy.h) if low else "Zniż o "+_m(ceili(f.y-enemy.h))
		_text(aim,74,27,22,green if low else danger,body,1)
		if !low:_poly([149,10,156,10,156,18,162,18,152,29,142,18,149,18],danger)
	_reset()
	# Wskazówka celuje w najbliższy punkt strefy trafienia, także po jej minięciu
	# i podczas lotu wysoko nad ziemią.
	var angle=atan2((f.y-clampf(f.y,0.0,enemy.h))*ppm,dx*scale_x/dist_scale)
	if dx==0.0 and low:angle=-PI*.5
	var pulse=1.0+.026*sin(clock*12)*smoothstep(.72,1.0,incoming)
	var close=1.0-smoothstep(65.0,138.0,pin.distance_to(actor))
	if attached:
		pin.y-=112.0*close
	else:
		pin.y+=15.0*close
	var size=lerpf(.73,.86,reveal)*pulse*(1.0-.24*close)
	_move_canvas(pin.x,pin.y,0,size)
	_dot(2,4,58,Color("#253a4855"))
	_dot(0,0,58,WHITE,DARK,2.7)
	_dot(0,0,53,rim)
	_dot(0,0,46,Color("#bedee5"))
	_portrait(enemy)
	draw_arc(Vector2.ZERO,46,0,TAU,65,DARK,1.65,true)
	if incoming>.002:
		draw_arc(Vector2.ZERO,55,-PI*.5,-PI*.5+TAU*incoming,70,Color("#ffcc51"),4.0,true)
	if remaining<1.0:
		# Wyrwa w pierścieniu oznacza siłę odebraną w poprzednich lotach.
		var hole=PI*(1.0-remaining)
		draw_arc(Vector2.ZERO,50,-PI*.5-hole,-PI*.5+hole,48,Color("#453b39"),6,true)
	_poly([-46,19,45,17,43,48,-42,49],DARK,WHITE,1.9)
	_text("%d m"%ceili(absf(dx)),0,43,27,WHITE,marker,1)
	_move_canvas(pin.x,pin.y,angle,size)
	_poly([52,-16,82,0,52,16,58,0],Color("#ffdd6d"),DARK,3.8)
	_reset()

func _goal_card():
	var duel=f.get("duel",false)
	var has_enemy=not enemy.is_empty() and not duel
	var distance=(enemy.x if has_enemy else f.goal)-f.x
	var indefinite=duel or (!has_enemy and f.act==2)
	var number=f.next if has_enemy else f.foes.size()+1
	if number!=card_id:
		card_id=number
		card_time=-1.0
		passed_time=-1.0
		target_side=0.0
	if not indefinite and (f.ramp<1 or f.over):return
	if has_enemy:
		# Portret jest aktywny od samego wybicia. Próg odległości dotyczy
		# wyłącznie rozwinięcia karty u góry. Skala śledzenia jest stała,
		# aby ani hamowanie, ani wejście w zasięg nie przestawiały kółka.
		if card_time<0:
			var reach=_warning_distance(enemy)
			if target_side==0:
				warning_range=maxf(reach,absf(distance))
				target_side=signf(distance)
				passed_time=clock if distance<0 and f.vx>=0 else -1.0
			if distance<=reach:card_time=clock
		var reveal=0.0 if card_time<0 else smoothstep(0,.21,clock-card_time)
		_encounter(distance,reveal)
		return
	if f.get("submerged",false):return
	if card_time<0:
		if not indefinite and distance>clampf(absf(f.vx)*dist_scale*5.0,110.0,350.0):return
		card_time=clock
	var reveal=smoothstep(.0,.28,clock-card_time)
	var who="Antarktyda" if f.act==2 else "Oaza"
	_move_canvas(644,-110*(1-reveal),-.015)
	_poly([-194,-10,197,-9,189,86,180,90,178,86,163,91,-181,88,-190,81],Color("#25232b38"))
	_poly([-199,-11,193,-11,186,81,161,80,155,84,151,82,-188,86,-196,79],Color("#fffae9f4"),Color("#62584a"),1.25)
	_poly([-196,-10,-180,35,-164,27,-149,35,-151,-10],Color("#b7493e"),Color("#93483d"))
	_text("Pojedynek na dystans" if duel else who+"   ·   "+_m(distance),7,36,29,DARK,hand,1)
	_line(-162,47,153,46,Color("#a2937f"),1.1)
	_text("Jak najdalej!" if duel else "Cel lotu",0,72,21,DARK,body,1)
	_reset()

func _attitude():
	# Side-view pitch. The small blue marker is the requested trim, the
	# two-colour pointer follows the actual beak without any display lag.
	var x=914.0
	var y=724.0
	var in_air=f.ramp>=1 and !f.over and !f.get("soft",false)
	var pitch=wrapf(f.angle,-PI,PI) if in_air else 0.0
	var trim=wrapf(f.get("trim",pitch),-PI,PI) if in_air else 0.0
	var stall=in_air and f.get("stall",false)
	var rim=Color("#b93b2f") if stall else Color("#646363")
	_poly([855,810,860,751,962,743,976,742,992,806],Color("#ab9170"),DARK,3.8)
	_poly([862,808,865,755,954,750,969,749,983,808],Color("#e9e1d1"))
	_dot(x,y,55,rim,DARK,3.2)
	_dot(x,y,48,Color("#dfcdac"),DARK,2.1)
	var half=PackedVector2Array()
	for i in 27:half.append(Vector2(x,y)+Vector2.from_angle(PI*(1+i/26.0))*46.8)
	draw_colored_polygon(half,Color("#c1e2ea"))
	_line(x-45,y,x+45,y,Color("#52625f"),1.8)
	for i in range(12):
		var direction=Vector2.from_angle(i*PI/12)
		for j in [-1,1]:
			var inner=39 if i%2==0 else 42
			draw_line(Vector2(x,y)+direction*j*46,Vector2(x,y)+direction*j*inner,DARK,1.8,true)
	_move_canvas(x,y,-trim)
	_poly([39,0,48,-5,48,5],Color("#3688ac"),DARK,1.3)
	_move_canvas(x,y,-pitch)
	_poly([-29,-3,21,-3,20,-7,37,0,20,7,21,3,-29,3],Color("#fff6e3"),DARK,2.5)
	_poly([4,-2,23,-2,22,-5,34,0,23,5,23,2,4,2],Color("#b54236"))
	_reset()
	_dot(x,y,4.7,DARK)
	_box(x-27,y+42,54,26,DARK,Color("#605c4b"))
	_text("%d°"%roundi(rad_to_deg(trim)),x,y+62,20,WHITE,body,1)
	if stall:
		_move_canvas(1094,598-145*smoothstep(762,850,marker_x),-.028)
		_poly([-167,-26,157,-22,153,25,-171,20],Color("#b73828"),DARK,2.5)
		_text("Przeciągnięcie!    S   wyrównaj",-8,8,26,WHITE,hand,1)
		_reset()

# The vector drawings are rasterized only at startup. No extra asset files or add-ons.
func _svg(key:String,w:int,h:int,paths:String,sz:float=1.6):
	var src='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><g stroke="#31343b" fill="none" stroke-width="2" stroke-linejoin="round" stroke-linecap="round">%s</g></svg>'%[w,h,w,h,paths]
	var im=Image.new()
	if key.begins_with("enemy"):sz=3.0
	if im.load_svg_from_string(src,sz)!=OK:
		push_warning("Brak rysunku "+key)
		return
	art[key]=ImageTexture.create_from_image(im)

func _landmark_art():
	_svg("poplar",110,220,"""
	<path d="M47 215L52 90L61 89L66 216Z" fill="#946449" stroke="#674d3a" stroke-width="3"/>
	<path d="M46 177Q1 168 17 130Q-8 103 20 85Q6 58 32 41Q31 9 53 5Q76 1 77 40Q99 47 89 79Q113 102 95 125Q109 157 73 173Z" fill="#759c52" stroke="#45704f" stroke-width="3"/>
	<path d="M20 88Q9 63 34 44Q31 13 52 6Q69 5 76 37Q65 26 54 46Q39 53 44 74Q32 92 44 106Q22 94 20 119Q5 104 20 88Z" fill="#aec95c" stroke="none"/>
	<path d="M17 130Q39 163 58 121Q89 121 77 85L91 91Q106 105 93 127Q106 153 72 172L45 175Q10 169 17 130Z" fill="#477655" stroke="none"/>
	<path d="M57 183L53 72M54 129L33 109M57 150L79 128M53 94L66 79" stroke="#405c45" stroke-width="4"/>
	""")
	_svg("cloud",342,156,"""
	<path d="M7 111Q14 91 51 94C50 66 69 49 95 57Q112 27 156 36C182 -18 266 6 265 59Q294 51 306 81C340 74 350 108 319 113C294 123 269 117 255 124Q216 142 189 127Q158 139 114 119C92 126 36 113 9 113Z" fill="#fffffa" stroke="none"/>
	<path d="M9 108Q35 99 52 106Q58 91 71 93Q76 108 105 109Q130 94 152 114Q184 108 192 116Q222 102 243 107Q252 85 268 86Q260 89 257 98Q299 106 317 97L336 100Q331 124 261 121Q220 145 187 128Q159 138 111 119Q73 126 9 113Z" fill="#dbe4ef" stroke="none"/>
	<path d="M9 112Q15 91 51 94C50 66 69 49 95 57Q112 27 156 36C182 -18 266 6 265 59Q294 51 306 81C340 74 350 108 319 113M265 59Q265 73 250 74M90 56Q102 56 103 66M118 120Q159 140 189 127Q223 145 259 122" stroke="#688494" stroke-width="1.5"/>
	""")
	_svg("barn",213,154,"""
	<path d="M11 144V84L45 31L147 22L191 76V140Z" fill="#ac5841" stroke="#81483b"/>
	<path d="M5 87L51 28L151 21L108 80Z" fill="#52616e" stroke="#3b4554"/>
	<path d="M103 144V83L151 21L194 77V143Z" fill="#dd785b" stroke="#81493a"/>
	<path d="M97 86L114 42L149 15L182 38L200 80L192 81L176 45L149 24L120 50L104 86Z" fill="#fff3cd" stroke="#735847" stroke-width="2.4"/>
	<path d="M125 141V94H169V141ZM138 75V55H157V75Z" fill="#834035" stroke="#fff1d2" stroke-width="4"/>
	<path d="M126 140L168 96M126 96L168 140" stroke="#fff1d2" stroke-width="4"/>
	<path d="M26 105H38V122H26ZM51 105H63V122H51ZM76 105H88V122H76Z" fill="#5b4e43" stroke="#ffc28e" stroke-width="3"/>
	""")
	_svg("mill",139,205,"""
	<path d="M11 193L34 44L98 44L121 191Z" fill="#eee2be" stroke="#6b654e" stroke-width="3"/>
	<path d="M80 44H98L121 191L82 193Z" stroke="none" fill="#ccbd96"/>
	<path d="M24 50L49 11L67 5L101 26L114 49Z" fill="#b64534" stroke="#834635" stroke-width="3"/>
	<path d="M8 131H122V143H8ZM43 193L42 162Q60 145 77 161V193Z" fill="#885c45" stroke="#624e44" stroke-width="2.5"/>
	<path d="M53 94H68V116H53Z" fill="#788893" stroke="#54463e"/>
	<path d="M54 105H67M61 94V116M49 172V189M70 172V189" stroke="#fff3df"/>
	""")
	_svg("sail",46,177,"""
	<path d="M24 174L23 10" stroke="#665348" stroke-width="7"/>
	<path d="M23 140L24 5L2 6L5 132Z" fill="#fffae5" stroke="#85604b"/>
	<path d="M3 19H22M5 117H22" stroke="#c75c43" stroke-width="9"/>
	<path d="M27 130L42 116V3L26 7Z" fill="#ddd5be" stroke="#85604b"/>
	<path d="M26 28L41 23M26 53L40 46M26 78L41 71M26 103L41 96" stroke="#927458"/>
	""")
	_svg("lighthouse",116,202,"""
	<path d="M26 194L37 53H75L89 194Z" fill="#f3f0e2" stroke="#42565c" stroke-width="3"/>
	<path d="M35 83L78 80L81 117L32 119ZM29 155L84 150L89 192L26 194Z" stroke="none" fill="#c75d4e"/>
	<path d="M65 53L75 53L89 194L69 194Z" stroke="none" fill="#52515b" opacity=".22"/>
	<path d="M29 48H85V59H29ZM41 24H72V50H41Z" fill="#525665"/>
	<path d="M36 23L57 8L79 23Z" fill="#c9583f"/>
	<path d="M48 30H65V42H48Z" fill="#fff5a2" stroke="none"/>
	<path d="M49 72V79M49 131V143M49 174V193" stroke="#454e61" stroke-width="9"/>
	<path d="M3 196L13 176L29 168L47 179L57 195M58 195L79 181L95 184L106 196" fill="#808b9d" stroke="#53606c"/>
	""")
	_svg("yacht",162,177,"""
	<path d="M81 160L82 14" stroke="#594d42" stroke-width="4"/>
	<path d="M82 34L22 133L78 134Z" fill="#f7e6bf" stroke="#705a4d"/>
	<path d="M85 17Q119 67 138 132L87 134Z" fill="#fff9e8" stroke="#705a4d"/>
	<path d="M85 61L102 52L119 87L86 106ZM82 13L46 8L82 29Z" fill="#c55842" stroke="none"/>
	<path d="M8 142H151L119 165H32Z" fill="#a06e53" stroke="#604535"/>
	<path d="M13 146H141" stroke="#fff6d7" stroke-width="4"/>
	""")
	_svg("palm",176,250,"""
	<path d="M51 235Q95 162 95 67L109 64Q113 165 83 234Z" fill="#997053" stroke="#714b38" stroke-width="3"/>
	<path d="M63 214L87 206M78 178L99 168M88 141L104 134M95 111L106 104" stroke="#694832" stroke-width="4"/>
	<path d="M101 68Q30 106 14 63L41 65L27 57Q45 50 88 60Q63 37 25 40Q61 2 96 48Q94 11 133 5Q111 29 109 55Q150 25 168 65L156 63L161 71L108 67Q167 84 139 131L129 112L128 117Q110 96 101 68Z" fill="#618953" stroke="#416644" stroke-width="3"/>
	<path d="M14 63Q60 68 98 62Q105 67 139 131Q143 88 124 82Q107 64 159 69L128 57Q95 65 64 49L84 63L14 63Z" fill="#437155" stroke="none"/>
	<circle cx="92" cy="72" r="13" fill="#a67349" stroke="#5d4839"/><circle cx="111" cy="76" r="12" fill="#c48b51" stroke="#704934"/>
	""")
	_svg("cactus",170,210,"""
	<path d="M66 197L66 147Q12 136 14 82 Q16 58 34 66 Q42 70 40 95Q42 117 64 118L62 30Q64 5 83 8Q104 10 101 33L99 92Q127 91 126 65Q122 38 138 40Q155 39 154 65Q153 122 101 120V196Z" fill="#6ba77a" stroke="#436b52" stroke-width="4"/>
	<path d="M91 18L88 192M136 106L154 68M21 112Q45 143 71 135" stroke="#46806a" stroke-width="7"/>
	<path d="M70 30V111M70 152V181M129 54L129 72" stroke="#9dca84" stroke-width="5"/>
	<path d="M57 37L74 44M100 77L113 69M98 146L112 139M54 101L62 95M143 79L161 70M76 120L91 126M83 146L82 161M17 81L3 75" stroke="#35584a" stroke-width="3"/>
	<path d="M81 12Q58 -4 73 4 Q80 -3 90 9 L94 1 L101 9 L90 15Z" fill="#ee7354" stroke="#b85145" stroke-width="1.3"/>
	""")
	_svg("ice",320,200,"""
	<path d="M4 175L35 130L44 43L105 67L135 21L178 34L212 13L246 114L269 92L302 126L314 171Z" fill="#def1f6" stroke="#6288a6"/>
	<path d="M4 175L35 130L44 43L50 115L70 135L63 97L111 124L117 82L140 167L172 78L182 143L210 12L249 124L269 92L267 127L311 169Z" fill="#9cc8e4" stroke="none"/>
	<path d="M103 66L128 111L134 26L176 35L157 60L155 117L145 68L136 126ZM212 15L226 113L238 66L249 114L237 123Z" fill="#fff" stroke="none"/>
	<path d="M12 170L87 163L314 164" stroke="#5581a6" stroke-width="7"/>
	""")
func _characters():
	var eyes="""
	<path d="M66 103Q70 91 114 105L134 116L153 103Q188 83 200 104Q210 155 167 144L133 132Q103 155 81 140Z" fill="#fcf7e7"/>
	<ellipse cx="104" cy="123" rx="8" ry="12" fill="#1e2526"/><ellipse cx="156" cy="121" rx="8.5" ry="13" fill="#1e2526"/>
	<path d="M58 90L129 112M129 112L199 81" stroke-width="10"/>
	"""
	_svg("enemy0",260,320,"""
	<path d="M108 313L115 200L134 196L137 318Z" fill="#ad6945"/>
	<path d="M99 164L4 188L22 235L59 229L66 221L71 238L90 297L101 282L114 304L135 288L152 299L172 278L188 288L178 211L242 225L248 184L159 165Z" fill="#617798"/>
	<path d="M75 199L48 210M176 198L213 214M121 190L126 278" stroke="#384358" stroke-width="6"/>
	<circle cx="115" cy="220" r="6" fill="#eac071"/><circle cx="121" cy="258" r="5" fill="#eac071"/>
	<path d="M114 121L71 176L104 191L132 169L157 191L180 180L244 160L232 146L257 129L154 148Z" fill="#c94c37"/>
	<path d="M71 66L61 148L82 140Q139 187 169 135L190 141L183 105L222 119L192 68L182 25L122 16L74 43L46 110L71 87L53 125L83 105Z" fill="#edb34e"/>
	<path d="M64 74Q59 155 120 161Q189 171 186 75Z" fill="#eece92"/>
	<path d="M80 120Q115 148 156 125M95 126L90 134M111 132L108 145M135 130L137 143" stroke-width="5"/>
	<path d="M70 90L114 106M94 111L103 93M142 102L171 85M147 87L166 107" stroke-width="6"/>
	<path d="M34 77Q118 40 234 64C260 83 179 78 165 70Q95 75 54 100Q2 97 34 77Z" fill="#d49031"/>
	<path d="M73 72L84 21L103 12L119 18L127 6L167 8L196 64Q127 48 73 72Z" fill="#f3bf52"/>
	<path d="M79 57Q127 34 187 48L195 64Q131 51 74 75Z" fill="#9c4938"/>
	<path d="M7 219L23 208L3 201L16 197L22 226L4 230L11 225ZM235 197L255 202L248 210L256 215L237 218Z" fill="#eac267"/>
	""")
	_svg("enemy1",260,320,"""
	<path d="M30 313L62 65H202L231 311Z" fill="#efdfaa"/>
	<path d="M173 69L204 84L228 310L194 310Z" stroke="none" fill="#9e684e" opacity=".45"/>
	<path d="M54 227H107V304H49ZM159 222H217V305H166Z" fill="#995731"/>
	<path d="M47 302L111 234M54 232L110 308M166 300L216 234M168 225L217 296" stroke="#ead294" stroke-width="9"/>
	<path d="M30 95L70 27L127 4L198 29L228 95L147 66L61 83Z" fill="#be5440"/>
	<path d="M34 91L65 82L78 53L121 27L128 7" stroke-width="7" stroke="#753529"/>
	<path d="M39 201H225V222H36Z" fill="#965a3d"/>
	<path d="M97 171Q127 154 163 173Q161 202 130 201Q105 201 97 171Z" fill="#4a3030"/>
	"""+eyes)
	_svg("enemy2",260,320,"""
	<path d="M88 128L67 235L22 314L68 296L74 316L102 283L125 312L147 290L174 309L173 294L247 312L194 254L179 124Z" fill="#8a6148"/>
	<path d="M69 238L111 188L105 273L73 301M178 233L154 270L165 282L142 273M208 284L191 269L183 231" stroke="#593e32" stroke-width="10"/>
	<path d="M78 167L33 148L16 101L10 141L28 181L69 209M183 209L238 162L248 126L220 156L194 162L143 163Z" fill="#975f40"/>
	<path d="M69 66L83 190L178 186L202 87Z" fill="#c38a55"/>
	<path d="M42 126C-10 95 14 43 47 45Q73 -5 109 33Q160 -30 194 40C260 30 249 97 230 104Q245 151 188 130L166 72L131 106L94 78L68 147Z" fill="#537e55"/>
	<path d="M43 72Q56 24 96 53Q156 3 199 58Q218 43 236 77Q221 14 194 40Q160 -30 109 33Q73 -5 47 45Q20 41 16 84Z" fill="#8eaf51" stroke="none"/>
	<path d="M61 133Q90 185 128 157Q170 174 192 137Q215 208 172 217L173 194L126 260L112 224L102 236L62 189L80 195Z" fill="#aecb85"/>
	<path d="M115 183L130 171L155 181L130 196Z" fill="#5b3e31"/>
	"""+eyes+"""<path d="M128 121L81 163L148 150Z" fill="#9d593c"/>""")
	_svg("enemy3",260,320,"""
	<path d="M143 225L144 294L95 310L163 314L174 246M90 210L78 281L20 299L101 304L119 257Z" fill="#ffb452"/>
	<path d="M157 235L242 159L224 220L201 233L234 244L174 264Z" fill="#3c444b"/>
	<path d="M65 138Q44 168 39 210Q43 261 117 270Q184 285 199 210C221 164 203 135 199 116C206 61 176 49 143 45Q62 44 65 138Z" fill="#fcf9eb"/>
	<path d="M143 176Q207 161 222 201Q208 266 163 247Q124 224 143 176Z" fill="#a5adbf"/>
	<path d="M71 175Q97 206 148 199Q162 224 215 204L210 188L248 194L241 163L215 154L199 176L88 158Z" fill="#c74633"/>
	<path d="M60 121Q2 135 6 172Q23 148 110 169L126 141Z" fill="#efa645"/>
	<path d="M35 88L15 34Q90 57 116 6Q157 28 233 12L217 88Q154 68 35 88Z" fill="#33384c"/>
	<path d="M52 73L197 67M105 44L141 55M109 56L141 36" stroke="#ffe597" stroke-width="9"/>
	<ellipse cx="91" cy="104" rx="12" ry="17" fill="#151d2b"/>
	<path d="M58 91L114 115M111 79L191 136" stroke-width="9"/>
	<path d="M130 90Q175 74 183 97Q175 146 135 138Q128 113 130 90Z" fill="#33384c"/>
	""")
	_svg("enemy4",260,320,"""
	<path d="M43 260Q-17 248 21 164Q42 150 42 195Q26 218 67 219Q107 194 34 95Q30 24 112 13Q221 -10 217 95Q149 210 184 218Q227 236 221 162Q209 139 234 144C272 145 252 265 211 269Q265 285 227 312Q217 273 193 297Q134 315 143 272Q103 248 95 307Q60 312 51 290Q19 275 17 311Q-7 277 43 260Z" fill="#884c83"/>
	<path d="M32 261Q15 263 13 235M166 223Q200 253 226 226M96 204Q134 184 171 202M57 77Q99 -10 164 41" stroke="#d690af" stroke-width="12"/>
	<path d="M94 178Q126 210 168 174Q126 275 94 178Z" fill="#432639"/>
	<path d="M96 179L112 201L115 183M152 183L155 202L164 175" fill="#ffefd7"/>
	<path d="M3 304Q38 277 62 300Q136 262 155 302Q209 273 257 301" stroke-width="11" stroke="#d6ecef"/>
	"""+eyes)
	_svg("enemy5",260,320,"""
	<path d="M14 116L47 82L62 34L129 3L189 24L208 92L242 118L226 185L241 223L218 264L247 312L157 310L130 277L115 314L21 312L59 258L18 201Z" fill="#a3907e"/>
	<path d="M29 122L57 91L75 43L127 19L114 76L74 109L63 153L21 206M138 28L180 31L183 75L166 61L134 63M73 257L124 231L111 279L54 296" fill="#dac4a7" stroke="none"/>
	<path d="M156 13L189 24L211 93L244 119L201 148L233 165L184 179L204 197L181 225L221 251L193 270L241 307L163 303L128 258L111 308L92 309L138 221L177 191L156 165L187 137L192 84L166 57Z" fill="#715f54" stroke="none"/>
	<path d="M84 178L99 158L166 158L188 193L122 209Z" fill="#453e3c"/>
	<path d="M97 167L106 184L116 159H143L151 174L163 159" fill="#c5b9a2"/>
	"""+eyes)
	_svg("enemy6",260,320,"""
	<path d="M10 311L29 261L88 208L180 202L235 268L254 311Z" fill="#c48441"/>
	<path d="M17 311L66 248L188 241L241 312Z" fill="#eabc60"/>
	<path d="M51 46L93 12H168L214 51L239 235L188 264L160 179L104 180L78 269L18 230Z" fill="#edb842"/>
	<path d="M56 59L202 55M58 73L203 72M43 100L75 117M39 128L82 146M37 158L77 176M31 185L79 203M26 212L75 231M190 117L211 94M184 147L217 117M184 175L222 145M191 203L227 171M195 230L233 204" stroke-width="12" stroke="#305675"/>
	<path d="M64 90L87 171L132 196L171 171L194 89Z" fill="#d89c47"/>
	<path d="M121 57L104 19L130 3L151 18L134 57Z" fill="#277679"/>
	<path d="M103 172L120 234L139 234L154 170L129 195Z" fill="#2c5a6c"/>
	<path d="M117 212L142 203M117 224L141 215" stroke-width="7" stroke="#eeac39"/>
	"""+eyes+"""<path d="M132 118L111 158L145 158" fill="#b37335"/>""")
	_svg("enemy7",260,320,"""
	<path d="M37 180Q6 106 68 64Q127 25 180 56Q240 84 219 153Q263 197 213 266L251 296Q203 338 151 296L74 301Q32 323 6 292L47 262Z" fill="#686683" stroke-width="4"/>
	<path d="M38 182L86 221Q123 205 152 165Q243 216 160 296L79 298Q49 242 38 182Z" fill="#9997ac" stroke="none"/>
	<path d="M50 198Q41 227 24 240Q-2 268 10 279Q41 290 80 255M192 181Q241 205 237 253Q223 275 195 248L188 219" fill="#5a566d" stroke-width="4"/>
	<path d="M85 148Q60 199 83 274Q88 217 110 166M180 144Q195 203 174 278Q177 230 150 163Z" fill="#fffada" stroke-width="4"/>
	<path d="M70 74L49 21L103 51L132 6L153 47L199 16L188 78Z" fill="#ffcc5e" stroke-width="5"/>
	<path d="M68 61L183 62" stroke="#984b58" stroke-width="8"/>
	"""+eyes+"""
	<path d="M129 145Q92 107 49 151Q44 191 91 179L128 159Q202 202 209 162C209 133 146 117 129 145Z" fill="#d2bbaa" stroke-width="3"/>
	<path d="M91 141L24 148M93 151L35 170M158 144L221 152M161 159L217 179" stroke-width="4"/>
	<path d="M100 133Q124 120 152 136L130 155Z" fill="#34313b" stroke-width="4"/>
	""")
