extends RefCounted

## Szkielet pozy 07. Goły tułów i nakładka stroju dzielą punkt podparcia.
## Współrzędne są w pikselach oryginalnego rysunku. Symulacja tylko do odczytu.
const SIZE = Vector2(350,129)
const PIVOT = Vector2(.46,.58)
const SCALE = 243.0/350.0
const X = [88,100,113,121,126,133,141,148,158,174,194,218,237,254,265,280,304,327,350]
const Y = [0,20,36,49,65,75,83,91,99,106,114,129]
# Dolna krawędź siatki pod ogonem. Nogi są odrębnymi łańcuchami.
const SEAM = [94,94,96,98,99,105,110,113]
const INK = Color("#130e0c")
const SOLE = Color("#ffb400")
const EGG = Color("#fffdf4")
const Roster = preload("res://enemies/EnemyRoster.gd")
const World = preload("res://world/World.gd")

# Kładziemy światło na tej samej siatce co sylwetkę, żeby załamania
# grzebienia i cienie lotek reagowały na wiatr razem z piórami.
const FLIGHT_LIGHT = """
<svg xmlns="http://www.w3.org/2000/svg" width="350" height="129" fill="none" stroke-linecap="round">
  <path d="M168 16Q173 25 193 21Q209 20 221 25L250 43Q226 30 214 27Q204 24 177 25Q170 25 168 16
           M122 47Q128 55 146 50Q175 47 209 58Q231 65 255 54Q229 67 202 59Q187 55 166 55L127 54Z
           M157 74Q165 81 179 78L229 77Q244 75 264 64L262 69Q250 81 226 81L162 80Z" fill="#bf1638"/>
  <path d="M174 8Q187 3 202 6M128 43Q136 38 156 39M164 39L173 40M162 68Q178 63 195 66" stroke="#ff9b64" stroke-width="3.8"/>
  <path d="M98 79L108 80M105 56Q111 56 119 66" stroke="#645377" stroke-width="2.7"/>
  <path d="M133 103Q149 109 173 102L188 96Q184 107 151 110Z" fill="#615374" opacity=".27"/>
  <path d="M161 92L171 91M163 98L176 95" stroke="#b09faf" stroke-width="1.8"/>
  <path d="M277 93Q292 97 312 85Q302 96 279 95L273 92Z" fill="#e97216"/>
  <path d="M321 70Q331 61 340 66M267 108L264 112" stroke="#fff390" stroke-width="3.2"/>
</svg>"""
static var _light:Texture2D

# Sprężyna tłumiona z rozwiązaniem analitycznym. Odświeżanie ekranu nie zmienia
# czasu wygaszania ani ugięcia przy stałym obciążeniu.
class Spring:
	var point := Vector2.ZERO
	var velocity := Vector2.ZERO

	func follow(target:Vector2, dt:float, hz:float, damping:float, reset:bool) -> Vector2:
		if reset:
			point=target
			velocity=Vector2.ZERO
		elif dt>0.0:
			var omega:=TAU*hz
			var drag:=damping*omega
			var w:=omega*sqrt(1.0-damping*damping)
			var delta:=point-target
			var decay:=exp(-drag*dt)
			var s:=decay*sin(w*dt)/w
			var c:=decay*cos(w*dt)
			point=target+delta*c+(velocity+drag*delta)*s
			velocity=velocity*c-(omega*omega*delta+drag*velocity)*s
		return point

var uv:=PackedVector2Array()
var rest:=PackedVector2Array()
var points:=PackedVector2Array()
var faces:=PackedInt32Array()
var weights:=PackedVector4Array()
var tips:=PackedFloat32Array()
var wattle:=PackedFloat32Array()
var toe:=PackedVector2Array()
var head_joint:=Spring.new()
var rear_leg:=Spring.new()
var front_leg:=Spring.new()
var comb_joint:=Spring.new()
var wing_joint:=Spring.new()
var face:=Spring.new()
var flapping:=Spring.new()
var hanger:=Spring.new()
var last_boost:=false
var ignition:=0.
var pedal:=0.
var brake:=0.
var chill:=0.
var spin:=0.
var drive:=0.
var grin_wind:=0.
var stride:=0.
var cheer:=0.
var tongue_flick:=0.
var feathers:=PackedVector2Array()
var gaze:=Vector2.RIGHT
var last_velocity:=Vector2.ZERO
var last_angle:=0.0
var last_fuel:=0.0
var last_rotor:=0.0
var turn:=0.0
var wind:=0.0
var alarm:=0.0
var delight:=0.0
var fury:=0.0
var blush:=0.0
var empty:=0.0
var jaw:=0.0
var jaw2:=PackedVector2Array()
var tongue:=PackedVector2Array()

