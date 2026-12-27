extends "res://ui/rig/Rooster.gd"
## Jeden reżyser gestów w warsztacie, katalogu, garderobie i przy nagrodach.
## Losowość pilota jest prywatna. Nie przestawia generatora nagród.
const ANTICS=["peek","wave","peck","sneeze","salute","balance","groom","squint","drum"]
const STUNTS=["dart","sprint","takeoff","crow","bug","chill"]
var _pool=[]
var rng=RandomNumberGenerator.new()
var action=""
var age=8.
var idle=0.
var _next=3.
var _last=""
var _sleep_at=17.
var _blinks=2.
var _cursor=Vector2.INF
var _attention=0.
var _arm_target=Vector2.ZERO
var _reach_target=0.
var _feet_targets=[Vector2.ZERO,Vector2.ZERO]
var _target_size=1.
var _bug=Vector2.ZERO
var _bug_scale=0.
var _bait=0.
var _target_neck=Vector2.ZERO
var _cross=0.
var _flip=1.
var held=""
var lift=Vector2.ZERO
var pull=Vector2.ZERO
var speed=Vector2.ZERO
var tracking=false
var pat=0
var suspense=0.
var _bits=Node2D.new()
var _spark=0.
var _drop=0.
var _straw=0.
var _wave=0.
var _zz=0.
var _fly=0.
var _dizzy=0.
var _charred=false
var _release=Vector2.ZERO
var _throw=Vector2.ZERO
var _bonk=Vector2.ZERO
var _plane=0.
var _mist=0.
var _steps=0.

func start(shade:String,free:bool,polar:bool,motion:bool):
	rng.randomize()
	assemble(shade,free,polar)
	_bits.draw.connect(_accents)
	add_child(_bits)
	set_process(motion)
	if not free:_next=1.15
	_blinks=rng.randf_range(1.7,3.8)

func _pick_idle()->String:
	# Z pełnej puli losujemy bez zwracania. Nawet przy częstym wracaniu
	# z książki pierwszy gest nie jest za każdym razem polowaniem na muchę.
	if _pool.is_empty():
		_pool=STUNTS.duplicate() if tracking else ANTICS.duplicate()
		if tracking:
			if not _scarf:_pool.erase("chill")
			if _last!="":_pool.append_array(ANTICS)
	var i=rng.randi_range(0,_pool.size()-1)
	if _pool[i]==_last and _pool.size()>1:i=(i+1)%_pool.size()
	_last=_pool.pop_at(i)
	return _last

func react(key:String):
	if not is_processing() or key.is_empty():return
	if key.begins_with("inspect") and age<.58 and not action.begins_with("inspect"):return
	age=0.
	action=key
	_flip=-_flip
	if key not in ANTICS and key not in STUNTS and key!="nap":
		idle=0.
		_sleep_at=rng.randf_range(15.,22.)
	if tracking:
		_next=rng.randf_range(2.35,3.15) if key in STUNTS or key in ANTICS else 2.08
		if key=="bug":_next=3.35
	else:_next=rng.randf_range(3.3,5.6)
	_charred=key=="soot"

func watch(point:Vector2):
	if not point.is_finite():return
	_cursor=point
	_attention=2.7
	if action=="nap" and age<6.4:react("wake")
	idle=0.

func _beat(a:float,b:float,c:float)->float:
	return smoothstep(a,b,age)*(1.-smoothstep(b,c,age))

func _reach_for(point:Vector2,amount:float):
	_reach_target=amount
	_arm_target=point

func _claws(jump:float,kick:float=0.):
	_feet_targets[0]=Vector2(7*kick,-jump+kick)
	_feet_targets[1]=Vector2(-6*kick,-jump-kick)
	_offset.y=-jump*.92

