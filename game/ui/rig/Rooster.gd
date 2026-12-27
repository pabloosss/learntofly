extends Node2D
## Kości w przestrzeni oryginalnego rysunku. Głowa ma własny przegub przy
## koralach, łokcie i kolana rozwiązujemy względem celów dłoni i stóp.
const Ink=preload("res://ui/rig/PilotInk.gd")
const EDGE=Color("#241631")
const CREST=Vector2(279,87)
const HINGE=Vector2(253,98)
const SHOULDER=Vector2(119,171)
const HAND=Vector2(229,224)
const ANKLES=[Vector2(202,269),Vector2(87,272)]
const EYES=[Vector2(311,72),Vector2(280,79)]
const ROOTS=[Vector2(142,174),Vector2(110,176)]
var _head=Node2D.new()
var _torso=Node2D.new()
var _tail=Node2D.new()
var _throat=Node2D.new()
var _jaw=Node2D.new()
var _wing:Node2D
var _back:Node2D
var _hand=Node2D.new()
var _sleeve=Node2D.new()
var _scarf:Node2D
var _feet=[]
var _legs=[]
var _comb=[]
var _eyes=[]
var _neck=[]
var _arm=[]
var _rear:Node2D
var dangling=0.
var _pupils=[]
var _lids=[]
var _stare=[Vector2.RIGHT,Vector2.RIGHT]
var _folded=false
var _feather_speed=Vector3.ZERO
var _bend=Vector3.ZERO
var _tilt=0.
var _gaze=Vector2.RIGHT
var _t=0.
var _lag=0.
var _pose=Vector4.ZERO
var _open=Vector2.ONE
var _reach=0.
var _wrist=Vector2.ZERO
var _offset=Vector2.ZERO
var _bounce=Vector2.ZERO
var _other_wing=Vector2.ZERO
var _other_goal=Vector2.ZERO
var _toes=[Vector2.ZERO,Vector2.ZERO]
var _flap=0.
var _curl=0.
var _blink=Vector2.ZERO
var _pull=Vector2.ZERO
var _neck_shift=Vector2.ZERO
var _look=Vector2.RIGHT
var _size=1.
var _converge=0.

func assemble(shade:String,free:bool,polar:bool):
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_folded=free
	for i in 2:
		_legs.append(_line(16+i,7+i,Color("#fc9a10" if i==0 else "#ffbf06")))
		var foot=Node2D.new()
		add_child(foot)
		_feet.append(foot)
	Ink.layer(_feet[0],"footB",Ink.REAR_FOOT,Rect2i(177,247,83,44))
	Ink.layer(_feet[1],"footA",Ink.FRONT_FOOT,Rect2i(54,245,114,49))
	if free:
		_back=Node2D.new()
		add_child(_back)
		Ink.layer(_back,"back",Ink.BACK_WING,Rect2i(78,133,85,54),shade)
	else:
		_arm=_line(16,7,Color("#d4cfc8"))
	_neck=_line(17,8,Color(shade))
	add_child(_head)
	if polar:
		_scarf=Node2D.new()
		_head.add_child(_scarf)
		Ink.layer(_scarf,"scarf",Ink.SCARF,Rect2i(68,111,150,43))
		Ink.layer(_head,"knot",Ink.KNOT,Rect2i(187,103,49,49))
	_head.add_child(_throat)
	Ink.layer(_throat,"wattle",Ink.WATTLE,Rect2i(231,89,61,62))
	for i in 3:
		var c=Node2D.new()
		_head.add_child(c)
		_comb.append(c)
		Ink.layer(c,"comb%d"%i,[Ink.HIGH,Ink.MID,Ink.LOW][i],[Rect2i(112,0,190,88),Rect2i(62,23,230,83),Rect2i(102,61,189,77)][i])
	_head.add_child(_jaw)
	Ink.layer(_jaw,"jaw",Ink.JAW,Rect2i(244,80,93,47))
	Ink.layer(_head,"beak",Ink.BEAK,Rect2i(233,38,157,92))
	for i in 2:
		var eye=Node2D.new()
		_head.add_child(eye)
		_eyes.append(eye)
		Ink.layer(eye,"eye%d"%i,Ink.FAR if i==0 else Ink.NEAR,Rect2i(247,35,98,79))
		_pupils.append(Ink.layer(eye,"iris",Ink.PUPIL,Rect2i(286,72,16,20)))
		_lids.append(Ink.layer(eye,"lid",Ink.BLINK,Rect2i(255,66,50,31)))
	if polar:Ink.layer(_head,"cap",Ink.GOGGLES,Rect2i(227,9,108,95))
	add_child(_tail)
	Ink.layer(_tail,"tail",Ink.TAIL,Rect2i(13,116,100,80))
	add_child(_torso)
	Ink.layer(_torso,"body",Ink.BODY,Rect2i(59,130,113,77),shade)
	if not free:
		_rear=Node2D.new()
		add_child(_rear)
		Ink.layer(_rear,"backHand",Ink.BACK_HAND,Rect2i(273,198,62,54),shade)
	else:
		_wing=Node2D.new()
		add_child(_wing)
		Ink.layer(_wing,"fold",Ink.FOLDED,Rect2i(62,140,95,58),shade)
	add_child(_sleeve)
	Ink.layer(_sleeve,"sleeve",Ink.SLEEVE,Rect2i(90,144,144,94),shade)
	add_child(_hand)
	Ink.layer(_hand,"hand",Ink.HAND,Rect2i(199,198,67,54),shade)
	apply_pose(Vector4.ZERO,0.)