static func _pos(x:float,y:float) -> Vector2:
	return (Vector2(x,y)-SIZE*PIVOT)*SCALE

func _init():
	if _light==null:
		var img:=Image.new()
		if img.load_svg_from_string(FLIGHT_LIGHT,2.)==OK:
			img.fix_alpha_edges()
			img.generate_mipmaps()
			_light=ImageTexture.create_from_image(img)
	for y in Y:
		for col in X.size():
			var x:float=X[col]
			var i:=rest.size()
			if col>0 and y>0:
				var up:=i-X.size()
				faces.append_array(PackedInt32Array([up-1,up,i,up-1,i,i-1]))
			var py:float=minf(y,SEAM[col]) if col<SEAM.size() else y
			uv.append(Vector2(x,py)/SIZE)
			rest.append(_pos(x,py))
			# Górne pasmo ma własny rozkład mas. Unieś szyję, nie zginaj oczu
			# ani czapki, nawet przy gwałtownym wyrównaniu lotu.
			var neck:=smoothstep(185,254,x)
			var crest:=smoothstep(114,154,x)*(1.0-smoothstep(74,86,py))
			var tail:float=(1.0-smoothstep(110,150,x))*smoothstep(44,57,py)
			var wing:float=smoothstep(121,138,x)*(1.-smoothstep(144,158,x))*smoothstep(81,102,py)
			weights.append(Vector4(neck,crest,tail,wing))
			tips.append(crest*(1.-smoothstep(142,260,x)))
			wattle.append(smoothstep(91,106,py)*(1.-smoothstep(279,300,x))*smoothstep(239,257,x))
	points.resize(rest.size())
	# Trzy palce stopy pozy 07, względem stawu skokowego.
	toe=PackedVector2Array([Vector2(12,-2),Vector2(6,-1),Vector2(10,-6),Vector2(11,-10),
		Vector2(9,-13),Vector2(4,-13),Vector2(-7,-8),Vector2(-6,-13),Vector2(-8,-17),
		Vector2(-12,-18),Vector2(-18,-16),Vector2(-31,-10),Vector2(-36,-9),
		Vector2(-40,-6),Vector2(-41,-2),Vector2(-38,1),Vector2(-30,4),Vector2(-13,4),
		Vector2(0,5),Vector2(12,4),Vector2(12,-2)])
	for i in toe.size():toe[i]*=SCALE
	jaw2.resize(7)
	tongue.resize(3)
	feathers=PackedVector2Array([Vector2(-5,-1),Vector2(-3,-7),Vector2(7,-11),Vector2(21,-12),
		Vector2(33,-11),Vector2(42,-8),Vector2(52,-8),Vector2(61,-6),Vector2(63,-3),Vector2(60,0),
		Vector2(53,1),Vector2(58,4),Vector2(57,7),Vector2(52,9),Vector2(45,8),Vector2(46,11),
		Vector2(43,14),Vector2(36,14),Vector2(20,10),Vector2(6,7),Vector2(0,5),Vector2(-5,-1)])

