extends Control
## Obszar sterowania 1280 × 800 jest pośrodku ekranu 1920 × 1080.
## Skala 1,35 daje 96 dodatkowych pikseli po obu stronach świata.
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
var last_lift=0.0
var lift_lag=0.0
var last_pitch=0.0
var wing_lag=0.0
var deployment=1.0
var throttle=0.0
const DATA = preload("res://Data.gd")
var arrival=preload("res://OasisArrival.gd").new()
var impact=preload("res://BossImpact.gd").new()
var landscape=preload("res://FlightLandscape.gd").new()
var panel=preload("res://FlightPanel.gd").new()
var sky=preload("res://FlightSky.gd").new()
const RAMP_LENGTH=1540.0
const RAMP_LENGTH_STEP=220.0
const OVERVIEW_SCALE=.27
var track_zoom=1.0
var overview=0.0
const RAMP_DROP=680.0
const BOTTOM=.71
var ramp_length=RAMP_LENGTH
var ramp_drop=RAMP_DROP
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
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	hand=load("res://fonts/Caveat_700Bold.ttf")
	marker=load("res://fonts/Bangers-Regular.ttf")
	body=load("res://fonts/PatrickHand-Regular.ttf")
	for i in range(18):
		birds.append(load("res://bird/%d.png"%i))
	if _cache.is_empty():
		_landmark_art()
		sky.prepare(self)
		landscape.prepare(self)
		panel.prepare(self)
		_characters()
		arrival.prepare(self)
		impact.prepare(self)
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

# Skalowanie gotowego obrysu eliminuje setki obliczeń sin/cos w klatce.
static var unit_circle=PackedVector2Array()
func _oval(x,y,w,h,col):
	if unit_circle.is_empty():
		for i in 28:unit_circle.append(Vector2.from_angle(i*TAU/28.0))
	var tr=Transform2D(Vector2(w,0),Vector2(0,h),Vector2(x,y))
	draw_colored_polygon(tr*unit_circle,col)

func _grad(y,ht,from_col:Color,to_col:Color):
	var pts=PackedVector2Array([Vector2(-72,y),Vector2(1352,y),Vector2(1352,y+ht),Vector2(-72,y+ht)])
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

func _update_zone():
	var m=DATA.track_m(f.x,dist_scale)
	var p=m/float(DATA.OASIS)
	polar=0.0
	oasis=smoothstep(.971,.998,p)
	desert=smoothstep(.703,.807,p)
	sea=smoothstep(DATA.SEA_START-365,DATA.SEA_START+90,m)-smoothstep(DATA.SEA_END-90,DATA.SEA_END+365,m)
	zone="Łąki"
	if p>.081:zone="Pola wiatraków"
	if p>.148:zone="Lasy"
	if p>.273:zone="Wybrzeże"
	if m>DATA.SEA_START:zone="Morze"
	if m>=DATA.SEA_END:zone="Klify"
	if p>.774:zone="Pustynia"
	if p>.978:zone="Oaza"
	if f.act==2 and m>DATA.OASIS:
		polar=smoothstep(DATA.SOUTH_SEA+60,DATA.ICE_SHORE,m)
		sea=smoothstep(DATA.OASIS+70,DATA.SOUTH_SEA+100,m)-smoothstep(DATA.ICE_SHORE-150,DATA.ICE_SHORE+220,m)
		oasis=1.0-smoothstep(DATA.OASIS+110,DATA.SOUTH_SEA+20,m)
		desert=1.0-smoothstep(DATA.OASIS+100,DATA.SOUTH_SEA+90,m)
		if m>=DATA.SOUTH_SEA-120:zone="Plaża"
		if m>DATA.SOUTH_SEA:zone="Ocean Południowy"
		if m>=DATA.ICE_SHORE-380:zone="Kra lodowa"
		if m>=DATA.ICE_SHORE:zone="Antarktyda"

# Wysokość w pikselach zachowuje dodatnie nachylenie również ponad chmurami.
# Przejście od 34 do 18 px/m nie zatrzymuje ruchu tła na dużej wysokości.
func _elevation(h:float):
	var past=maxf(0.0,h-10.0)
	return 34.0*minf(10.0,h)+18.0*past+144.0*(1.0-exp(-past/9.0))

func _lift_camera(elevation:float):
	var z=(elevation-278.0)/64.0
	return 64.0*(maxf(0,z)+log(1.0+exp(-absf(z))))

# Dokładny filtr przesunięcia przy stałej prędkości między próbkami.
# Czas pochodzi z symulacji, więc dodatkowe rysowanie w pauzie nic nie zmienia.
func _lag(old:float,step:float,dt:float,rate:float):
	if dt<=0.0:return old
	var a=rate*dt
	var remain=exp(-a)
	return old*remain+step*(1.0-remain)/a

func _follow_height(base:float,dt:float,reset:bool):
	var step=base-last_lift
	last_lift=base
	if reset or (dt<=0 and absf(step)>.001):
		lift_lag=0.0
	else:
		lift_lag=clampf(_lag(lift_lag,step,dt,4.2),-220.0,220.0)
	# Przy ziemi widać miejsce lądowania. W locie zostaje zapas na
	# rozpędzenie, łuk na szczycie i gwałtowne nurkowanie.
	var room=104.0 if lift_lag>0 else 89.0
	return base-room*tanh(lift_lag/room)*smoothstep(0.0,210.0,base)

func _rig(pitch:float,t:float,dt:float,reset:bool):
	# Skrzydło ulega naciągowi linek. Dziób wciąż pokazuje dokładny kąt sterowania.
	var turn=angle_difference(last_pitch,pitch)
	last_pitch=pitch
	wing_lag=0.0 if reset else clampf(_lag(wing_lag,turn,dt,17.0),-.116,.116)
	var a=clampf((t-DATA.RAMP_TIME)/.29,0.0,1.0)
	deployment=.31+.69*(1.0-pow(1.0-a,3))+.09*sin(PI*a)