func _line(a:int,b:int,tone:Color)->Array:
	var pair=[]
	for i in 2:
		var line=Line2D.new()
		line.width=a if i==0 else b
		line.default_color=EDGE if i==0 else tone
		line.antialiased=true
		line.joint_mode=Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode=Line2D.LINE_CAP_ROUND
		line.end_cap_mode=Line2D.LINE_CAP_ROUND
		line.points=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
		add_child(line)
		pair.append(line)
	return pair

func _joint(pair:Array,a:Vector2,k:Vector2,b:Vector2):
	for line in pair:
		line.set_point_position(0,a)
		line.set_point_position(1,k)
		line.set_point_position(2,b)

func _ik(pair:Array,a:Vector2,b:Vector2,upper:float,lower:float):
	var ab=b-a
	var d=maxf(.01,ab.length())
	var along=clampf((upper*upper-lower*lower+d*d)/(2.*d),0.,upper)
	var h=sqrt(maxf(0.,upper*upper-along*along))
	_joint(pair,a,a+(ab*along+Vector2(ab.y,-ab.x)*h)/d,b)

func _pin(bone:Node2D,pivot:Vector2,angle:float,shift=Vector2.ZERO,sc=Vector2.ONE):
	bone.rotation=angle
	bone.scale=sc
	bone.position=pivot+shift-(pivot*sc).rotated(angle)