func _run_in_place()->Vector4:
	var run=smoothstep(.04,.24,age)*(1.-smoothstep(.97,1.3,age))
	var step=age*19.-2.*age*age
	var pump=sin(step)
	for i in 2:
		var phase=step+i*PI
		_feet_targets[i]=Vector2(29.*cos(phase),-34.*maxf(0.,sin(phase)))*run
	_reach_for(Vector2(155.+60.*pump,147.-23.*cos(step)),run)
	_other_goal=Vector2(-86.-51.*pump,-62.+23.*cos(step))*run
	_look=Vector2(.86,.5)
	_steps=run
	_tilt=.15*run
	_curl=.38*run*pump
	_target_neck=Vector2(16,-4)*run
	return Vector4(16.,8.-11.*absf(pump),4.*pump,16.)*run+Vector4(-12,10,8,2)*_beat(1.12,1.35,1.7)

func _try_flying()->Vector4:
	var crouch=_beat(0,.15,.32)
	var flight=clampf((age-.18)/.83,0.,1.)
	var flap=sin(26.*age)
	var up=4.*flight*(1.-flight)
	var reach=smoothstep(.08,.27,age)*(1.-smoothstep(.94,1.12,age))
	var landing=_beat(.93,1.08,1.38)
	var surprise=_beat(1.19,1.43,1.85)
	_claws(up*46.,flap*up*2.7)
	_reach_for(Vector2(55.,118.+51.*flap),reach)
	_other_goal=Vector2(-29.,-82.+53.*flap)*reach
	_flap=reach*flap*.95
	_tilt=-.21*up+.33*landing
	_curl=flap*.48*up
	_look=Vector2(.43,lerpf(-.92,.92,smoothstep(.52,.77,age)))
	_blink+=Vector2.ONE*landing*1.6
	_spark=surprise
	_target_size+=.24*_beat(.63,.9,1.)
	return Vector4(3,14,9,0)*crouch+Vector4(-4,0,-8+4*flap,21)*up+Vector4(4,22,12,0)*landing+Vector4(-3,-8,-6,9)*surprise

func _paper_plane()->Vector4:
	var aim=_beat(.02,.31,.52)
	var toss=_beat(.28,.50,.78)
	var follow=_beat(.47,.81,1.21)
	var knock=_beat(1.05,1.15,1.39)
	var glare=_beat(1.28,1.5,1.92)
	_plane=smoothstep(.02,.16,age)*(1.-smoothstep(1.46,1.72,age))
	_reach_for(Vector2(99,139).lerp(Vector2(234,131),toss),smoothstep(.03,.24,age)*(1.-smoothstep(.56,.84,age)))
	if age<=.5:_throw=_hand.transform*HAND
	if age<=1.1:_bonk=_head.transform*Vector2(375,91)
	_look=Vector2(-.61,.77).lerp(Vector2(.7,-.71),toss+follow*(1.-toss)).lerp(Vector2(.73,.69),glare)
	_wave=knock
	_cross=knock
	_target_neck=Vector2(-23,1)*knock
	_tilt=-.27*knock
	_blink+=Vector2.ONE*knock*1.7
	_blink.x+=glare
	_curl=-.38*aim+.41*toss
	return Vector4(-15,8,10,3)*aim+Vector4(18,-7,4,0)*toss+Vector4(4,-4,-9,12)*follow+Vector4(-15,-8,-11,19)*knock+Vector4(12,6,9,1)*glare