# Symulacja działa w 144 Hz. Widok przechowuje tylko dwa ostatnie stany.
# Pozycję kurczaka, kamery i wszystkie plany próbkujemy w tej samej chwili.
# Bez kopiowania tekstur, słowników celów i listy gości w LAN.
var earlier={}
var latest={}
var drawn_fraction=0.0
const TWEEN_KEYS=["t","ramp","y","vx","vy","speed"]

func record_step(state):
	earlier=latest
	latest=state.duplicate()
	drawn_fraction=-1.0
	# Zanim powstanie pierwsza para próbek, _ready może zlecić rysowanie.
	if earlier.is_empty():f=latest
	# Kolejne kroki jedynie zapisują stan. Godot potrafi wykonać _draw już
	# po fizyce, przed interpolacją. Pokazanie tu latest cofałoby potem
	# zegar kamery przy każdej klatce pośredniej.

func freeze_motion():
	if latest.is_empty():return
	earlier={}
	f=latest
	queue_redraw()

func _sample_motion(fraction:float):
	if not earlier.is_empty() and latest.over and earlier.over:
		var ending=latest.duplicate()
		ending.crash=lerpf(earlier.crash,latest.crash,fraction)
		return ending
	if earlier.is_empty() or latest.over or latest.next!=earlier.next or latest.soft!=earlier.soft or latest.submerged!=earlier.submerged:
		return latest
	var sample=latest.duplicate()
	for k in TWEEN_KEYS:
		sample[k]=lerpf(earlier[k],latest[k],fraction)
	# Na granicy oazy licznik przyspiesza, kamera i smuga lecą dalej
	# w tym samym tempie, także przy nawrocie między krokami fizyki.
	var rate=latest.scale_dist
	var a=DATA.track_m(earlier.x,rate)
	var b=DATA.track_m(latest.x,rate)
	sample.x=DATA.map_m(lerpf(a,b,fraction),rate)
	sample.angle=lerp_angle(earlier.angle,latest.angle,fraction)
	return sample

func _process(_dt):
	if earlier.is_empty():return
	var part=clampf(Engine.get_physics_interpolation_fraction(),0.0,1.0)
	if part<=drawn_fraction:return
	drawn_fraction=part
	f=_sample_motion(part)
	queue_redraw()

# Rzutujemy faktyczną drogę. Zmiana kadru przy nawrocie może wykorzystać
# najwyżej 18% przesunięcia w danej klatce. Postój nie przesuwa świata.
func _pan(x0:float,u:float,dt:float,cut:bool):
	var step=absf(x0-last_m)*scale_x
	last_m=x0
	var reverse=smoothstep(1.0,24.0,-f.vx)
	var lead=96.0*smoothstep(16.0,62.0,absf(f.vx))*smoothstep(DATA.RAMP_TIME+.04,DATA.RAMP_TIME+1.1,f.t)
	var target=lerpf(CRUISE_X-lead,760.0+lead,reverse)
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
	if f.get("arrival",false) and f.crash>.23:
		arrival.paint(self,f.crash)
		return
	equip=f.get("ids",["","","",""])
	attached=f.get("lan",false) or not f.companions.is_empty()
	dist_scale=maxf(1.0,f.scale_dist)
	var u=clampf(f.ramp,0.0,1.0)
	var running=u<1
	var height=maxf(0.0,f.y)
	var x0=DATA.track_m(f.x,dist_scale)
	var dt=clock-previous_time
	var cut=previous_time<0 or dt<0 or dt>.65
	if equip[3]=="parasol":
		var target=1.0 if f.vy<0 else 0.0
		umbrella=target if cut else move_toward(umbrella,target,maxf(0,dt)*5.0)
	if f.gear[1]=="fan":
		var rate=smoothstep(0,.035,f.get("rotor_fuel",1.0))
		rotor_phase=fmod(rotor_phase+maxf(0,dt)*rate,TAU)
	camera_speed=absf(f.vx)
	_rig(f.angle,f.t,dt,cut or running)
	throttle=lerpf(throttle,1.0 if f.boost else 0.0,1.0 if cut else 1.0-exp(-dt*8.0))
	scale_x=landscape.DENSITY
	zoom=.64
	var elevation=_elevation(height)
	rise=_follow_height(_lift_camera(elevation),dt,cut or running)
	if f.over and not f.get("contact",{}).is_empty() and not f.contact.broken:
		# Opuść kadr do ziemi tylko po niskim uderzeniu.
		rise*=1.0-smoothstep(.22,.75,f.crash)*(1.0-smoothstep(208,376,rise))
	# Tor jest dłuższy od kadru. Na zjeździe śledzimy deskę, a na
	# wylocie tempo przewijania odpowiada prędkości startowej.
	ramp_length=RAMP_LENGTH+RAMP_LENGTH_STEP*f.get("run_level",0)
	ramp_drop=RAMP_DROP+18.0*(f.start_h-9.0)
	var camera=_pan(x0,u,dt,cut)
	rail_pitch=clampf(f.get("takeoff_slope",.55),-.08,1.05)
	rail_dip=clampf(.50*(1.0-BOTTOM)*ramp_length*rail_pitch,64,158)
	var roll=camera.y
	if running:
		rise+=(ramp_drop+212.0-(FLOOR_Y+rise-elevation))*pow(1.0-roll,3.0)
	# Najpierw pokaż cały profil w tej samej skali dla każdego poziomu.
	# Zanim pojawi się strefa wybicia, kamera wraca już do skali lotu.
	overview=1.0-smoothstep(.22,.67,u)
	track_zoom=lerpf(1.0,OVERVIEW_SCALE,overview)
	rise=lerpf(rise,32.0,overview)
	ground=FLOOR_Y+rise
	ppm=elevation/height if height>.001 else 34.0
	var px=camera.x
	var py=ground-height*ppm-32
	if !running:
		var deck=(228.0-Model.FOOT_Y.get(equip[0],165))*CAR_SCALE
		var lift=(deck*cos(rail_pitch)+64.0)*zoom
		py-=(lift-32.0)*(1.0-smoothstep(DATA.RAMP_TIME,DATA.RAMP_TIME+.4,f.t))
		# Ta sama odległość od tafli przed odbiciem i po nim. Zmiana
		# znaku prędkości pionowej nie może przestawiać postaci o 12 px.
		py+=12*(1-smoothstep(0,1.8,height))
		if f.y<0:
			py=ground-20+58*(1.0-exp(f.y/1.6))
	if f.over and f.get("contact",{}).is_empty() and not f.get("arrival",false):
		var finish_move=7.0 if f.get("soft",false) else 36.0
		px+=finish_move*(1-pow(1-clampf(f.crash/.78,0,1),2))
		# Na mecie można wciąż być w powietrzu.
		if height<.15:py=ground
	if running:
		px=lerpf(px,640.0+(roll-.5)*ramp_length*OVERVIEW_SCALE,overview)
		ramp_lip=px/track_zoom+(1.0-roll)*ramp_length
		py=_rail(roll)*track_zoom
		zoom*=sqrt(track_zoom)
	if cut or running:
		card_id=-1
		sky.clear_trail()
	previous_time=clock
	actor=Vector2(px,py)
	enemy=f.get("revisit",{})
	if enemy.is_empty():
		enemy=f.foes[f.next] if f.next>=0 and f.next<f.foes.size() else {}
	_update_zone()
	sky_ink=WHITE if polar>.27 or height>=61 else Color("#1a3b46")
	sky.paint(self,height)
	landscape.paint(self)
	_track(ramp_length)
	if not running:_release()
	_course()
	if not running and not f.over and not f.soft and not f.get("submerged",false):sky.rush(self)
	if not running and not f.over and not f.soft and not f.submerged:_wash()
	_others()
	_hero(roll)
	sky.water_view(self)
	if f.get("splash",0.0)>f.crash:_splash()
	if f.get("pointer")!=null and not f.over and not running and not f.get("soft",false):
		var ray=Vector2.from_angle(-f.pointer)
		for j in range(5):
			var point=actor+ray*(91.0+19.0*j)
			_dot(point.x,point.y,3.8,WHITE,DARK,1.3)
		var end=actor+ray*193
		draw_arc(end,9.0,0,TAU,32,DARK,4.0,true)
		draw_arc(end,9.0,0,TAU,32,WHITE,1.9,true)
	_hud()
	impact.lettering(self)
	if f.get("arrival",false):arrival.paint(self,f.crash)