func _face(dt:float):
	var point=_head.transform*HINGE
	var start=_torso.position+Vector2(141,169)
	var mid=start.lerp(point,.46)+Vector2(-1,-1)
	if _folded:mid+=Vector2(-13,-12)
	_joint(_neck,start,mid+_neck_shift*.10,point)
	var lag=clampf(_lag-_head.rotation,-.28,.28)
	_pin(_throat,Vector2(272,97),lag*.85+.026*sin(_t*3.1))
	_pin(_jaw,HINGE,deg_to_rad(_pose.w))
	_jaw.visible=_pose.w>1.
	if _scarf:_pin(_scarf,Vector2(207,129),.72*lag+.061*sin(_t*3.2))
	# Krótsze lotki reagują szybciej, każda ma własną prędkość i ugięcie.
	for i in 3:
		var pull=[.72,1.,.86][i]
		var target=(lag*.62+_tilt)*pull+.018*sin(_t*3.4-.6*i)-_pull.y*pull/173.
		var left=minf(dt,.08)
		while left>.00001:
			var h=minf(left,1./120.)
			_feather_speed[i]+=((target-_bend[i])*(269.-35.*i)-_feather_speed[i]*(19.-i))*h
			_bend[i]+=_feather_speed[i]*h
			left-=h
		_pin(_comb[i],CREST,_bend[i],Vector2.ZERO,Vector2(1.-_pull.x*pull/185.,1.))
	_gaze=_gaze.lerp(_look,1.-exp(-22.*dt))
	for i in 2:
		var center=EYES[i]
		var gaze=_gaze.lerp(Vector2(-1 if i==0 else 1,.22),_converge)
		_stare[i]=_stare[i].lerp(gaze,1.-exp(-(28.+i*17.)*dt))
		_open[i]=lerpf(_open[i],1.-_blink[i],1.-exp(-47.*dt))
		var h=_open[i]
		_pin(_eyes[i],center,0.,Vector2.ZERO,Vector2(1.+.035*(_size-1.),(.82+.18*h)*_size))
		_pupils[i].visible=h>.39
		_pupils[i].scale=Vector2(1.,h)/3.
		var glance:Vector2=_stare[i]*Vector2(12.5+i*1.6,10.)
		# Bliższe oko zasłania brzeg drugiego. Źrenica zostaje widoczna.
		if i==0:glance.x=maxf(-1.6,glance.x)
		_pupils[i].position=center+glance-Vector2(8,10*h)
		_lids[i].visible=h<=.39
		_lids[i].position=center-Vector2(25,13)

func apply_pose(p:Vector4,dt:float):
	_pose=_pose.lerp(p,1.-exp(-22.*dt))
	_bounce=_bounce.lerp(_offset,1.-exp(-19.*dt))
	_torso.position=Vector2(_pose.x,_pose.y)+_bounce
	var body=_torso.position
	_pin(_tail,Vector2(92,170),_curl+.045*sin(_t*4.)+.003*_pose.y,body)
	for i in 2:
		var ankle=ANKLES[i]
		var shift=_toes[i]+(Vector2(-36,29) if _folded else Vector2.ZERO)
		_pin(_feet[i],ankle,clampf(-_toes[i].y*.017,-.58,.65),shift)
		_ik(_legs[i],body+ROOTS[i],ankle+shift,82 if i==0 else 66,79 if i==0 else 106)
	var neck=body+_neck_shift+(Vector2(-44,13) if _folded else Vector2.ZERO)
	_pin(_head,HINGE,deg_to_rad(_pose.z),neck+Vector2(-.65*_pose.z,1.35*_pose.z))
	_lag=lerpf(_lag,_head.rotation,1.-exp(-7.*dt))
	_face(dt)
	var start=body+SHOULDER
	var grip=HAND
	if _folded:
		_pin(_back,Vector2(139,168),_flap*.72,body)
		_pin(_wing,Vector2(138,171),_flap,body)
		_wing.visible=_reach<.1
		grip=start+Vector2(-39,9)
	else:
		var flutter=Vector2(-32+23*sin(_t*17.),-65+33*cos(_t*15.))*dangling
		_other_wing=_other_wing.lerp(_other_goal,1.-exp(-22.*dt))
		flutter+=_other_wing*(1.-dangling)
		_ik(_arm,body+Vector2(145,162),Vector2(294,224)+flutter,105,72)
		_pin(_rear,Vector2(294,224),-.55*dangling+.006*_other_wing.y,flutter)
	_hand.visible=not _folded or _reach>=.1
	_sleeve.visible=_hand.visible
	if _hand.visible:
		var wrist=grip.lerp(_wrist,_reach)
		var ref=HAND-SHOULDER
		var aim=wrist-start
		var rot=ref.angle_to(aim)
		# Ściśnięcie tylko wzdłuż osi ręki. Dłoń zachowuje rozmiar.
		var basis=Transform2D(aim.angle(),Vector2(maxf(.18,aim.length()/ref.length()),1.),0.,start)
		_sleeve.transform=basis*Transform2D(-ref.angle(),(-SHOULDER).rotated(-ref.angle()))
		_pin(_hand,HAND,rot*.56,wrist-HAND)