func _doodle()->Vector4:
	var a=_beat(0,.14,.33)
	var b=_beat(.14,.37,.87)
	var c=_beat(.48,.74,1.12)
	var hold=_beat(.13,.41,1.46)
	var shake=sin(28*age)
	var soft=sin(12*age)
	match action:
		"dart":return _paper_plane()
		"sprint","equip0":return _run_in_place()
		"takeoff","equip1":return _try_flying()
		"crow":
			# Wdech, dwa okrzyki i dumnie wypięta pierś.
			var crow=_beat(.27,.44,.73)+_beat(.63,.84,1.31)
			var breath=_beat(0,.22,.4)
			_look=Vector2(.6,-.8)
			_reach_for(Vector2(81,188),hold)
			_other_goal=Vector2(-78.,-56.)*hold
			_blink+=Vector2.ONE*crow*1.52
			_wave=crow
			_target_neck=Vector2(-7,-23)*crow
			_tilt=-.22*crow
			_curl=.18*hold+.28*shake*crow
			return Vector4(8,16,12,0)*breath+Vector4(-13,-8,-19,29)*crow+Vector4(4,-3,-5,0)*_beat(1.16,1.41,1.86)
		"chill":
			var cold=_beat(.02,.38,1.26)
			_mist=_beat(.57,.93,1.83)
			_look=Vector2(.85,.51)
			_curl=-.38*cold
			_tilt=.22*cold*shake
			_reach_for(Vector2(182.,139.+9.*shake),cold)
			_other_goal=Vector2(-141.,-68.+7.*shake)*cold
			_blink+=Vector2.ONE*cold*1.25
			_feet_targets[0].y=-19.*maxf(0.,soft)*cold
			_feet_targets[1].y=-19.*maxf(0.,-soft)*cold
			return Vector4(7*shake,12,8+4*shake,7+7*shake)*cold+Vector4(-4,-6,-8,14)*_mist
		"flurry":
			var panic=smoothstep(.0,.11,age)*(1.-smoothstep(.74,1.04,age))
			_cross=panic
			_look=Vector2.from_angle(13.*age)
			_target_size+=.24*panic
			_curl=.51*shake*panic
			_target_neck=Vector2(-16,9*shake)*panic
			_reach_for(Vector2(142+72*cos(age*19),142+71*sin(age*19)),panic)
			_other_goal=Vector2(-68-48*cos(age*19),-51-53*sin(age*19))*panic
			_claws(absf(soft)*22.*panic,shake*panic*3.)
			_dizzy=_beat(.78,1.04,1.85)
			return Vector4(7*soft,1,13*soft,23)*panic+Vector4(-8,14,9,10)*_dizzy
		"inspect0","inspect1","inspect2","inspect3","inspect4":
			var k=int(action.right(1))
			var dy=[.8,-.81,.16,.63,-.44][k]
			var interest=_beat(0,.23,1.06)
			_look=Vector2(.94 if _folded else -.94,dy).normalized()
			_target_neck=Vector2(_look.x*17.,dy*11)*interest
			_target_size+=.09*interest
			if k==2:_tilt=.12*interest
			if k==4:_curl=.28*shake*interest
			return Vector4(5,dy*4.,dy*9.,[5,11,16,3,20][k])*interest
		"upgrade0","launch":
			_feet_targets[0].y=-10*b
			_curl=.25*soft*hold
			_look=Vector2(.92,.44) if action=="launch" else Vector2(-.45,.89)
			return Vector4(-5,-6,-5,0)*a+Vector4(14,14,6,9)*b+Vector4(1,-6,-7,4)*c
		"upgrade1","win","happy","wow","bonus":
			var hop=sin(PI*clampf((age-.16)/.49,0,1))
			var again=sin(PI*clampf((age-.71)/.37,0,1))
			var great=action in ["win","wow","bonus"]
			_claws((34. if great else 20.)*hop+13*again,hop*soft)
			_target_size+=.14*hop
			if action=="bonus":_dizzy=again
			_flap=hold*(.31+.46*shake)
			_look=Vector2(.75,-.78)
			_spark=hold if great else b
			_reach_for(Vector2(179+21*shake,63),hop if not _folded or great else 0.)
			return Vector4(2,14,6,0)*a+Vector4(-3,1,-9,24)*hop+Vector4(2,-2,-5,14)*again
		"equip2","upgrade2":
			_tilt=.32*b+.14*shake*c
			_target_neck.x=28*b
			_curl=.34*shake*hold
			_steps=b
			_feet_targets[1]=Vector2(-28.,-18.)*b
			_other_goal=Vector2(12.,-9.)*b
			_look=Vector2(-.96,.28) if not _folded else Vector2.RIGHT
			return Vector4(-9,8,7,0)*a+Vector4(25,-6,-9,24)*b+Vector4(-12,10,7,0)*c
		"equip3":
			# Pokazuje, co właśnie założył. Przez moment balansuje na jednej nodze.
			_look=Vector2(.93,.38)
			_reach_for(Vector2(265,159+13*soft),hold)
			_other_goal=Vector2(-29.,-57.)*hold
			_feet_targets[1]=Vector2(-32,-42)*hold
			_tilt=.15*hold*soft
			_curl=.51*hold
			_blink.y+=c*1.42
			_spark=c
			return Vector4(-9,12,10,0)*a+Vector4(25,-2,7+5*soft,18)*hold+Vector4(-4,7,4,0)*_beat(1.19,1.41,1.67)
		"poor","squint":
			_look=Vector2(.7,.74)
			_blink.x=maxf(_blink.x,b*1.35)
			_target_neck=Vector2(12,13)*b
			_curl=-.38*b
			return Vector4(-5,-5,-5,13)*a+Vector4(8,10,9,0)*b+Vector4(-4,1,-2,7)*c
		"bug":
			# Muszka siada na dziobie i ucieka w chwili kłapnięcia.
			var land=smoothstep(.35,1.3,age)
			var dodge=smoothstep(1.81,2.38,age)
			var snap=_beat(1.76,1.91,2.15)
			var tip=_head.transform*Vector2(362,69)
			_bug=Vector2(267+126*sin(age*4.4),-12+46*cos(6*age)).lerp(tip,land)
			_bug+=Vector2(95*sin(dodge*PI),-154*dodge)
			_bug_scale=smoothstep(0,.27,age)*(1.-smoothstep(2.04,2.38,age))
			_look=(_bug-_head.transform*Vector2(296,76)).normalized()
			_cross=.53*land*(1.-dodge)
			_target_neck=Vector2(24,-11)*snap
			_wave=snap
			_tilt=.17*snap
			_blink+=Vector2.ONE*_beat(2.3,2.47,2.67)
			return Vector4(2,-4,-7,4)*_beat(0,.62,1.28)+Vector4(8,-3,-9,24)*snap+Vector4(-5,8,7,0)*_beat(2.14,2.45,2.93)
		"beak","peck":
			var snap=_beat(.01,.12,.27)+_beat(.26,.35,.55)
			_target_neck=Vector2(18,6)*snap
			_cross=hold
			_tilt=.085*soft*hold
			_wave=snap
			return Vector4(10,4,4,23)*snap+Vector4(-4,-7,-5,0)*c
		"eye","wink":
			_blink[pat%2]=maxf(_blink[pat%2],_beat(0,.07,.46)*1.5)
			_cross=hold
			_target_size+=.11*c
			return Vector4(-12,3,6,4)*a+Vector4(-7,-8,-6,9)*b
		"tail","sneeze":
			var sneeze=_beat(.45,.55,.91)
			_cross=b
			_tilt=-.18*b+.25*sneeze
			_curl=.6*shake*hold
			_fly=sneeze
			_claws(10*sneeze,2*sneeze)
			_blink+=Vector2.ONE*sneeze*1.6
			return Vector4(-11,-9,-9,15)*b+Vector4(23,24,21,17)*sneeze+Vector4(-5,-2,-6,1)*c
		"foot","drum","balance":
			var tap=sin(18.*age)*hold
			var height=31. if action=="balance" else 14.
			_feet_targets[pat%2]=Vector2(tap*7.,-absf(tap)*height)
			_flap=.45*tap
			_look=Vector2(-.5,.9)
			_reach_for(Vector2(201,112+17*soft),hold if action=="balance" else 0.)
			return Vector4(7*_flip,-4,9,8)*hold+Vector4(3,3,2,7)*tap
		"wave","salute","wing","primp","groom","straw","shake","crash","recover","soot":
			var late=action in ["straw","crash","recover","soot","shake"]
			var reach=_beat(.21,.6,1.54) if late else _beat(0,.28,1.26)
			if action in ["wave","wing"]:
				_reach_for(Vector2(213+29*soft,106+12*shake),reach)
				_curl=.22*shake*hold
				return Vector4(-1,-9,-8,17)*hold
			if action=="primp":
				_look=Vector2(-.39,.94) if age<.5 else Vector2(.76,-.55)
				_spark=_beat(.46,.78,1.48)
				_flap=.32*soft*hold
				_feet_targets[0]=Vector2(17,-9)*b
				return Vector4(8,9,14,0)*a+Vector4(-7,-10,-9,12)*hold
			var pluck=_beat(.64,.83,1.23)
			var comb=_head.transform*(_comb[1].transform*Vector2(173,61))
			_reach_for(comb+Vector2(-9-31*pluck,10-29*pluck),reach)
			_tilt=.15*pluck-.085*c
			_look=Vector2(-.62,-.82)
			if action=="straw":_straw=1.-smoothstep(1.15,1.5,age)
			if action=="soot" or action=="recover":_dizzy=1.-smoothstep(.29,.98,age)
			if action=="shake" or action=="soot":_drop=hold
			_blink+=Vector2.ONE*a
			_spark=_beat(1.04,1.25,1.72)
			return Vector4(7,14,12,0)*a+Vector4(-3,5,7,5)*reach+Vector4(3,-9,-11,11)*_beat(1.,1.24,1.78)
		"land","drop":
			_blink+=Vector2.ONE*a
			return Vector4(4,17,9,0)*a+Vector4(-4,-6,-7,7)*b+Vector4(3,2,3,0)*c
		"fear":
			_target_size+=.13*hold
			_tilt=-.13*hold
			_drop=hold
			_target_neck=Vector2(-19+3*shake,5)*hold
			_curl=-.42*hold
			return Vector4(-13+2*shake,11,5,11)*hold+Vector4(9,-9,-9,12)*_beat(1.,1.3,1.9)
		"peek","dizzy","crest","tickle":
			_cross=hold if action!="peek" else 0.
			_look=Vector2(cos(age*10),sin(age*10)) if action=="dizzy" else Vector2(-.32,-.86)
			_dizzy=hold if action=="dizzy" else 0.
			_target_neck=Vector2(9*soft,3*shake)*hold
			_tilt=.16*soft*hold
			_curl=-.26*soft*hold
			return Vector4(-4,6*soft,8*soft,12+10*soft)*hold
		"nap":
			var yawn=_beat(0,.64,1.62)
			var sleep=smoothstep(.86,1.48,age)*(1.-smoothstep(5.68,5.85,age))
			_zz=sleep
			_blink+=Vector2.ONE*maxf(1.6*yawn,sleep)
			_tilt=-.09*sleep
			_curl=-.5*sleep
			return Vector4(-6,-9,-11,27)*yawn+Vector4(7,14,14+2*soft,1)*sleep+Vector4(3,-14,-13,23)*_beat(5.74,5.93,6.45)
		"wake":
			_target_size+=.17*b
			_claws(16*b)
			return Vector4(-6,-6,-9,22)*b
		"reel","forge":
			_look=Vector2(.68+.25*sin(suspense*17.),-.74) if action=="reel" else Vector2(1.,.04)
			var tension=_beat(0,.2,1.5) if action=="forge" else suspense
			_target_size+=.14*tension
			_target_neck=Vector2(18,-4)*tension
			_tilt=-.064*tension
			if action=="forge":_blink.x=maxf(_blink.x,b*1.6)
			return Vector4(8,4+shake,-5,16)*tension
	return Vector4.ZERO