func _ramp_progress(u,speed):
	var end_speed=clampf(speed*scale_x*DATA.RAMP_TIME/ramp_length,.42,2.1)
	return u*u*((3.0-end_speed)+u*(end_speed-2.0))

func _rail(u):
	var lip=(ground-lerpf(_elevation(f.start_h),87.0,overview))/track_zoom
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
	draw_line(a-edge,b-edge,wood.darkened(.27),maxf(2,size*.27),true)
	draw_line(a+edge,b+edge,wood.lightened(.34),maxf(2,size*.17),true)
	if size>=20 and a.distance_to(b)>85:
		var mid=a.lerp(b,.55)
		draw_line(a.lerp(b,.26)+edge*.35,mid,wood.darkened(.2),1.6,true)
		draw_line(mid-edge*.55,a.lerp(b,.83)-edge*.2,wood.darkened(.21),2.3,true)
		_oval(mid.x,mid.y+13,3,7,wood.darkened(.26))

# Flagi wiszą w układzie przęseł. Przy oddalaniu kamery nie zmieniają fazy.
func _bunting(a,b,span):
	var colors=[Color("#ce4033"),Color("#ffe19a"),Color("#289493")]
	var last=a
	for i in 12:
		var t=float(i+1)/12
		var point=a.lerp(b,t)+Vector2(0,19*4*t*(1-t))
		draw_line(last,point,Color("#4a3830"),2.4,true)
		if i%2==1:
			var start=a.lerp(b,t-1.0/6)+Vector2(0,76*(t-1.0/6)*(1.0-t+1.0/6))
			var tip=(point+start)*.5+Vector2(4,27)
			var col=colors[(i/2+span)%3]
			_poly([start.x,start.y,point.x,point.y,tip.x,tip.y],col,Color("#573928"),1.5)
			_poly([last.x,last.y,point.x-1,point.y+2,tip.x,tip.y-2],col.darkened(.17))
		last=point

