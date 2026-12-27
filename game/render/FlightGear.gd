extends RefCounted

## Warstwy pojazdu, skrzydła, silnika i ładunku podczas lotu.
## Identyfikatory i mocowania pochodzą z tego samego modelu co w warsztacie.
const Model = preload("res://render/GearModel.gd")
const Camera = preload("res://view/camera/FlightCamera.gd")
const World = preload("res://world/World.gd")
const WING_SCALE = 0.66
const ENGINE_SCALE = 0.293
var wheels = preload("res://render/VehicleMotion.gd").new()
var kicked_at := -1.0
var rotor_phase := 0.0
var umbrella := 0.0


func advance(v, dt: float, cut: bool) -> void:
	if v.equip[3]=="parasol":
		var target=1.0 if v.f.vy<0 else 0.0
		umbrella=target if cut else move_toward(umbrella,target,maxf(0,dt)*5.0)
	if v.f.gear[1]=="fan":
		var rate=v.f.get("rotor_power",1.0)
		rotor_phase=fmod(rotor_phase+maxf(0,dt)*rate,TAU)


func release(v) -> void:
	# Koła zatrzymują się na progu. Pojazd zostaje w świecie również po nawrocie.
	if v.camera.ramp_lip< -125 or v.camera.ramp_lip>1520 or v.camera.rail(1)>965:return
	var age=maxf(0.0,v.f.t-World.RAMP_TIME)
	var q=1.0-52.0*smoothstep(.0,.42,age)/v.camera.ramp_length
	var x=v.camera.ramp_lip-(1.0-q)*v.camera.ramp_length
	var y=v.camera.rail(q)
	vehicle(v, v.equip[0],Vector2(x,y),v.camera.slope(q),age)
	v._reset()
	if age>.46:return
	for i in 12:
		var t=clampf((age-.05*v._rand(130+i))/.4,0,1)
		var d=-1.0 if i%2 else 1.0
		var px=v.camera.ramp_lip+d*t*(20+v._rand(50+i)*94)
		var py=v.camera.rail(1)-8-t*(v._rand(30+i)*60+28)+31*t*t
		var r=3+9*t
		v._oval(px,py,r,r*.75,Color(1.0,.95,.81,.72*sin(PI*t)*(1.0-t)))


func vehicle(v, id: String, center: Vector2, angle: float, released = -1.0) -> float:
	var frame=Transform2D(angle,Vector2(v.zoom,v.zoom),0.0,center)
	var r=Rect2(Vector2(-220,-228)*Camera.CAR_SCALE, Model.CELL*Camera.CAR_SCALE)
	if not v.motion:
		Model.vehicle(v,id,r,-1,0,0,0,frame,0,v.f.get("mounts", {}))
		return 0.0
	if v.f.get("kicked",false) and kicked_at<0:kicked_at=v.clock
	var kick=0.0 if kicked_at<0 else 1.0-smoothstep(.035,.31,v.clock-kicked_at)
	var travel=wheels.distance(v.camera,v.f.ramp,v.f.get("run_speed",16.0))
	var speed=smoothstep(.05,.87,v.f.ramp)
	# Docisk w dolinie i odciążenie na progu nie zmieniają położenia osi.
	var spring=5.0*smoothstep(.53,.79,v.f.ramp)*(1.0-smoothstep(.86,1.0,v.f.ramp))+2.0*kick
	if released>=0:
		var retreat=52.0*smoothstep(0,.42,released)
		travel-=retreat/(Camera.CAR_SCALE*v.zoom*maxf(.6,cos(angle)))
		spring=-6.0*sin(24*released)*exp(-9*released)
		speed=1.0-smoothstep(0,.26,released)
	if id in Model.Vehicles.RUNNERS:spring=0.0
	Model.vehicle(v,id,r,v.clock,travel,speed,spring,frame,kick,v.f.get("mounts", {}))
	return spring


func _paint(v, id: String, rect: Rect2, phase: float) -> void:
	Model.paint(v, id, rect, phase, true, v.f.get("mounts", {}), v.clock if v.motion else -1.0)