func _process(dt):
	if not is_visible_in_tree():return
	dt=minf(dt,.07)
	_t+=dt
	age+=dt
	idle+=dt
	_next-=dt
	_attention-=dt
	_blinks-=dt
	if _blinks<-.16:_blinks=rng.randf_range(1.7,4.7)
	if tracking and held.is_empty():
		var pointer=get_parent().get_local_mouse_position()
		if not _cursor.is_finite() or pointer.distance_squared_to(_cursor)>2.25:watch(pointer)
	# Ruch myszy budzi pilota, ale nie zeruje odliczania do kolejnego występu.
	if _next<0 and held.is_empty() and (tracking or idle>2.65) and action not in ["reel","forge"]:
		if idle>_sleep_at and not _folded:
			react("nap")
			_next=7.6
			_sleep_at=idle+rng.randf_range(21.,31.)
		else:react(_pick_idle())
	var ease=1.-exp(-19.*dt)
	_bug_scale=0.
	_blink=Vector2.ONE if _blinks<=0. and _blinks>-.115 else Vector2.ZERO
	_target_size=1.
	_target_neck=Vector2.ZERO
	_cross=0.
	_offset=Vector2.ZERO
	_other_goal=Vector2.ZERO
	_plane=0.
	_steps=0.
	_mist=0.
	_feet_targets.fill(Vector2.ZERO)
	_reach_target=0.
	_spark=0.
	_drop=0.
	_straw=0.
	_wave=0.
	_zz=0.
	_fly=0.
	_dizzy=0.
	_tilt=0.
	_curl=0.
	_flap=.038*sin(_t*3.)
	var breath=sin(_t*3.)
	var p=Vector4(1.5*sin(_t*1.6),2.2*breath,.98*breath,0)
	_look=Vector2.RIGHT
	if _attention>0 and _cursor.is_finite():
		var vector=transform.affine_inverse()*_cursor
		_look=(vector-_head.transform*Vector2(296,76)).limit_length(67.)/67.
		p+=Vector4(_look.x*4.,2.*_look.y,_look.y*6.,0)
		if tracking and age>1.95 and held.is_empty():
			var tip=_head.transform*Vector2(378,93)
			if vector.distance_to(tip)<53.:
				_bait+=dt
				if _bait>.34:
					react("peck")
					_bait=0.
			else:_bait=0.
			_cross=1.-smoothstep(8.,53.,vector.distance_to(_head.transform*Vector2(295,74)))
	if held!="":
		_look=Vector2(-.67,-.76)
		_target_size=1.15
		var strength=clampf((lift.length()+pull.length())/83.,0.,1.)
		_target_neck=pull*.36 if held=="crest" else Vector2(-6,4)
		_curl=.31*sin(22*_t)*strength
		var swing=clampf(-speed.x*.076,-36.,36.)*strength
		_feet_targets[0]=Vector2(swing+sin(21*_t)*24,11+14*sin(16*_t))*strength
		_feet_targets[1]=Vector2(swing-7+cos(21*_t)*23,8-16*sin(16*_t))*strength
		_reach_for(Vector2(233+swing,133+25*sin(_t*18.)),strength)
		p+=Vector4(1.,7.,-5.,17.+5.*sin(18.*_t))*strength
	elif age<1.95 or action in ["nap","reel","forge"] or (action=="bug" and age<3.):p+=_doodle()
	dangling=lerpf(dangling,clampf(lift.length()/45.,0.,1.),ease)
	_neck_shift=_neck_shift.lerp(_target_neck,ease)
	_pull=_pull.lerp(pull,ease)
	_size=lerpf(_size,_target_size,ease)
	_converge=lerpf(_converge,_cross,ease)
	_reach=lerpf(_reach,_reach_target,ease)
	_wrist=_arm_target if _reach<.055 else _wrist.lerp(_arm_target,ease)
	for i in 2:
		_toes[i]=_toes[i].lerp(_feet_targets[i],ease)
		_blink[i]=clampf(_blink[i],0.,1.)
	apply_pose(p,dt)
	_bits.queue_redraw()