func _track(length):
	var lip=ramp_lip
	if lip*track_zoom< -195 or lip>length+1530/track_zoom or _rail(0)*track_zoom>960:return
	var scale_track=Vector2.ONE*track_zoom
	draw_set_transform(Vector2.ZERO,0,scale_track)
	var beam=Color("#69452f")
	var wood=Color("#c98548")
	var l=lip-length
	var y0=_rail(0)
	var spans=ceili(length/138.0)
	# Podwójne belki i stężenia. Nie rysuj odległych przęseł poza kadrem.
	for j in spans+1:
		var t=float(j)/spans
		var x=l+length*t
		if (x+140)*track_zoom< -88 or x*track_zoom>1380:continue
		var y=_rail(t)
		var lower=(ground-7)/track_zoom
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
				if minf(top,rt)*track_zoom>810:break
				_timber(Vector2(x,top),Vector2(dest,rb),12,Color("#9a5d35"))
				_timber(Vector2(x,bot),Vector2(dest,rt),11,Color("#d49c60"))
				if k>0:_timber(Vector2(x,top),Vector2(dest,rt),13,wood)
		_timber(Vector2(x,y+21),Vector2(x,lower),23,wood)
		if j<spans and j%2==0 and y<lower-119:
			var next_y=_rail(float(j+1)/spans)
			if next_y<lower-119:_bunting(Vector2(x,y+47),Vector2(x+length/spans,next_y+47),j)
		_box(x-15,y+39,30,17,Color("#556572"),DARK,2)
		_line(x-13,y+42,x+13,y+42,Color("#c6d9cd"),3)
		_dot(x,y+47,4,Color("#dfce98"),DARK)
		_box(x-23,lower-12,46,16,Color("#8b8072"),DARK,2)
	# Chorągiewka w miejscu startu i obrotowy rękaw na progu.
	if l*track_zoom> -199:
		draw_set_transform(Vector2(l,y0)*track_zoom,_slope(0),scale_track)
		_box(-118,0,120,31,wood,beam,3)
		_line(-118,4,0,4,Color("#ffe3a2"),6)
		draw_set_transform(Vector2.ZERO,0,scale_track)
		var tx=l-80
		_timber(Vector2(tx,y0-54),Vector2(tx,y0+51),14,wood)
		_timber(Vector2(tx,y0+43),Vector2(l,y0+109),11,wood)
		_line(tx,y0-92,tx,y0+17,beam,6)
		_poly([tx,y0-89,tx-68,y0-86,tx-51,y0-67,tx-71,y0-48,tx,y0-50],RED,DARK)
		_poly([tx-3,y0-85,tx-55,y0-83,tx-44,y0-72,tx-4,y0-79],Color("#ff9981"))
		_poly([tx-3,y0-57,tx-49,y0-65,tx-63,y0-51,tx-3,y0-53],Color("#ad332d"))
		_dot(tx,y0-94,7,Color("#ffd065"),DARK)
		_dot(tx+1,y0-96,3,Color("#fffbba"))
	var end=_rail(1)
	if lip*track_zoom<1490 and end*track_zoom<1050:
		_line(lip-14,end-175,lip-14,end+16,beam,6)
		_dot(lip-14,end-174,6,Color("#ffd156"),DARK)
		draw_set_transform(Vector2(lip-14,end-165)*track_zoom,-.095+.074*sin(clock*6),scale_track)
		_poly([0,-20,91,-8,91,9,0,20],Color("#c64636"),DARK,2)
		for j in [17,53]:
			var r=19-j*.119
			_poly([j,-r,j+17,2-r,j+17,r-2,j,r],WHITE)
		_poly([1,4,89,3,89,8,1,18],Color("#6f283f60"))
		_line(3,-14,86,-6,Color("#ffe5b8b2"),4)
		_oval(0,0,6,21,DARK)
		_oval(0,0,4,19,Color("#fbc770"))
		_oval(-1,0,2.9,17,Color("#862f2b"))
		draw_set_transform(Vector2.ZERO,0,scale_track)
	var n=ceili(length/37.0)
	for i in n:
		var a=l+length*i/n
		if (a+38)*track_zoom< -76 or a*track_zoom>1356:continue
		var b=l+length*(i+1)/n
		var y=_rail(float(i)/n)
		var y2=_rail(float(i+1)/n)
		var paint=Color("#d79555") if i%2 else Color("#c37b40")
		if i>=n-5:paint=Color("#bd4832") if i%2 else Color("#fff1c8")
		_poly([a,y,b,y2,b,y2+33,a,y+33],paint,beam,1.8)
		_line(a,y+5,b,y2+5,Color("#ffe5aa"),7)
		_line(a,y,b,y2,beam,3)
		_poly([a,y+26,b,y2+26,b,y2+32,a,y+32],Color("#5e301e69"))
		_line(a,y+32,b,y2+32,beam,3)
		_line(a,y+10,b,y2+10,Color("#a552364a"),2.2)
		_dot((a+b)*.5,(y+y2)*.5+19,4.2,Color("#839594"),DARK,1.5)
		_dot((a+b)*.5+1,(y+y2)*.5+18,2,Color("#fff8cb"))
	_reset()

func _flag(x:float,s:String,col:Color):
	if x< -280 or x>1407 or ground>975:return
	_move_canvas(x,ground,-.018)
	_line(0,-168,0,0,Color("#574638"),4)
	_dot(0,-173,5,Color("#e2b451"),DARK)
	var w=maxf(105,hand.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x+43)
	_poly([2,-168,w,-175,w-16,-154,w,-135,2,-129],col,DARK)
	_text(s,(w-17)*.5,-145,25,WHITE,hand,1)
	_reset()

func _target_x(meters):
	return origin+(DATA.track_m(meters,dist_scale)-DATA.track_m(f.x,dist_scale))*scale_x

func _course():
	# Odstęp chorągiewek zmienia się w miejscu oazy. Oba rodzaje
	# oznaczeń mogą być w tym samym kadrze podczas przekraczania granicy.
	var left=DATA.track_m(f.x,dist_scale)-(origin+284)/scale_x
	var far_tick=100.0 if dist_scale<=1 else pow(10.0,ceil(log(dist_scale*75)/log(10)))
	var tick=100.0 if left<=DATA.OASIS else far_tick
	var mark=maxf(tick,ceil(DATA.map_m(left,dist_scale)/tick)*tick)
	var record_x=_target_x(f.record)
	var enemy_x=_target_x(enemy.x) if not enemy.is_empty() else INF
	for j in 11:
		if mark>=f.goal:break
		var px=_target_x(mark)
		if px>1407:break
		if absf(px-record_x)>=160 and absf(px-enemy_x)>=161 and mark!=DATA.OASIS:
			_flag(px,_m(mark),Color("#477887"))
		if mark>=DATA.OASIS:tick=far_tick
		mark=(floor(mark/tick)+1)*tick
	if f.record>4 and absf(record_x-enemy_x)>275:
		_flag(record_x,"Rekord "+_m(f.record),RED)
	if ground<1226 and _target_x(f.goal)<1490:
		var goal_x=_target_x(f.goal)
		_line(goal_x,ground-426,goal_x,ground,DARK,5)
		for y in range(4):
			for x in range(10):
				_box(goal_x+x*19,ground-425+y*19,19,19,DARK if (y+x)%2==0 else WHITE)
		_flag(goal_x,"META",Color("#327765"))
	if f.act==2 and not f.get("duel",false):_oasis_sign(_target_x(DATA.OASIS))
	impact.scene(self)

