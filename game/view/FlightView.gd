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
var dist_scale:float
var origin:float
var travel:float
var clock:float
var rise:float
var actor:Vector2
var zoom:float
const Roster = preload("res://enemies/EnemyRoster.gd")
var region = preload("res://world/FlightRegion.gd").new()
var zone:String
var sky_ink:Color
var enemy={}
var equip=[]
var attached=false
var motion=true
var gear_renderer = preload("res://render/FlightGear.gd").new()
const Costumes=preload("res://render/Costumes.gd")
var fear:Dictionary={}
var crash_puppet=preload("res://render/CrashPuppet.gd").new()
var pilot_motion=preload("res://render/PilotMotion.gd").new()

# Wygładzamy kadr, a każdy plan tła rzutujemy z faktycznej pozycji.
# Ten sam odcinek trasy pozostaje na miejscu również po zawróceniu.
var previous_time=-1.0
var camera_speed=0.0
var throttle=0.0
const SkyArt = preload("res://render/art/SkyArt.gd")
const LandscapeArt = preload("res://render/art/LandscapeArt.gd")
const Mill = preload("res://enemies/Windmill.gd")
const FlightHud = preload("res://ui/FlightHud.gd")
const FACES = FlightHud.FACES
var hud = FlightHud.new()
# Main podaje ustawienia gracza. Samodzielny podgląd używa domyślnych klawiszy.
var controls = preload("res://flight/FlightControls.gd").new()
var ramp = preload("res://render/RampPainter.gd").new()
var arrival=preload("res://render/OasisArrival.gd").new()
const Collision = preload("res://physics/BossCollision.gd")
var impact = preload("res://render/BossEffects.gd").new()
var landscape=preload("res://render/FlightLandscape.gd").new()
var panel=preload("res://ui/FlightPanel.gd").new()
var sky=preload("res://render/FlightSky.gd").new()
const World = preload("res://world/World.gd")
const Camera = preload("res://view/camera/FlightCamera.gd")
var camera = Camera.new()
var frames = preload("res://view/camera/FrameSampler.gd").new()

const DARK=Color("#2b343a")
const WHITE=Color("#fffdf0")
const RED=Color("#bc4b40")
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
		SkyArt.prepare(self)
		LandscapeArt.prepare(self)
		panel.prepare(self)
		_characters()
		arrival.prepare(self)
		impact.prepare(self)
		_cache=art
	else:
		art=_cache

func _line(a: float, b: float, c: float, d: float, col: Color = DARK, w: float = 2) -> void:
	draw_line(Vector2(a,b),Vector2(c,d),col,w,true)

func _poly(pts:Array,col:Color,outline:Color=CLEAR,thick:float=1.6):
	var arr := PackedVector2Array()
	arr.resize(pts.size() >> 1)
	for i in arr.size():
		arr[i] = Vector2(pts[2*i], pts[2*i + 1])
	if col.a>0:
		draw_colored_polygon(arr,col)
	if outline.a>0:
		if col.a>0:
			arr.append(arr[0])
		draw_polyline(arr,outline,thick,true)

func _box(x: float, y: float, w: float, h: float, col: Color, edge: Color = CLEAR, thick: float = 1.6) -> void:
	var r := Rect2(x,y,w,h)
	draw_rect(r,col)
	if edge.a>0:
		draw_rect(r,edge,false,thick,true)

func _dot(x: float, y: float, r: float, col: Color, edge: Color = CLEAR, width: float = 1.6) -> void:
	draw_circle(Vector2(x,y),r,col,true,-1,true)
	if edge.a>0:
		draw_circle(Vector2(x,y),r,edge,false,width,true)

# Skalowanie gotowego obrysu eliminuje setki obliczeń sin/cos w klatce.
static var unit_circle=PackedVector2Array()
func _oval(x: float, y: float, w: float, h: float, col: Color) -> void:
	if unit_circle.is_empty():
		for i in 28:unit_circle.append(Vector2.from_angle(i*TAU/28.0))
	var tr := Transform2D(Vector2(w,0),Vector2(0,h),Vector2(x,y))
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

func _move_canvas(x: float, y: float, rot: float = 0, sc: float = 1.0) -> void:
	draw_set_transform(Vector2(x,y),rot,Vector2(sc,sc))