func part_at(point:Vector2)->String:
	var face=_head.transform.affine_inverse()*point
	for i in 2:
		if face.distance_to(EYES[i])<=25.:
			pat=i
			return "eye"
	if Rect2(243,88,143,32).has_point(face):return "beak"
	for i in 3:
		var q=_comb[i].transform.affine_inverse()*face
		var v=(q.x-76.)/203.
		if v<0. or v>1.01:continue
		var y=[16.+65.*pow(maxf(0.,(v-.35)/.65),2.),59.+28.*v*v,119.-29.*v][i]
		if q.x>=[121,71,109][i] and absf(q.y-y)<[18,21,19][i]:return "crest"
	var torso=point-_torso.position
	if Rect2(19,116,68,71).has_point(torso):return "tail"
	if (torso-Vector2(120,174)).length()<40:return "tickle"
	if _rear and (_rear.transform*Vector2(294,224)).distance_to(point)<24.:return "wing"
	if Geometry2D.get_closest_point_to_segment(point,SHOULDER+_torso.position,_hand.transform*HAND).distance_to(point)<17.:return "wing"
	if Geometry2D.get_closest_point_to_segment(point,_torso.position+Vector2(140,167),_head.transform*HINGE).distance_to(point)<16.:return "tickle"
	for i in 2:
		if Rect2(58 if i==1 else 180,251,109 if i==1 else 78,43).has_point(_feet[i].transform.affine_inverse()*point):
			pat=i
			return "foot"
	return ""