func advance(f:Dictionary,dt:float,reset:bool,fear:Dictionary={}) -> void:
	var t:float=f.t+f.crash
	var elapsed:=clampf(dt,0.,.65)
	var v:=Vector2(f.vx,-f.vy)
	var local:=v.rotated(f.angle)
	var load_force:=Vector2.ZERO
	if not reset and dt>.00001:
		var accel:=(v-last_velocity)/dt
		load_force=((Vector2(0,7.26)-accel).rotated(f.angle)/24.).limit_length(1.35)
		var rate:=angle_difference(last_angle,f.angle)/dt
		turn=lerpf(turn,clampf(rate/3.1,-1.,1.),1.-exp(-14.*dt))
		if (last_fuel>.00001 and f.fuel<=.00001) or (last_rotor>0. and f.rotor_fuel<=0.):
			empty=1.65
	elif reset:
		turn=0.
		empty=0.
		wind=0.
	else:
		return
	last_angle=f.angle
	last_velocity=v
	last_fuel=f.fuel
	last_rotor=f.rotor_fuel
	empty=maxf(0.,empty-elapsed)
	var fast:=smoothstep(8,50,f.speed)
	var dive:=smoothstep(3,24,-f.vy)
	var high:=smoothstep(46,390,f.y)
	var floor_risk:=dive*(1.-smoothstep(1,23,f.y))
	var rotor:=smoothstep(.55,1.,absf(turn))
	var upside:=smoothstep(.1,.94,-cos(f.angle))
	var stall:=1. if f.stall else 0.
	var boost:=1. if f.boost else 0.
	var dry:=smoothstep(0,.35,empty)
	var glance:=high*smoothstep(.57,.93,sin(2.4*t))
	var dizzy:=smoothstep(.7,1.10,f.spin_flash)
	var celebrate:=smoothstep(0,.42,f.spin_flash)*(1.-dizzy)
	var contact:Dictionary=f.contact
	var recoil:=0.
	if not contact.is_empty():
		var age:float=t-contact.at
		recoil=sin(PI*clampf(age/.21,0.,1.))
		if contact.broken:celebrate=maxf(celebrate,smoothstep(.11,.29,age)*(1.-smoothstep(.51,.89,age)))
	# Zagrożenie zależy od czasu do spotkania i pułapu. Cel daleko pod
	# kurczakiem wywołuje spojrzenie w dół zamiast paniki.
	var foe := Roster.visible_target(f)
	var danger:=0.
	var brave:=0.
	var focus:=0.
	var look:=Vector2(1.,-.08+.16*sin(2.4*t)+.18*dive)
	look=look.lerp(Vector2(.16,.98).rotated(f.angle),glance)
	if not foe.is_empty():
		var dx:=World.distance_m(foe.x, f.x, f.scale_dist)
		var dy:float=f.y-minf(foe.h*.56,maxf(3.,f.y*.95))
		var count:=smoothstep(1,4,fear.get(foe.name,0))
		var limit:=maxf(28.,absf(f.vx)*(1.9+count*1.15))
		if dx*f.vx>=0.0 and absf(dx)<limit:
			focus=1.-smoothstep(limit*.27,limit,absf(dx))
			var close:float=focus*(1.-smoothstep(foe.h,foe.h+38.,f.y))
			if foe.get("returning",false):brave=close
			else:
				var weaker:bool=f.power<foe.power
				danger=close*maxf(count,.96 if weaker else .25)
				brave=close*(1.-danger)
			look=look.lerp(Vector2(dx,dy).normalized().rotated(f.angle),focus)
	if dry>0.:look=look.lerp(Vector2(-.87,.48),dry*(1.-focus))
	if dizzy>0.:look=look.lerp(Vector2.from_angle(13.*t),dizzy*(1.-focus))
	if f.submerged:look=Vector2(.42,-.91).rotated(f.angle)
	var ease:=1. if reset else 1.-exp(-12.*elapsed)
	var fright:=maxf(maxf(floor_risk,danger),maxf(.69*stall,.6*upside+.27*rotor))
	if f.submerged:fright=.85
	alarm=lerpf(alarm,fright,ease)
	delight=lerpf(delight,maxf(celebrate,maxf(boost*.84,fast*.38))*(1.-fright),ease)
	fury=lerpf(fury,maxf(brave,dry*(1.-smoothstep(.56,1.19,empty)))*(1.-fright),ease)
	blush=lerpf(blush,maxf(recoil,dry*smoothstep(1.02,1.41,empty)),ease)
	gaze=gaze.lerp(look.limit_length(),1. if reset else 1.-exp(-20.*elapsed))
	# Krótkie sekwencje czytelne w skali lotu. Cel, obrót i utrata
	# paliwa mają pierwszeństwo przed popisami przy spokojnym locie.
	var air:=maxf(0.,t-World.RAMP_TIME)
	if reset:ignition=0.
	if f.boost and not last_boost:ignition=.42
	last_boost=f.boost
	ignition=maxf(0.,ignition-elapsed)
	var snap:=sin(PI*smoothstep(.04,.42,ignition))
	drive=lerpf(drive,boost,ease)
	spin=lerpf(spin,dizzy,ease)
	cheer=lerpf(cheer,celebrate,ease)
	var takeoff:=1.-smoothstep(.48,.92,air)
	var hazard:=maxf(maxf(dry,stall),maxf(alarm,upside))
	var settle:=1.-maxf(maxf(focus,hazard),maxf(drive,maxf(spin,cheer)))
	var coast:=fposmod(air,5.75)
	var paddle:=smoothstep(1.48,1.81,coast)*(1.-smoothstep(2.42,2.88,coast))*settle
	var cold:=0.
	if f.act==2:
		var cycle:=fposmod(air,3.8)
		cold=smoothstep(World.SOUTH_SEA+1000,World.ICE_SHORE,f.x)*(1.-smoothstep(550,1100,f.y))
		cold*=smoothstep(.91,1.18,cycle)*(1.-smoothstep(1.91,2.36,cycle))*settle
	chill=lerpf(chill,cold,ease)
	pedal=lerpf(pedal,maxf(paddle,maxf(takeoff*.87,hazard))*(1.-.81*drive),ease)
	brake=lerpf(brake,maxf(danger,maxf(floor_risk,stall)),ease)
	stride=fposmod(stride+elapsed*(12.+hazard*7.+takeoff*3.),TAU)
	# Zawieszenie reaguje na obciążenie i zmianę ciągu. To tylko
	# odchylenie rysunku, bez sprzężenia z symulacją.
	var swing:=clampf(.27*load_force.x-.21*turn-.19*drive-.15*snap,-.45,.45)
	hanger.follow(Vector2(swing,0.),elapsed,1.66,.47,reset)
	var flap:=maxf(maxf(pedal,cheer),maxf(absf(turn)*.72,brave*.62))
	var sweep:=sin(stride+.47)*1.12*pedal+.19*turn-.21
	sweep=lerpf(sweep,1.23+.22*sin(t*19.),cheer)
	sweep=lerpf(sweep,-1.01,brave)
	sweep=lerpf(sweep,-1.42+.12*sin(26.*t),chill)
	flapping.follow(Vector2(sweep,maxf(flap,chill*.75)),elapsed,6.8,.74,reset)
	grin_wind=lerpf(grin_wind,drive*(.59+.41*fast)*(1.-alarm),ease)
	tongue_flick=sin(wind)*2.+sin(wind*1.72)*1.8
	var opening:=maxf(maxf(alarm,blush),maxf(.45*glance,delight*.89))
	opening=maxf(opening,maxf(takeoff*.79,maxf(cheer,chill*.61)))
	var squeeze:=maxf(fury,maxf(recoil,rotor*.68))
	var expression:=face.follow(Vector2(opening,squeeze),elapsed,5.3,.73,reset)
	jaw=clampf(expression.x+.055*alarm*sin(23.*t),0.,1.)
	# U nasady ciężar niesie szyja. Dalsze stawy mają różne okresy
	# swobodnego ruchu i nie powielają drgań kadłuba.
	wind=fposmod(wind+elapsed*(7.+12.*fast+3.*boost),TAU)
	var launch:=1.-smoothstep(.015,.38,t-World.RAMP_TIME)
	var head:=Vector2(3.*boost+2.*brave-4.*stall-6.*launch-8.*recoil-6.*danger,
		1.1*sin(t*4.6)+2.6*dive-3.1*stall-4.1*celebrate+3.*glance-3.*alarm+3.*dry)
	head.x+=-7.*snap+2.7*drive-3.*chill
	head.y+=turn*3.2+3.1*pedal*sin(stride-.47)-3.4*cheer+1.6*chill*sin(t*24.)
	head_joint.follow((head+load_force*3.3).limit_length(10.5),elapsed,4.7,.64,reset)
	var stream:=clampf(-local.y/maxf(f.speed,7.),-1.,1.)
	var curl:float=1.-fast*.65
	var kick:float=sin(stride)*(pedal+cheer*.46)
	var hang:=curl*4.+8.*launch-4.*boost+6.*stream-6.*turn
	var tension:=Vector2(6.*launch+4.*alarm-3.*boost,hang)+load_force*5.3
	# Najpierw pięta idzie w górę, potem kolano do przodu. Ruch po
	# elipsie zachowuje kolejność ruchu stawów również po nawrocie.
	tension+=Vector2(7.*pedal+9.*brake-6.*drive,9.*brake-6.*snap)
	var reach:=cos(stride)*15.*pedal
	rear_leg.follow(tension+Vector2(reach,4.6*sin(t*5.1)+22.*kick-12.*cheer),elapsed,4.8,.61,reset)
	front_leg.follow(tension+Vector2(-reach,2.7*sin(t*6.4)-21.*kick+11.*cheer),elapsed,4.8,.61,reset)
	comb_joint.follow(Vector2(-3.*boost,7.2*stream-3.4*turn+1.6*curl)+load_force*3.,elapsed,3.35,.49,reset)
	wing_joint.follow(Vector2(0.,2.2*sin(t*5.4)+3.6*kick+turn*3.)+load_force*2.,elapsed,4.9,.51,reset)