func _blit(key, x: float, y: float, w: float, h: float, col: Color = Color.WHITE) -> void:
	var texture: Texture2D = art.get(key)
	if texture:
		draw_texture_rect(texture,Rect2(x,y,w,h),false,col)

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
	zone = region.sample(f.act, World.track_m(f.x, dist_scale))

func record_step(state: Dictionary) -> void:
	frames.record(state)
	# Po pierwszej próbce jedynym miejscem prezentacji stanu jest _process.
	if frames.earlier.is_empty():
		f = frames.latest

func freeze_motion() -> void:
	if frames.latest.is_empty(): return
	f = frames.freeze()
	queue_redraw()

func _process(_dt):
	var fraction = clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0)
	if frames.advance(fraction):
		f = frames.sample_at(fraction)
		queue_redraw()

func _draw():
	if f.is_empty() or !is_node_ready():return
	clock=f.t+f.crash
	if f.get("arrival",false) and f.crash>.23:
		arrival.paint(self,f.crash)
		return
	equip=f.get("ids",["","","",""])
	attached=f.get("lan",false) or not f.companions.is_empty()
	var u=clampf(f.ramp,0.0,1.0)
	var running=u<1
	var height=maxf(0.0,f.y)
	var dt=clock-previous_time
	var cut=previous_time<0 or dt<0 or dt>.65
	gear_renderer.advance(self, dt, cut)
	camera_speed=absf(f.vx)
	camera.rig(f.angle,f.t,dt,cut or running)
	throttle=lerpf(throttle,1.0 if f.boost else 0.0,1.0 if cut else 1.0-exp(-dt*8.0))
	if motion:pilot_motion.advance(f,dt,cut,fear)
	var roll = camera.frame(self, dt, cut)
	if cut or running:
		hud.card_id=-1
		sky.clear_trail()
	previous_time=clock
	enemy = Roster.visible_target(f)
	_update_zone()
	sky_ink=WHITE if region.polar>.27 or height>=61 else Color("#1a3b46")
	sky.paint(self,height)
	landscape.paint(self)
	ramp.paint(self)
	if not running:gear_renderer.release(self)
	_course()
	if not running and not f.over and not f.soft and not f.submerged:
		sky.rush(self)
		_wash()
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
	hud.paint(self)
	impact.lettering(self)
	if f.get("arrival",false):arrival.paint(self,f.crash)

func _flag(x:float,s:String,col:Color):
	if x< -280 or x>1407 or ground>975:return
	_move_canvas(x,ground,-.018)
	_line(0,-168,0,0,Color("#574638"),4)
	_dot(0,-173,5,Color("#e2b451"),DARK)
	var w=maxf(105,hand.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x+43)
	_poly([2,-168,w,-175,w-16,-154,w,-135,2,-129],col,DARK)
	_text(s,(w-17)*.5,-145,25,WHITE,hand,1)
	_reset()

# Wejście w metrach licznika. Ta sama projekcja dla przeciwnika i znacznika.
func screen_x(map_distance: float) -> float:
	var target_m = World.track_m(map_distance, dist_scale)
	return World.screen_x(target_m, World.track_m(f.x, dist_scale), origin, World.TRACK_PIXELS)

func _course():
	var left = World.meter_at(-284.0, World.track_m(f.x, dist_scale), origin, World.TRACK_PIXELS)
	var tick=100.0
	var mark=maxf(tick,ceil(World.map_m(left,dist_scale)/tick)*tick)
	var record_x=screen_x(f.record)
	var enemy_x=screen_x(enemy.x) if not enemy.is_empty() else INF
	for j in 11:
		if mark>=f.goal:break
		var px=screen_x(mark)
		if px>1407:break
		if absf(px-record_x)>=160 and absf(px-enemy_x)>=161:
			var stop=World.SOUTH_STOPS.find(int(mark)) if f.act==2 else -1
			if stop>=0 and not f.get("duel",false):
				_expedition_sign(px,World.SOUTH_NAMES[stop])
			elif f.act==1 and mark==World.OASIS and f.get("free_flight",false):
				_flag(px,"Oaza",Color("#0c9489"))
			else:
				_flag(px,_m(mark),Color("#477887"))
		mark=(floor(mark/tick)+1)*tick
	if f.record>4 and absf(record_x-enemy_x)>275:
		_flag(record_x,"Rekord "+_m(f.record),RED)
	var goal_x=screen_x(f.goal)
	if ground<1226 and goal_x<1490:
		_line(goal_x,ground-426,goal_x,ground,DARK,5)
		for y in range(4):
			for x in range(10):
				_box(goal_x+x*19,ground-425+y*19,19,19,DARK if (y+x)%2==0 else WHITE)
		_flag(goal_x,"META",Color("#327765"))
	impact.scene(self)