func _stroke(a:Vector2,b:Vector2,col:Color,w:float):
	_bits.draw_line(a,b,EDGE,w+3.,true)
	_bits.draw_line(a,b,col,w,true)

func _draw_dart():
	var center=_hand.transform*HAND
	var angle=-.5
	if age>.5 and age<1.10:
		var f=(age-.5)/.6
		var a=_throw+Vector2(82,-201)
		var b=_bonk+Vector2(127,-167)
		center=_throw.bezier_interpolate(a,b,_bonk,f)
		angle=_throw.bezier_derivative(a,b,_bonk,f).angle()
	elif age>=1.10:
		var f=age-1.10
		center=_bonk+Vector2(f*177.,f*(714.*f-167.))
		angle=2.19-9.*f
	# Zagięcie biegnie od końca lewego skrzydła aż po czubek samolotu.
	var tr=Transform2D(angle,center).scaled_local(Vector2.ONE*1.35*_plane)
	var tip=tr*Vector2(28,0)
	var left=tr*Vector2(-28,-20)
	var keel=tr*Vector2(-12,1)
	var right=tr*Vector2(-21,22)
	var fin=tr*Vector2(-8,12)
	_bits.draw_colored_polygon(PackedVector2Array([left,tip,keel]),Color("#fff8df"))
	_bits.draw_colored_polygon(PackedVector2Array([keel,tip,right]),Color("#ff8141"))
	_bits.draw_colored_polygon(PackedVector2Array([keel,tip,fin]),Color("#ae4039"))
	_bits.draw_polyline(PackedVector2Array([left,tip,right,keel,left]),EDGE,3.8*_plane,true)
	_bits.draw_polyline(PackedVector2Array([keel,tip,fin]),EDGE,2.4*_plane,true)

