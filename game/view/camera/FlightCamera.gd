extends RefCounted
## Kamera lotu. Buduje kadr na podstawie jednej próbki stanu z FrameSampler.
## Czas podajemy w sekundach, dystans w metrach trasy, wynik w pikselach.

const World = preload("res://world/World.gd")
const Model = preload("res://render/GearModel.gd")
const CAR_SCALE = .535
const PILOT_SCALE = .64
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
var anchor_x=CRUISE_X
var last_m=0.0
var ramp_lip=0.0
var last_lift=0.0
var lift_lag=0.0
var last_pitch=0.0
var wing_lag=0.0
var deployment=1.0
var rail_height := 0.0

func lift(elevation:float):
	var z=(elevation-278.0)/64.0
	return 64.0*(maxf(0,z)+log(1.0+exp(-absf(z))))

# Dokładny filtr przesunięcia przy stałej prędkości między próbkami.
# Czas pochodzi z symulacji, więc dodatkowe rysowanie w pauzie nic nie zmienia.
func _lag(old:float,step:float,dt:float,rate:float):
	if dt<=0.0:return old
	var a=rate*dt
	var remain=exp(-a)
	return old*remain+step*(1.0-remain)/a

func follow_height(base:float,dt:float,reset:bool):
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

func rig(pitch:float,t:float,dt:float,reset:bool):
	# Skrzydło ulega naciągowi linek. Dziób wciąż pokazuje dokładny kąt sterowania.
	var turn=angle_difference(last_pitch,pitch)
	last_pitch=pitch
	wing_lag=0.0 if reset else clampf(_lag(wing_lag,turn,dt,17.0),-.116,.116)
	var a=clampf((t-World.RAMP_TIME)/.29,0.0,1.0)
	deployment=.31+.69*(1.0-pow(1.0-a,3))+.09*sin(PI*a)

# Rzutujemy faktyczną drogę. Zmiana kadru przy nawrocie może wykorzystać
# najwyżej 18% przesunięcia w danej klatce. Postój nie przesuwa świata.
func pan(v,x0:float,u:float,dt:float,cut:bool):
	var f=v.f
	var step=absf(x0-last_m)*World.TRACK_PIXELS
	last_m=x0
	var reverse=smoothstep(1.0,24.0,-f.vx)
	var lead=96.0*smoothstep(16.0,62.0,absf(f.vx))*smoothstep(World.RAMP_TIME+.04,World.RAMP_TIME+1.1,f.t)
	var target=lerpf(CRUISE_X-lead,760.0+lead,reverse)
	if cut or u<1.0:
		anchor_x=target
	elif step>0.0:
		var drift=(target-anchor_x)*(1.0-exp(-3.3*dt))
		anchor_x+=clampf(drift,-.18*step,.18*step)
	# Tor ma wydłużony profil. Jego deski prowadzą postać do progu,
	# a przesunięcie pejzażu wynika z liniowego rozpędzania pojazdu.
	var initial_speed=f.get("run_speed",16.0)
	var remaining=.5*initial_speed*World.RAMP_TIME*(1.0-u*u)
	v.origin=anchor_x+remaining*World.TRACK_PIXELS
	v.travel=(x0-remaining)*World.TRACK_PIXELS+CRUISE_X-anchor_x
	var roll=_ramp_progress(u,initial_speed)
	var px=lerpf(START_X,anchor_x,smoothstep(.04,1,u))
	ramp_lip=px+(1.0-roll)*ramp_length if u<1.0 else World.screen_x(0.0,x0,v.origin,World.TRACK_PIXELS)
	return Vector2(px,roll)

# Poziom osi kurczaka wyznacza ta sama funkcja, której używają kolizje.
# Pod wodą zanurzenie jest wyłącznie animacją o ograniczonej głębokości.
static func pilot_y(ground: float, height: float) -> float:
	var y = ground - World.pilot_height(height)
	if height < 0:
		y += 58.0 * (1.0 - exp(height / 1.6))
	return y