func _expedition_sign(x:float,landmark:String):
	if x< -275 or x>1520 or ground>1040:return
	_move_canvas(x,ground,-.04)
	_box(-9,-274,18,276,Color("#bf6731"),panel.INK,4)
	_box(-5,-272,5,270,Color("#ffb35a"))
	_dot(0,-274,11,panel.HONEY,panel.INK,4)
	_poly([-98,-251,68,-251,97,-223,68,-193,-98,-193],Color("#0c9489"),panel.INK,5)
	_line(-92,-245,69,-245,Color("#46dcb2"),5)
	_text(landmark.to_upper(), -9,-210,32,panel.IVORY,marker,1)
	_poly([-135,-187,99,-187,132,-159,99,-128,-135,-128],panel.HONEY,panel.INK,5)
	_line(-129,-181,99,-181,panel.IVORY,4)
	_text("ANTARKTYDA",-10,-145,33,panel.INK,marker,1)
	for y in [-221,-155]:_dot(-77 if y==-221 else -114,y,4,panel.INK)
	_reset()

func _boss_top(foe,visual):
	return ground-Collision.depth(foe,visual,f.y)

func _enemy(foe,where):
	var sprite=foe.get("art_id",foe.index)
	var h = Collision.height_for(foe)
	var top=_boss_top(foe,h)
	if top>832:return
	var w=h*Collision.WIDTH
	if ground<825:
		_oval(where+13,ground-1,w*.44,18,Color("#25203b32"))
		_oval(where,ground-4,w*.32,12,Color("#1a244544"))
	# Wieża i przeciwnicy nie kołyszą się na boki względem podłoża.
	var key="mill_body" if sprite==1 else "enemy"+str(sprite)
	_blit(key,where-w*.5+7,top+8,w,h,Color("#17244249"))
	_blit(key,where-w*.5,top,w,h)
	if sprite==1:
		_move_canvas(where,top+h*Mill.AXLE.y/320.0,Mill.angle(clock),h/320.0)
		_blit("mill_rotor",-121,-120,248,248,Color("#44204440"))
		_blit("mill_rotor",-124,-124,248,248)
		_reset()

func _bird(n,x,y,w,cx,cy,mod=Color.WHITE):
	var im=birds[n]
	if im:
		var h=w*im.get_height()/im.get_width()
		var look=f.get("costume","") if mod.a==1.0 else ""
		var corner=Vector2(x-w*cx,y-h*cy)
		draw_texture_rect(im,Rect2(corner,Vector2(w,h)),false,mod*Costumes.tint(look))
		Costumes.dress(self,look,n,corner,float(w)/im.get_width(),Vector2.ZERO,clock if motion else 0.)

func _pilot(shade):
	# Zostajemy przy jednej sylwetce i tych samych punktach mocowania.
	var head=Vector2.ZERO
	if motion:
		var look=f.get("costume","")
		head=pilot_motion.paint(self,shade*Costumes.tint(look),f.t-World.RAMP_TIME)
		Costumes.dress(self,look,7,-pilot_motion.SIZE*pilot_motion.PIVOT*pilot_motion.SCALE,pilot_motion.SCALE,head,clock)
	else:
		_bird(7,0,0,243,.46,.58,shade)

# Zmiana wysokości odbywa się względem punktu oparcia, a nie środka obrazka.
func _stance(p:Vector2, angle:float, bend:float):
	if not motion:bend=0.0
	draw_set_transform(p,angle,Vector2(1.0+.38*bend,1.0-bend)*zoom)