func _leg(v,shade:Color,rear:bool,t:float) -> void:
	var leg:Spring=rear_leg if rear else front_leg
	var hip:=_pos(151,105) if rear else _pos(137,101)
	var knee:=_pos(124,118) if rear else _pos(101,114)
	var foot:=_pos(58,116) if rear else _pos(42,102)
	var offset:=leg.point.limit_length(34.)
	knee+=Vector2(offset.x*.46,offset.y*.41+absf(offset.y)*.17)
	knee.y+=maxf(0.,offset.x)*.51
	foot+=offset
	var bone:=PackedVector2Array([hip,knee,foot])
	var amber:Color=(Color("#ef9908") if rear else SOLE)*shade
	var ink:=INK*shade
	v.draw_polyline(bone,ink,8.5,true)
	v.draw_polyline(bone,amber,4.,true)
	var stretch:=clampf(-offset.y*.012-leg.velocity.y*.00073,-.36,.36)
	var flick:=.045*sin(t*5.+(1. if rear else 0.))+.11*delight+offset.x*.012
	var tr:=Transform2D((-.36 if rear else .07)+stretch+flick,foot)
	var shape:=tr*toe
	v.draw_colored_polygon(shape,amber)
	v.draw_polyline(shape.slice(1,shape.size()-2),ink,2.9,true)
	v.draw_line(tr*Vector2(-20,-6),tr*Vector2(-17,-4),ink,1.6,true)
	v.draw_line(tr*Vector2(-22,-1),tr*Vector2(-7,1),Color("#ce5b16")*shade,2.,true)
	v.draw_line(tr*Vector2(-12,-9),tr*Vector2(-8,-10),Color("#fff08b")*shade,1.7,true)