func _oasis_sign(x:float):
	if x< -275 or x>1520 or ground>1040:return
	_move_canvas(x,ground,-.04)
	_box(-9,-274,18,276,Color("#bf6731"),panel.INK,4)
	_box(-5,-272,5,270,Color("#ffb35a"))
	_dot(0,-274,11,panel.HONEY,panel.INK,4)
	_poly([-98,-251,68,-251,97,-223,68,-193,-98,-193],Color("#0c9489"),panel.INK,5)
	_line(-92,-245,69,-245,Color("#46dcb2"),5)
	_text("OAZA", -9,-207,44,panel.IVORY,marker,1)
	_poly([-135,-187,99,-187,132,-159,99,-128,-135,-128],panel.HONEY,panel.INK,5)
	_line(-129,-181,99,-181,panel.IVORY,4)
	_text("ANTARKTYDA",-10,-145,33,panel.INK,marker,1)
	for y in [-221,-155]:_dot(-77 if y==-221 else -114,y,4,panel.INK)
	_reset()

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

func _enemy(foe,where):
	var idx=foe.index
	var visual=_boss_size(foe)
	var top=_boss_top(foe,visual)
	if top>832:return
	if f.y>foe.h:
		# Przy minięciu czubka zostaw miejsce na całą sylwetkę i podwieszenie.
		var gap=absf(_boss_x(foe.x)-origin)
		top=maxf(top,actor.y+85*(1-smoothstep(105,375,gap)))
	var base=top+visual
	var sy=visual/320.0
	var w=sy*260
	var sprite=foe.get("art_id",idx)
	if ground<825:_oval(where,ground-2,w*.43,18,Color(.18,.15,.13,.26))
	# Podstawy widać przy locie tuż nad ziemią.
	if base<minf(826,ground-10):
		var c=[Color("#b17645"),Color("#bd8954"),Color("#77513c"),Color("#849299"),Color("#3689a0"),Color("#827665"),Color("#c48241"),Color("#94bdd4")][idx]
		var bw=w*(.12 if idx==0 else .35)
		var lower=minf(850,ground)
		_poly([where-bw,lower,where-.8*bw,base-64,where+.79*bw,base-64,where+bw,lower],c,c.darkened(.4),3)
	_move_canvas(where,base,.009*sin(clock*3.2+idx))
	_blit("enemy"+str(sprite),-w*.5-7,9-visual,w,visual,Color("#152e3b46"))
	_blit("enemy"+str(sprite),-w*.5,-visual,w,visual)
	_reset()
	if idx==1:
		var pivot=base-visual*(1.0-224.0/320.0)
		for j in 4:
			_move_canvas(where,pivot,clock*2.37+PI*.5*j,sy*.72)
			_blit("boss_blade",-23,-108,46,114)
		_reset()
		_dot(where,pivot,16*sy,Color("#ffad25"),Color("#211935"),4*sy)
		_dot(where,pivot,7*sy,Color("#874138"),Color("#211935"),2*sy)
		_oval(where-6*sy,pivot-9*sy,5*sy,2*sy,Color("#fff896"))

# Ten sam sprzęt co w warsztacie. Położenie każdej części jest liczone
# względem kurczaka przed obrotem całego zestawu.
const Model=preload("res://GearModel.gd")
const CAR_SCALE=.535
const WING_SCALE=.66
const ENGINE_SCALE=.293
var umbrella=0.0

func _release():
	# Koła zatrzymują się na progu. Pojazd zostaje w świecie również po nawrocie.
	if ramp_lip< -125 or ramp_lip>1520 or _rail(1)>965:return
	var age=maxf(0.0,f.t-DATA.RAMP_TIME)
	var q=1.0-52.0*smoothstep(.0,.42,age)/ramp_length
	var x=ramp_lip-(1.0-q)*ramp_length
	var y=_rail(q)
	_move_canvas(x,y,_slope(q),zoom)
	_vehicle(equip[0])
	_reset()
	if age>.46:return
	for i in 12:
		var t=clampf((age-.05*_rand(130+i))/.4,0,1)
		var d=-1.0 if i%2 else 1.0
		var px=ramp_lip+d*t*(20+_rand(50+i)*94)
		var py=_rail(1)-8-t*(_rand(30+i)*60+28)+31*t*t
		var r=3+9*t
		_oval(px,py,r,r*.75,Color(1.0,.95,.81,.72*sin(PI*t)*(1.0-t)))

func _vehicle(id):
	var corner=Vector2(-220,-228)*CAR_SCALE
	Model.paint(self,id,Rect2(corner,Model.CELL*CAR_SCALE))

func _wing(id):
	var origin_w=Vector2(-224,-300)*WING_SCALE
	for x in [164,288]:
		var a=origin_w+Vector2(x,165)*WING_SCALE
		var b=Vector2(-25 if x==164 else 5,-2)
		draw_line(a,b,DARK,3.8,true)
		draw_line(a,b,Color("#d4ae73"),1.25,true)
	Model.paint(self,id,Rect2(origin_w,Model.CELL*WING_SCALE),rotor_phase*8,true)
	if id=="kite":
		# Wstążka za lewym rogiem. Jej końcówka reaguje na prędkość.
		var a=origin_w+Vector2(22,196)*WING_SCALE
		for i in 3:
			var b=a+Vector2(-15,4+7*sin(clock*12-i*1.7))
			draw_line(a,b,DARK,1.9,true)
			if i==1:
				_poly([b.x-6,b.y-6,b.x+6,b.y+4,b.x-6,b.y+6],RED,DARK,1.6)
			a=b