func _others():
	for guest in f.companions:
		var x=screen_x(guest.x)
		var y=Camera.pilot_y(ground,guest.y)
		var xc=clampf(x,75,1204)
		var yc=clampf(y,132,minf(ground-World.pilot_height(0.0),672))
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
		if motion:crash_puppet.paint(self,shade)
		else:impact.recoil(self,hit)
		return
	if f.over and (f.get("arrival",false) or (not hit.is_empty() and f.crash<.37)):
		_move_canvas(x,y,-f.angle,zoom)
		_pilot(shade)
		_reset()
		return
	if f.over and (f.x>=f.goal and f.next>=f.foes.size() or (f.act==2 and f.foes.size()>0 and f.next>=f.foes.size())):
		var leap=absf(sin(f.crash*5))
		_stance(Vector2(x,y-26*leap),0,.14*(1.0-smoothstep(0,.37,leap))-.04*leap)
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
		if motion:
			crash_puppet.paint(self,shade)
			return
		var a=smoothstep(0,.75,f.crash)
		var h=absf(sin(f.crash*13))*maxf(0,1-f.crash*2)*19
		var squash=.27*cos(f.crash*26)*exp(-f.crash*6.0)
		_stance(Vector2(x,y-h),-.015,squash)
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
		var angle=camera.slope(u)
		var id=equip[0]
		var spring=gear_renderer.vehicle(self, id, actor, angle)
		# Podeszwa trafia w pokład, koła w tor, także na końcu rampy.
		var deck = Camera.deck_offset(id, spring)
		var p=actor+deck.rotated(angle)*zoom
		var stance=lerp_angle(angle+.04*sin(clock*16),-f.angle,smoothstep(.83,1.0,u))
		var crouch=.22*smoothstep(.56,.82,u)-.29*smoothstep(.86,1.0,u)
		_stance(p,stance,crouch+.035*sin(clock*7.0)*(1.0-u))
		_bird(0,0,0,150,.4,.974,shade)
		if motion:pilot_motion.balance(self,u,shade*Costumes.tint(f.get("costume","")))
		_reset()
		return
	if f.get("soft",false):
		_touchdown(x,0.0,shade)
		return
	_oval(x+5,ground+3,53,5,Color(.23,.18,.18,.22*(1-clampf(f.y/30.0,0,1))))
	var angle=-f.angle
	_move_canvas(x,y,angle,zoom)
	if equip[3]=="parasol":gear_renderer.payload(self, equip[3])
	_move_canvas(x,y,angle+camera.wing_lag,zoom*camera.deployment)
	gear_renderer.wing(self, equip[1])
	_move_canvas(x,y,angle,zoom)
	if equip[3]!="parasol":gear_renderer.payload(self, equip[3])
	_pilot(shade)
	gear_renderer.motor(self, equip[2])
	if motion:pilot_motion.gesture(self,shade*Costumes.tint(f.get("costume","")))
	_reset()

# Bliski przelot odrywa pył lub krople od konkretnego miejsca na trasie.
# Wysokość i prędkość decydują o sile podmuchu, kierunek o stronie smugi.
func _wash():
	var power=(1.0-smoothstep(.35,3.8,f.y))*smoothstep(8,30,absf(f.vx))
	if power<.01:return
	var x0=World.track_m(f.x,dist_scale)
	var side=signf(f.vx)
	var span=clampf(absf(f.vx)*.21,2.1,8.0)
	var first=roundi(x0/.43)
	for j in 20:
		var seed=first-j*side
		var m=(seed+_rand(seed+48)*.7)*.43
		var age=(x0-m)*side/span
		if age<=0 or age>=1:continue
		var x=landscape.project(m,1.0)
		var water=m>landscape.start and m<landscape.end
		var alpha=power*sin(PI*age)
		var h=(17.0+_rand(seed+13)*38.0)*alpha
		var tint=Color("#e3fbff") if water else Color("#ffeeae").lerp(WHITE,region.polar)
		_oval(x,ground-9-h,2.0+3.0*alpha,1.3+2.6*alpha,Color(tint,alpha*.90))
		if water:_line(x-11,ground-3,x+14,ground-5,Color(WHITE,alpha*.67),2.5)

func _splash():
	var center=screen_x(f.splash_x)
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
	var bend=.16*smoothstep(.02,.17,t)-.21*smoothstep(.17,.38,t)+.05*settle
	bend+=.13*sin(PI*smoothstep(.52,.81,t))
	_stance(Vector2(x,ground-lift*13),-.04*(1-settle),bend)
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
	_svg("mill_body",260,320,Mill.HOUSING,3.0)
	_svg("mill_rotor",248,248,'<g transform="translate(124 124)">'+Mill.rotor(0.0)+'</g>',3.0)
	# Z jednej ilustracji korzystają przeciwnik, odłamki i mały portret.
	for idx in FACES.size():
		art["enemy"+str(idx)]=load("res://art/foe%d.webp"%idx)