func _eye(v,center:Vector2,far:bool,blink:float,shade:Color,t:float) -> void:
	# Białko zakrywa wyłącznie statyczną źrenicę w obrębie konturu oka.
	var white:=EGG*shade
	var ink:=INK*shade
	var cover:=center+(Vector2(7.05,-.92) if far else Vector2(9.16,-1.13))
	v._oval(cover.x,cover.y,1.93 if far else 2.26,2.6 if far else 2.84,white)
	var width:=6.0 if far else 8.25
	var size:=.81 if far else 1.
	var pupil:=center+gaze*Vector2(width,6.*size)
	var surprise:=maxf(alarm,blush)
	var radius:=size*(1.88+delight*.52-surprise*.53)
	var fun:=delight*.35*(1.-alarm)
	pupil.y+=size*(.6*fun*sin(18.*t+float(far)))
	if spin>.42:
		# Po beczce źrenice kręcą się jeszcze przez ułamek sekundy.
		var spiral:=PackedVector2Array()
		for i in 15:
			spiral.append(center+Vector2.from_angle(13.*t+i*.69)*(.38*i*size))
		v.draw_polyline(spiral,ink,1.68,true)
	elif blink<.94:
		v._oval(pupil.x,pupil.y,radius,(1.-blink)*radius*1.37,ink)
		if radius>1.82 and blink<.25:v._dot(pupil.x+.49,pupil.y-.8,.65,white,Color.TRANSPARENT,0)
	var brow:=clampf(face.point.y,0.,1.)
	if blink>.02 or brow>.06 or surprise>.45:
		var q:=center+Vector2(0.,lerpf(-9.*size,1.2,blink)+2.4*brow)
		var curve:=1.3+1.1*blink
		var tilt:float=(brow*2.7-surprise*1.85)*(1.-blink)
		var p:=PackedVector2Array([q+Vector2(-width*.94,-tilt),q+Vector2(0.,curve*(1.-surprise)),q+Vector2(width*.93,tilt)])
		var color:=Color(ink,maxf(blink,maxf(brow,smoothstep(.45,.94,surprise))))
		v.draw_polyline(p,color,1.84,true)