func _exhaust(id,x,y):
	# Zapłon i odcięcie pochodzą wprost z Sim. Dysza wszystkich modeli
	# wypada w tym samym punkcie, również po pełnym obrocie.
	if not f.boost:return
	var gas=id in ["cola","cork","lemon"]
	var air=id in ["pump","leaf","blower"]
	var edge=Color("#ef5a28")
	var hot=Color("#ffbc36")
	var core=Color("#fff5bb")
	if id in ["honey","sun"]:
		edge=Color("#c47420")
		hot=Color("#ffca20")
	elif id in ["jet","pulse","omega_engine"]:
		hot=Color("#bd70ff") if id=="pulse" else Color("#4de6f8")
		edge=Color("#723cc4") if id=="pulse" else Color("#2677c0")
		core=WHITE
	for j in 10:
		var age=fposmod(j*.1+clock*1.93,1.0)
		var xx=x-190*age
		var yy=y+sin(j*3.4)*age*23
		var alpha=(1-age)*.84
		if gas:
			_dot(xx,yy,2+_rand(j)*6,Color(.9,1,1,alpha*.67),Color(.96,1,1,alpha),1.6)
		elif air:
			_line(xx,yy,xx+age*38,yy*.82,Color(.96,1,1,alpha),2+age*2)
		else:
			var c=WHITE if id!="omega_engine" else hot
			_oval(xx,yy,6+age*11,5+age*10,Color(c,alpha*.67))
	if gas or air:
		for side in [-1,0,1]:
			var end=x-61-12*sin(clock*19+side*2)
			_line(x,y+side*2,end,y+side*11,Color("#bdfaffbd"),4.5)
		return
	if f.mode==2:
		for i in 12:
			var age=fposmod(clock*2.5+i*.38,1.0)
			var xx=x-23-160*age
			var yy=y+sin(21*i)*54*age
			_line(xx,yy,xx+12,yy*.88,Color("#ffdd6e") if i%2 else WHITE,2.1)
	var length=96+16*sin(clock*34)
	_poly([x+3,y-9,x-26,y-11,x-71,y-10,x-54,y-6,x-length,y,x-45,y+5,x-72,y+12,x-24,y+10,x+3,y+8],hot,edge,2)
	_poly([x+2,y-5,x-22,y-6,x-66,y,x-20,y+6,x+2,y+5],core)

func _motor(id):
	if id=="none_boost":return
	var nozzle=Vector2(-130,-9)
	var corner=nozzle-Vector2(32,130)*ENGINE_SCALE
	_line(-53,-8,-6,4,DARK,7)
	_line(-53,-8,-6,4,Color("#b4b8ac"),3)
	_exhaust(id,nozzle.x,nozzle.y)
	Model.paint(self,id,Rect2(corner,Model.CELL*ENGINE_SCALE))

func _payload(id):
	if id=="none_load" or f.gear[3]=="none":return
	if id=="parasol":
		# Rozwija się za skrzydłem, po przeciwnej stronie niż dziób.
		var open=smoothstep(.0,1.,umbrella)
		var handle=Vector2(-61,-48)
		draw_line(Vector2(-19,-8),handle,DARK,3.8,true)
		var top=handle+Vector2(-155,-34)*open
		draw_line(handle,top,DARK,3.5,true)
		if open<.5:
			var dim=Model.CELL*.34
			Model.paint(self,"parasol_folded",Rect2(top-Vector2(dim.x*.86,dim.y*.5),dim))
		else:
			var k=lerpf(.27,.44,open)
			Model.paint(self,id,Rect2(top-Vector2(230,214)*k,Model.CELL*k))
		return
	var k=.232 if id in ["cornbag","potato","spring","meteor"] else .215
	var h=lerpf(22.0,41.0,smoothstep(.05,1.9,f.y))
	var center=Vector2(8,h)
	for side in [-1,1]:
		var a=Vector2(12+12*side,2)
		draw_line(a,center+Vector2(16*side,-6),DARK,3.4,true)
	var dim=Model.CELL*k
	if id=="spring":
		dim.y*=lerpf(.49,1.,smoothstep(.0,.85,f.y))
	Model.paint(self,id,Rect2(center-dim*.5,dim))

func _bird(n,x,y,w,cx,cy,mod=Color.WHITE):
	var im=birds[n]
	if im:
		var h=w*im.get_height()/im.get_width()
		draw_texture_rect(im,Rect2(x-w*cx,y-h*cy,w,h),false,mod)

func _pilot(shade):
	# Ta sama sylwetka i punkty mocowania przez cały lot. Dawne pozy
	# 05/06/08/09 miały różne proporcje głowy, szyi, skrzydeł i nóg.
	_bird(7,0,0,243,.46,.58,shade)
	var blink_time=fmod(clock,3.8)
	if blink_time<=.35 or blink_time>=.54 or f.get("stall",false):return
	# Powieki są w lokalnym układzie pozy 07. Obracają się razem z głową.
	var a=smoothstep(.35,.41,blink_time)*(1.0-smoothstep(.47,.54,blink_time))
	var white=Color("#fffdf5")*shade
	var lid=Color("#110e0b")
	white.a*=a
	lid.a=a
	_oval(91.8,-8,2.1,2.65,white)
	_oval(106.6,-13.5,1.9,2.5,white)
	draw_polyline(PackedVector2Array([Vector2(74,-6),Vector2(82,-3),Vector2(92,-7)]),lid,2.0,true)
	draw_polyline(PackedVector2Array([Vector2(96,-13),Vector2(101,-11),Vector2(107,-13)]),lid,2.0,true)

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
	var hit=f.get("contact",{})
	if not hit.is_empty() and not hit.broken:
		impact.recoil(self,hit)
		return
	if f.over and (f.get("arrival",false) or (not hit.is_empty() and f.crash<.37)):
		_move_canvas(x,y,-f.angle,zoom)
		_pilot(shade)
		_reset()
		return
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
		_move_canvas(x,y,angle,zoom)
		var id=equip[0]
		_vehicle(id)
		# Podeszwa trafia w pokład, koła w tor, także na końcu rampy.
		var deck=Vector2(-7,Model.FOOT_Y.get(id,165)-228)*CAR_SCALE
		var p=actor+deck.rotated(angle)*zoom
		var stance=lerp_angle(angle+.04*sin(clock*16),-f.angle,smoothstep(.83,1.0,u))
		_move_canvas(p.x,p.y,stance,zoom)
		_bird(0,0,0,150,.4,.974,shade)
		_reset()
		return
	if f.get("soft",false):
		_touchdown(x,0.0,shade)
		return
	_oval(x+5,ground+3,53,5,Color(.23,.18,.18,.22*(1-clampf(f.y/30.0,0,1))))
	var angle=-f.angle
	_move_canvas(x,y,angle,zoom)
	if equip[3]=="parasol":_payload(equip[3])
	_move_canvas(x,y,angle+wing_lag,zoom*deployment)
	_wing(equip[1])
	_move_canvas(x,y,angle,zoom)
	if equip[3]!="parasol":_payload(equip[3])
	_pilot(shade)
	_motor(equip[2])
	_reset()