func _accents():
	var top=_head.transform*Vector2(335,41)
	if _plane>.03:_draw_dart()
	if _mist>.03:
		var tip=_head.transform*Vector2(367,99)
		for i in 5:
			var q=clampf((age-.57-.09*i)/.89,0.,1.)
			var center=tip+Vector2(12.+94.*q,2.-39.*q*q+7.*sin(q*10.+i))
			var radius=sin(PI*q)*(8.+11.*q)
			if radius>.1:_bits.draw_circle(center,radius,Color(.86,.97,1.,.72*_mist),true,-1,true)
	if _steps>.04:
		for i in 5:
			var f=fposmod(age*2.9+i*.2,1.)
			var start=Vector2(71,280)+Vector2(-76.*f,-(10.+i*8.)*f)
			var r=(4.+i*1.1)*sin(PI*f)*_steps
			if r>.3:_bits.draw_circle(start,r,Color(.97,.9,.72,.81),true,-1,true)
	if _bug_scale>.04:
		var r=_bug_scale
		for i in [-1,1]:
			var wing=_bug+Vector2(i*6.,-7.+2.5*sin(71.*age))*r
			_bits.draw_circle(wing,5.6*r,EDGE,true,-1,true)
			_bits.draw_circle(wing,4.1*r,Color("#a3f4fc"),true,-1,true)
		_bits.draw_circle(_bug,6.8*r,EDGE,true,-1,true)
		_bits.draw_circle(_bug+Vector2(2,-1)*r,2.7*r,Color("#fff6e3"),true,-1,true)
	if _straw>0:
		# Słomka tkwi między piórami, przechodzi do dłoni i odlatuje.
		var e=maxf(0.,age-.92)
		var pin=_head.transform*(_comb[1].transform*Vector2(173,58))
		var pos=pin.lerp(_hand.transform*HAND,smoothstep(.35,.68,age)) if e==0. else _release+Vector2(-164*e,265*e*e-232*e)
		if e==0.:_release=pos
		var d=Vector2.from_angle(-2.04+e*7.9)*_straw
		_stroke(pos-16*d,pos+63*d,Color("#ffc842"),5.)
		for i in 3:
			var a=pos+d*(38+9*i)
			_stroke(a,a+15*d.rotated(.65 if i%2 else -.65),Color("#ffe780"),4.)
	if _spark>0:
		for i in 3:
			var p=top+Vector2(-56+i*38,-5.-sin(i*1.6)*17.)
			var d=Vector2.from_angle(_t*3.+i)*(7+4*i)*_spark
			_stroke(p-d,p+d,Color("#ffd536"),3.)
			_stroke(p-d.orthogonal(),p+d.orthogonal(),Color("#fff6af"),3.)
	if _wave>0.:
		var end=_head.transform*Vector2(387,91)
		for j in 3:
			var d=Vector2.from_angle((j-1)*.52)
			_stroke(end+6*d,end+(7+15*_wave)*d,Color("#ffcd40"),3.)
	if _zz>0.:
		for i in 3:
			var t=fposmod(age*.61+.33*i,1.)
			var r=(6.+9.*t)*_zz*sin(t*PI)
			if r<1.:continue
			var x=top+Vector2(sin(t*TAU)*11,13-103*t)
			var line=PackedVector2Array([x+Vector2(-r,-r),x+Vector2(r,-r),x+Vector2(-r,r),x+Vector2(r,r)])
			_bits.draw_polyline(line,EDGE,6.,true)
			_bits.draw_polyline(line,Color("#fffcdd"),3.,true)
	if _dizzy>0.:
		for i in 3:
			var a=age*9.+i*TAU/3.
			var p=top+Vector2(-48+58*cos(a),-18+11*sin(a))
			_bits.draw_circle(p,8*_dizzy,EDGE,true,-1,true)
			_bits.draw_circle(p,5*_dizzy,Color("#ffcd40"),true,-1,true)
	if _drop>0 or _fly>0:
		for i in 4:
			var v=Vector2.from_angle(-.7-.41*i)
			var p=top+24*v+v*(age*51.+i*9)+Vector2(0,age*age*59)
			if _fly>0:p=_head.transform*Vector2(348,111)+v.rotated(1.48)*(age-.42)*169
			_stroke(p,p+v*maxf(_fly,_drop)*9,Color("#87edff"),maxf(_fly,_drop)*6.)
	if _charred and age<2.5:
		for j in 6:
			var a=fposmod(.83*age+j*.21,1.)
			_bits.draw_circle(top+Vector2(-103+23*sin(7.*a+j),15-85*a),9+13*a,Color(.25,.23,.27,.54*(1.-a)),true,-1,true)