func _face(v,head:Vector2,shade:Color,t:float) -> void:
	var cycle:=fposmod(t,5.82)
	var close:float=minf(absf(cycle-.45),minf(absf(cycle-3.89),absf(cycle-4.16)))
	var blink:float=(1.-smoothstep(.029,.092,close))*(1.-alarm)
	var grin:=smoothstep(.75,1.,delight)*smoothstep(.15,.83,sin(t*4.1))
	_eye(v,head+_pos(304.5,56.),true,maxf(blink,grin),shade,t)
	_eye(v,head+_pos(280.8,65.3),false,maxf(blink,grin*.85),shade,t)
	if jaw>.035:
		# Dolna szczęka otwiera się w dół. Korale opuszcza siatka poniżej.
		var hinge:=head+_pos(265,85)
		var aperture:=jaw*8.
		jaw2[0]=hinge
		jaw2[1]=hinge+Vector2(6,5)
		jaw2[2]=hinge+Vector2(16,7.5)
		jaw2[3]=hinge+Vector2(25,6.6)
		jaw2[4]=hinge+Vector2(18,9.+aperture*.68)
		jaw2[5]=hinge+Vector2(9,9.+aperture)
		jaw2[6]=hinge+Vector2(3,6.+aperture*.62)
		v.draw_colored_polygon(jaw2,Color("#54142a")*shade)
		v.draw_polyline(jaw2,INK*shade,2.,true)
		tongue[0]=jaw2[4]
		tongue[1]=jaw2[5]
		tongue[2]=jaw2[6]
		v.draw_polyline(tongue,SOLE*shade,1.79,true)
		if jaw>.34:
			var tongue_tip:=hinge+Vector2(10.,7.6+aperture*.54)
			v._oval(tongue_tip.x,tongue_tip.y,3.1,jaw*1.65,Color("#ff7562")*shade)
	if grin_wind>.10 and jaw>.21:
		var root:=head+_pos(281.,88.)+Vector2(0,6.+4.*jaw)
		var tip:=root+Vector2(-26.,8.+tongue_flick)*grin_wind
		var curl:=PackedVector2Array([root,root.lerp(tip,.5)+Vector2(0,4.),tip])
		v.draw_polyline(curl,INK*shade,7.4*grin_wind,true)
		v.draw_polyline(curl,Color("#fa6e72")*shade,4.3*grin_wind,true)
		v._dot(tip.x,tip.y,2.2*grin_wind,Color("#fa6e72")*shade,INK*shade,1.5*grin_wind)
	if chill>.03:
		var exhale:=head+_pos(301.,95.)
		for i in 4:
			var u:=fposmod(t*1.9+i*.25,1.)
			var puff:=exhale+Vector2(15.*u-59.*u*u,8.+16.*u+4.*sin(4.*u+i))
			var r:=3.+9.*u
			v._oval(puff.x,puff.y,r,r*.79,Color(.87,.98,1.,.72*chill*sin(PI*u)))
	if alarm>.62:
		var age:=fposmod(t*1.85,1.)
		var p:=head+_pos(262.,77.)+Vector2(-13.*age,7.*age*age)
		var r:=sin(PI*age)*smoothstep(.62,1.,alarm)
		if r>.05:
			v.draw_line(p,p+Vector2(4,-2)*r,Color("#27506b"),3.45*r,true)
			v._dot(p.x,p.y,2.1*r,Color("#8ce7ff"),Color("#214355"),.86*r)