# Punkt podparcia stóp w lokalnym układzie pojazdu. Ten sam pokład
# wyznacza początek swobodnego lotu po odłączeniu wózka.
static func deck_offset(id: String, spring: float = 0.0) -> Vector2:
	return Vector2(-7.0, Model.FOOT_Y.get(id, 165) + spring - 228.0) * CAR_SCALE

func frame(v, dt: float, cut: bool) -> float:
	var f = v.f
	var u = clampf(f.ramp, 0.0, 1.0)
	var running = u < 1.0
	var height = maxf(0.0, f.y)
	v.dist_scale = maxf(1.0, f.scale_dist)
	var x0 = World.track_m(f.x, v.dist_scale)
	v.zoom=PILOT_SCALE
	var elevation=World.elevation(height)
	v.rise=follow_height(lift(elevation),dt,cut or running)
	# Tor jest dłuższy od kadru. Na zjeździe śledzimy deskę, a na
	# wylocie tempo przewijania odpowiada prędkości startowej.
	ramp_length=RAMP_LENGTH+RAMP_LENGTH_STEP*f.get("run_level",0)
	ramp_drop=RAMP_DROP+18.0*(f.start_h-9.0)
	var position=pan(v,x0,u,dt,cut)
	rail_pitch=clampf(f.get("takeoff_slope",.55),-.08,1.05)
	rail_dip=clampf(.50*(1.0-BOTTOM)*ramp_length*rail_pitch,64,158)
	var roll=position.y
	if running:
		v.rise+=(ramp_drop+212.0-(FLOOR_Y+v.rise-elevation))*pow(1.0-roll,3.0)
	# Najpierw pokaż cały profil w tej samej skali dla każdego poziomu.
	# Zanim pojawi się strefa wybicia, kamera wraca już do skali lotu.
	overview=1.0-smoothstep(.22,.67,u)
	track_zoom=track_scale(u)
	v.rise=lerpf(v.rise,32.0,overview)
	v.ground=FLOOR_Y+v.rise
	rail_height=(v.ground-lerpf(World.elevation(f.start_h),87.0,overview))/track_zoom
	var px=position.x
	var py=pilot_y(v.ground,f.y)
	if !running:
		var deck = -deck_offset(v.equip[0]).y
		var lift=(deck*cos(rail_pitch)+64.0)*v.zoom
		py-=(lift-World.PILOT_CENTER)*(1.0-smoothstep(World.RAMP_TIME,World.RAMP_TIME+.4,f.t))
	if f.over and f.get("contact",{}).is_empty() and not f.get("arrival",false):
		var finish_move=7.0 if f.get("soft",false) else 36.0
		px+=finish_move*(1-pow(1-clampf(f.crash/.78,0,1),2))
		# Na mecie można wciąż być w powietrzu.
		if height<.15:py=v.ground
	if running:
		px=lerpf(px,640.0+(roll-.5)*ramp_length*OVERVIEW_SCALE,overview)
		ramp_lip=px/track_zoom+(1.0-roll)*ramp_length
		py=rail(roll)*track_zoom
		v.zoom*=sqrt(track_zoom)
	v.actor=Vector2(px,py)
	return roll

static func track_scale(u: float) -> float:
	return lerpf(OVERVIEW_SCALE,1.0,smoothstep(.22,.67,u))

func _ramp_progress(u: float, speed: float) -> float:
	var end_speed=clampf(speed*World.TRACK_PIXELS*World.RAMP_TIME/ramp_length,.42,2.1)
	return u*u*((3.0-end_speed)+u*(end_speed-2.0))

func rail(u: float) -> float:
	var lip := rail_height
	if u<BOTTOM:
		return lip+rail_dip-(ramp_drop+rail_dip)*pow(1-u/BOTTOM,2)
	# Pozioma styczna w dolinie, prawdziwy kąt wybicia na ostatniej desce.
	var t := (u-BOTTOM)/(1-BOTTOM)
	return lip+rail_dip*(1-t*t*(3-2*t))+rail_pitch*ramp_length*(1-BOTTOM)*t*t*(1-t)

func slope(u: float) -> float:
	return atan2(rail(u+.0001)-rail(u-.0001),.0002*ramp_length)