# Bliski przelot odrywa pył lub krople od konkretnego miejsca na trasie.
# Wysokość i prędkość decydują o sile podmuchu, kierunek o stronie smugi.
func _wash():
	var power=(1.0-smoothstep(.35,3.8,f.y))*smoothstep(8,30,absf(f.vx))
	if power<.01:return
	var x0=DATA.track_m(f.x,dist_scale)
	var side=signf(f.vx)
	var span=clampf(absf(f.vx)*.21,2.1,8.0)
	var first=roundi(x0/.43)
	for j in 20:
		var seed=first-j*side
		var m=(seed+_rand(seed+48)*.7)*.43
		var age=(x0-m)*side/span
		if age<=0 or age>=1:continue
		var x=_target_x(DATA.map_m(m,dist_scale))
		var water=m>landscape.start and m<landscape.end
		var alpha=power*sin(PI*age)
		var h=(17.0+_rand(seed+13)*38.0)*alpha
		var tint=Color("#e3fbff") if water else Color("#ffeeae").lerp(WHITE,polar)
		_oval(x,ground-9-h,2.0+3.0*alpha,1.3+2.6*alpha,Color(tint,alpha*.90))
		if water:_line(x-11,ground-3,x+14,ground-5,Color(WHITE,alpha*.67),2.5)

func _splash():
	var center=_target_x(f.splash_x)
	if center< -210 or center>1490:return
	var age=clampf(1.0-(f.splash-f.crash)/.65,0,1)
	var spread=9+155*age
	for side in [-1,1]:
		var x=center+side*spread
		_line(x,ground-6,x-side*39,ground-9,Color(WHITE,.88*(1.0-age)),4)
	for k in 21:
		var x=center+spread*(_rand(3*k)-.5)*2.1
		var y=ground-9-4.0*age*(1.0-age)*(19+_rand(70+k)*76)
		var r=2+(1.0-age)*(2+5*_rand(47+k))
		_oval(x,y,r,r*.79,Color(.89,.99,1,1.0-age))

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
	panel.distance(self)
	_move_canvas(24,18)
	var row=132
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
	var mode=f.get("mode",0)
	panel.instruments(self,v,mode)
	if clock<5.4 and !f.over and (marker_x<0 or marker_x>775):
		panel.controls(self,mode,1.0-smoothstep(4.5,5.4,clock))
	elif !f.over and !attached and (marker_x<0 or marker_x>315):
		panel.location(self)

# Środek twarzy i promień wycinka w układzie 260 × 320. Każdy portret
# korzysta z dokładnie tej ilustracji, która stoi na trasie.
const FACES=[
	Vector3(110,115,93), Vector3(110,136,97), Vector3(105,151,99),
	Vector3(105,120,99), Vector3(103,130,94), Vector3(103,152,95),
	Vector3(107,140,96), Vector3(106,130,91), Vector3(108,127,92),
	Vector3(105,127,94)
]

func _portrait(foe):
	var idx=foe.get("art_id",foe.index)
	var face=FACES[idx]
	var points=PackedVector2Array()
	var uvs=PackedVector2Array()
	for i in 64:
		var dir=Vector2.from_angle(i*TAU/64.0)
		points.append(dir*46)
		uvs.append((Vector2(face.x,face.y)+dir*face.z)/Vector2(260,320))
	draw_polygon(points,PackedColorArray([Color.WHITE]),uvs,art["enemy"+str(idx)])

# Karta z siłą i pułapem wyprzedza spotkanie. Na wysokości dodajemy zapas na
# nurkowanie. Raz znalezionego celu nie tracimy po zwolnieniu ani minięciu.
func _warning_distance(foe):
	var base=DATA.radar_distance(foe)
	var extra=maxf(0.0,f.y-foe.h)
	return maxf(base,maxf(absf(f.vx)*dist_scale*11.0,extra*1.65))

func _pin_position(world_x:float) -> Vector2:
	var d=_boss_x(world_x)-origin
	# Podczas zjazdu początek trasy może być daleko za ekranem.
	# Kotwicą portretu jest wtedy kurczak widoczny na rampie.
	var anchor=actor.x if f.get("ramp",1.0)<1.0 else origin
	var room=1207.0-anchor if d>0 else anchor-73.0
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
	var x=anchor+signf(d)*offset
	var y=729.0-137.0*smoothstep(730,875,x)-38.0*smoothstep(958,1120,x)
	if attached:y=minf(y,650.0)
	return Vector2(x,y)