# Trzy lotki rysowane przed ubraniem i silnikiem. Bark pozostaje
# związany z tułowiem, wachlarz zamyka się przy powrocie do szybowania.
func _fan(v,anchor:Vector2,sweep:float,amount:float,shade:Color):
	var a:=clampf(amount,0.,1.)
	if a<=.035:return
	var axis:=Transform2D(PI+sweep,anchor).scaled_local(Vector2(.24+.78*a,.34+.61*a))
	var opacity:=smoothstep(.035,.24,a)
	var ink:=Color(INK*shade,opacity)
	var body:=axis*feathers
	v.draw_colored_polygon(body,Color(EGG*shade,opacity))
	v.draw_polyline(body,ink,2.8,true)
	var tips:=PackedVector2Array([axis*Vector2(39,-8),axis*Vector2(44,-4),
		axis*Vector2(38,-2),axis*Vector2(42,2),axis*Vector2(35,4),
		axis*Vector2(37,8),axis*Vector2(29,9),axis*Vector2(32,12)])
	for i in range(17,4,-1):tips.append(body[i])
	v.draw_colored_polygon(tips,ink)
	v.draw_line(axis*Vector2(12,-5),axis*Vector2(28,-6),Color(Color("#c1b9b1")*shade,opacity),1.6,true)

func balance(v,u:float,shade:Color):
	var wobble:=sin(13.*u+.45)
	var reach:=.19+.44*smoothstep(.11,.57,u)+.37*smoothstep(.81,.98,u)
	_fan(v,Vector2(-17.,-71.),wobble*.64-.57+smoothstep(.82,.99,u),reach,shade)

func gesture(v,shade:Color):
	var a:=flapping.point
	var wing:=clampf(a.y,0.,1.)
	if wing<=.035:return
	var anchor:=_pos(174.,96.)+wing_joint.point*.28
	_fan(v,anchor,a.x,wing,shade)

func paint(v,shade:Color,_air_time:float) -> Vector2:
	var t:float=v.clock
	var head:=head_joint.point
	head.y-=clampf(19.*v.camera.wing_lag,-2.5,2.5)
	_leg(v,shade,true,t)
	_leg(v,shade,false,t)
	var breeze:float=1.6+2.6*smoothstep(7.,46.,v.f.speed)+.75*v.throttle
	var wave:=comb_joint.point
	var tail:=Vector2(1.3*cos(wind),2.6*sin(wind-.9)+wave.y*.51+4.8*pedal*cos(stride))
	var wing:=wing_joint.point
	for col in X.size():
		var phase:float=wind-(263.-X[col])*.018
		var flow:Vector2=wave+Vector2(1.5*cos(phase),breeze*sin(phase))
		for row in Y.size():
			var i:int=col+row*X.size()
			var w:=weights[i]
			var position:=rest[i]+head*w.x+tail*w.z+wing*w.w
			if w.y>0.:
				var ripple:=flow
				ripple.y+=sin(phase+row*.88)*.88
				position+=ripple*tips[i]
			position.y+=wattle[i]*jaw*5.2
			points[i]=position
	var colors:=PackedColorArray([shade])
	var canvas:RID=v.get_canvas_item()
	RenderingServer.canvas_item_add_triangle_array(canvas,faces,points,
		colors,uv,PackedInt32Array(),PackedFloat32Array(),v.birds[7].get_rid())
	if _light:
		RenderingServer.canvas_item_add_triangle_array(canvas,faces,points,
			colors,uv,PackedInt32Array(),PackedFloat32Array(),_light.get_rid())
	_face(v,head,shade,t)
	return head