func wing(v, id: String) -> void:
	var origin_w=Vector2(-224,-300)*WING_SCALE
	for x in [164,288]:
		var a=origin_w+Vector2(x,165)*WING_SCALE
		var b=Vector2(-25 if x==164 else 5,-2)
		v.draw_line(a,b,v.DARK,3.8,true)
		v.draw_line(a,b,Color("#d4ae73"),1.25,true)
	_paint(v,id,Rect2(origin_w,Model.CELL*WING_SCALE),rotor_phase*8)
	if id=="kite":
		# Wstążka za lewym rogiem. Jej końcówka reaguje na prędkość.
		var a=origin_w+Vector2(22,196)*WING_SCALE
		for i in 3:
			var b=a+Vector2(-15,4+7*sin(v.clock*12-i*1.7))
			v.draw_line(a,b,v.DARK,1.9,true)
			if i==1:
				v._poly([b.x-6,b.y-6,b.x+6,b.y+4,b.x-6,b.y+6],v.RED,v.DARK,1.6)
			a=b


func _exhaust(v, id: String, x: float, y: float) -> void:
	# Zapłon i odcięcie pochodzą wprost z Sim. Dysza wszystkich modeli
	# wypada w tym samym punkcie, również po pełnym obrocie.
	if not v.f.boost:return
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
		core=v.WHITE
	for j in 10:
		var age=fposmod(j*.1+v.clock*1.93,1.0)
		var xx=x-190*age
		var yy=y+sin(j*3.4)*age*23
		var alpha=(1-age)*.84
		if gas:
			v._dot(xx,yy,2+v._rand(j)*6,Color(.9,1,1,alpha*.67),Color(.96,1,1,alpha),1.6)
		elif air:
			v._line(xx,yy,xx+age*38,yy*.82,Color(.96,1,1,alpha),2+age*2)
		else:
			var c=v.WHITE if id!="omega_engine" else hot
			v._oval(xx,yy,6+age*11,5+age*10,Color(c,alpha*.67))
	if gas or air:
		for side in [-1,0,1]:
			var end=x-61-12*sin(v.clock*19+side*2)
			v._line(x,y+side*2,end,y+side*11,Color("#bdfaffbd"),4.5)
		return
	if v.f.mode==2:
		for i in 12:
			var age=fposmod(v.clock*2.5+i*.38,1.0)
			var xx=x-23-160*age
			var yy=y+sin(21*i)*54*age
			v._line(xx,yy,xx+12,yy*.88,Color("#ffdd6e") if i%2 else v.WHITE,2.1)
	var length=96+16*sin(v.clock*34)
	v._poly([x+3,y-9,x-26,y-11,x-71,y-10,x-54,y-6,x-length,y,x-45,y+5,x-72,y+12,x-24,y+10,x+3,y+8],hot,edge,2)
	v._poly([x+2,y-5,x-22,y-6,x-66,y,x-20,y+6,x+2,y+5],core)


func motor(v, id: String) -> void:
	if id=="none_boost":return
	var nozzle=Vector2(-130,-9)
	var corner=nozzle-Vector2(32,130)*ENGINE_SCALE
	v._line(-53,-8,-6,4,v.DARK,7)
	v._line(-53,-8,-6,4,Color("#b4b8ac"),3)
	_exhaust(v, id,nozzle.x,nozzle.y)
	_paint(v,id,Rect2(corner,Model.CELL*ENGINE_SCALE),0)


func payload(v, id: String) -> void:
	if id=="none_load" or v.f.gear[3]=="none":return
	if id=="parasol":
		# Rozwija się za skrzydłem, po przeciwnej stronie niż dziób.
		var open=smoothstep(.0,1.,umbrella)
		var handle=Vector2(-61,-48)
		v.draw_line(Vector2(-19,-8),handle,v.DARK,3.8,true)
		var top=handle+Vector2(-155,-34)*open
		v.draw_line(handle,top,v.DARK,3.5,true)
		if open<.5:
			var dim=Model.CELL*.34
			_paint(v,"parasol_folded",Rect2(top-Vector2(dim.x*.86,dim.y*.5),dim),0)
		else:
			var k=lerpf(.27,.44,open)
			_paint(v,id,Rect2(top-Vector2(230,214)*k,Model.CELL*k),0)
		return
	var k=.232 if id in ["cornbag","potato","spring","meteor"] else .215
	var h=lerpf(22.0,41.0,smoothstep(.05,1.9,v.f.y))
	var swing=v.pilot_motion.hanger.point.x if v.motion else 0.
	var center=Vector2(8,2)+Vector2(0,h-2.).rotated(-swing)
	for side in [-1,1]:
		var a=Vector2(12+12*side,2)
		v.draw_line(a,center+Vector2(16*side,-6),v.DARK,3.4,true)
	var dim=Model.CELL*k
	if id=="spring":
		dim.y*=lerpf(.49,1.,smoothstep(.0,.85,v.f.y))
	_paint(v,id,Rect2(center-dim*.5,dim),0)