func _encounter(dx,reveal):
	var low=f.y<=enemy.h
	var repeat=enemy.get("returning",false)
	var strong=repeat or f.power>=enemy.power
	var side=signf(dx)
	if side!=0 and target_side!=0 and side!=target_side:passed_time=clock
	if side!=0:target_side=side
	if dx*f.vx>0:passed_time=-1.0
	var missed=passed_time>=0
	var green=Color("#18745d")
	var danger=Color("#af392e")
	var rim=green if repeat or (low and strong and not missed) else danger
	var incoming=clampf(1.0-absf(dx)/warning_range,0,1)
	var pin=_pin_position(enemy.x)
	marker_x=pin.x
	var full_power=maxf(1,enemy.get("full_power",enemy.power))
	var remaining=clampf(enemy.power/full_power,0,1)
	# Dane zostają w stałym miejscu, żeby dało się je odczytać nawet
	# w ostatnich metrach, gdy portret przejeżdża przez cały ekran.
	_move_canvas(640,48-115*(1-reveal),-.009)
	_blit("goal_note",-202,-47,404,96)
	_text(enemy.name,0,-13,30,panel.IVORY,hand,1)
	if repeat:
		_text("Pokonany  ·  "+_m(ceili(absf(dx))),0,24,25,green,hand,1)
	elif missed:
		_text("Cel za tobą!  Zawróć",0,25,25,danger,hand,1)
	else:
		_text("Siła  %d / %d"%[int(f.power),int(enemy.power)],-96,24,23,green if strong else danger,body,1)
		_line(-4,1,-4,30,Color("#cfbba0"),1.5)
		var aim="Do "+_m(enemy.h) if low else "Zniż o "+_m(ceili(f.y-enemy.h))
		_text(aim,89 if low else 80,24,23,green if low else danger,body,1)
		if !low:_poly([159,4,166,4,166,12,172,12,162,24,152,12,159,12],danger)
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
	_dot(1,5,60,Color("#12243855"))
	_dot(0,0,59,panel.PETROL,panel.INK,3.2)
	_dot(0,0,56,Color("#946038"),panel.HONEY,2)
	_dot(0,0,52,rim,panel.INK,2)
	_dot(0,0,46,Color("#ffeb95"))
	_portrait(enemy)
	draw_arc(Vector2.ZERO,46,0,TAU,65,DARK,1.65,true)
	if incoming>.002:
		draw_arc(Vector2.ZERO,55,-PI*.5,-PI*.5+TAU*incoming,70,Color("#ffcc51"),4.0,true)
	if remaining<1.0:
		# Wyrwa w pierścieniu oznacza siłę odebraną w poprzednich lotach.
		var hole=PI*(1.0-remaining)
		draw_arc(Vector2.ZERO,50,-PI*.5-hole,-PI*.5+hole,48,Color("#453b39"),6,true)
	_poly([-49,24,49,24,46,52,-46,52],panel.INK,panel.HONEY,2.8)
	_text("%d m"%ceili(absf(dx)),0,47,26,WHITE,marker,1)
	if repeat:
		_dot(-39,-42,17,green,panel.INK,3)
		_line(-47,-42,-41,-36,WHITE,4)
		_line(-41,-36,-30,-49,WHITE,4)
	_move_canvas(pin.x,pin.y,angle,size)
	_poly([52,-16,82,0,52,16,58,0],Color("#ffdd6d"),DARK,3.8)
	_reset()

func _goal_card():
	var duel=f.get("duel",false)
	var has_enemy=not enemy.is_empty() and not duel
	var distance=(enemy.x if has_enemy else f.goal)-f.x
	var indefinite=duel or (!has_enemy and f.act==2)
	var number=enemy.index if has_enemy else -2
	if number!=card_id:
		card_id=number
		card_time=-1.0
		passed_time=-1.0
		target_side=0.0
	if not indefinite and f.over:return
	if has_enemy:
		# W każdym nowym locie pokazujemy po kolei także powracające
		# cele. Już na rampie widać kółko, pełną kartę dopiero po wybiciu.
		if f.ramp<1:
			warning_range=maxf(_warning_distance(enemy),absf(distance))
			_encounter(distance,0.0)
			return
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
	var who="Biegun południowy" if f.act==2 else "Oaza"
	var heading="Cel lotu"
	var route=DATA.track_m(f.x,dist_scale)
	if f.act==2 and not duel:
		if route<DATA.OASIS:
			heading="Akt II   ·   Do oazy"
			who="Zostało"
			distance=DATA.OASIS-f.x
		elif route<DATA.ICE_SHORE and clock-f.get("oasis_at",-10.0)<2.1:
			heading="Oaza za nami!"
			who="Do lodu"
			distance=DATA.map_m(DATA.ICE_SHORE,dist_scale)-f.x
		elif route<DATA.ICE_SHORE:
			heading="Akt II   ·   Dalej na południe"
			who="Do lodu"
			distance=DATA.map_m(DATA.ICE_SHORE,dist_scale)-f.x
	_move_canvas(640,48-115*(1-reveal),-.009)
	_blit("goal_note",-202,-47,404,96)
	_text("Pojedynek na dystans" if duel else heading,0,-13,29,panel.IVORY,hand,1)
	_text("Jak najdalej!" if duel else who+"   ·   "+_m(distance),0,24,24,panel.INK,body,1)
	_reset()

# Rysunki wektorowe są rasteryzowane tylko raz. Mipmapy łagodzą migotanie cienkich linii.
func _svg(key:String,w:int,h:int,paths:String,sz:float=1.6):
	assert(not art.has(key), "Powtórzony klucz ilustracji "+key)
	var src='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><g stroke="#31343b" fill="none" stroke-width="2" stroke-linejoin="round" stroke-linecap="round">%s</g></svg>'%[w,h,w,h,paths]
	var im=Image.new()
	if im.load_svg_from_string(src,sz)!=OK:
		push_warning("Brak rysunku "+key)
		return
	im.fix_alpha_edges()
	im.generate_mipmaps()
	art[key]=ImageTexture.create_from_image(im)

func _landmark_art():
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
	_svg("boss_blade",46,114,"""
	<g stroke="#211935" stroke-width="5">
	<path d="M17 106L12 12L27 12L29 109Z" fill="#b5643a"/>
	<path d="M5 8L39 4L42 68L11 75Z" fill="#fff5c7"/>
	<path d="M9 10L37 7L38 19L10 23Z" fill="#ec303e" stroke="none"/>
	<path d="M11 41L37 35L38 48L12 53Z" fill="#ff563e" stroke="none"/>
	<path d="M30 9L35 8L39 66L30 68Z" fill="#5f2639" stroke="none" opacity=".22"/>
	</g>""",3.0)
	# Z jednej ilustracji korzystają przeciwnik, odłamki i mały portret.
	for idx in FACES.size():
		art["enemy"+str(idx)]=load("res://art/foe%d.webp"%idx)
