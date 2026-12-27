extends Control

## Podgląd na stole w warsztacie. Wspólne modele i punkty mocowań
## z FlightView. Podwozie wyznacza miejsce stóp i wysokość drążka.
const Model = preload("res://render/GearModel.gd")
const Ink = preload("res://ui/rig/PilotInk.gd")
const Costumes = preload("res://render/Costumes.gd")
const Meta = preload("res://progression/Expeditions.gd")
const EDGE = Color("#241731")
const STEEL = Color("#91a1ac")
const TABLE_Y = 490.0
var _mounts={}
var _wheel_roll = 0.0
var _car: String
var _canopy: String
var _engine: String
var _cargo: String
var _deck: float
var _body
var _wing=Node2D.new()
var _home=Vector2.ZERO
var _anchor=Vector2.ZERO
var _dragging=false
var _time=0.
var _action=""
var _last_tap=-5.
var _taps=0
var _aim=Vector2.ZERO
var _turns: bool
var _hull: Rect2
var _height: float
var _handle: Node2D
var _worn: Array

func setup(u) -> void:
	size = Vector2(720, 500)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_worn = range(4).map(func(i):return u.gear(i).id)
	if u.s.act==2:
		for id in _worn:_mounts[id]=Model.Gear.mask(u.s,id)
	_wing.draw.connect(_paint_wing)
	add_child(_wing)
	var shade=Color(Meta.SKINS[u.s.get("skin",0)].shade)
	# Drążek zostaje na podwoziu, gdy gracz unosi ptaka.
	_handle=Node2D.new()
	add_child(_handle)
	Ink.layer(_handle,"bar",Ink.BAR,Rect2i(184,198,181,54))
	_body=Costumes.actor(self,u.platform.visual(u.s),u.s.motion,false,u.s.act==2,shade)
	_assemble(_worn)
	_body.tracking=true
	set_process_input(u.s.motion)
	set_process(u.s.motion)

# Przymiarka części z katalogu. Pusty identyfikator zdejmuje przymiarkę.
func try_part(slot:int,id:String="") -> void:
	var parts=_worn.duplicate()
	if id!="":parts[slot]=id
	_assemble(parts)
	_wing.queue_redraw()
	queue_redraw()

func _parts() -> Array:
	return [_car,_canopy,_engine,_cargo]

func _assemble(parts:Array) -> void:
	_car=parts[0]
	_canopy=parts[1]
	_engine=parts[2]
	_cargo=parts[3]
	_turns = Model.ENDS.has(_canopy)
	# Pozycja toru to y=228 w lokalnym układzie modelu podwozia.
	var chassis_scale = Vector2(1.32, 1.32)
	_hull = Rect2(Vector2(360, TABLE_Y) - Vector2(220,228)*chassis_scale, Model.CELL*chassis_scale)
	_deck = _hull.position.y + Model.FOOT_Y[_car] * chassis_scale.y
	_height = 1.02 if _turns else 1.28
	var top = 36.0 if _turns else 20.0
	if _canopy in ["napkin", "bag", "duck", "cloth", "alba", "ray"]:
		top = 48.0
	_wing.position = Vector2(0, 7.0 - top * _height)
	_wing.scale.y = _height / (720.0 / Model.CELL.x)
	var stretch=Vector2(1.03,clampf((_deck-96.)/285.,.84,1.10))
	_home=Vector2(207,_deck+3.-285.*stretch.y)
	_handle.position=_home
	_handle.scale=stretch
	_body.position=_home
	_body.scale=stretch

func look_at_part(target:Vector2):
	if is_processing() and _body.held.is_empty():_body.watch(target)

func react(action:String):
	if not is_processing() or not _body.held.is_empty():return
	if action=="launch" and _body.age<.9:return
	_action=action
	_body.react(action)

func _input(e):
	if e is InputEventMouseMotion and not _body.held.is_empty():
		_drag(make_input_local(e).position)
		get_viewport().set_input_as_handled()
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if _body.held.is_empty():return
		_release()
		get_viewport().set_input_as_handled()
		return
	var pointer=make_input_local(e).position
	var point=_body.transform.affine_inverse()*pointer
	var part=_body.part_at(point)
	if part.is_empty():return
	get_viewport().set_input_as_handled()
	_taps=_taps+1 if _time-_last_tap<.66 else 1
	_last_tap=_time
	var sleepy=_body.action=="nap" and _body.age<6.4
	_body.watch(pointer)
	if sleepy:react("wake")
	elif _taps>=3:
		# Seria szybkich kliknięć nie może co klatkę zerować początku gestu.
		if _taps==3 or _body.age>1.15:
			react("flurry" if _action!="flurry" else "sneeze")
	elif _taps==2:
		match part:
			"beak","eye":react("crow")
			"wing","foot":react("sprint")
			_:react("takeoff")
	else:react(part)
	if part in ["crest","tickle"]:
		_anchor=pointer
		_body.held=part
		_dragging=false
		_aim=Vector2.ZERO

func _drag(pointer:Vector2):
	var delta=pointer-_anchor
	if not _dragging and delta.length()<6.:return
	_dragging=true
	_aim=delta.clamp(Vector2(-138,-190),Vector2(139,10))
	if _body.held=="crest":
		_body.pull=delta.limit_length(64.)*.74
		_aim-=_body.pull*.91
		_aim.y=minf(0.,_aim.y)

func _release():
	var grip=_body.held
	_body.held=""
	_body.pull=Vector2.ZERO
	_aim=Vector2.ZERO
	if _dragging:
		react("crest" if grip=="crest" else "drop")
	_dragging=false

func _process(dt:float):
	_time+=dt
	if not _body.held.is_empty() and (not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or not get_window().has_focus()):_release()
	if _action=="equip0" and _body.age<.8:
		_wheel_roll+=dt*360.*pow(1.-_body.age/.8,2.)
	# Sprężysta smycz. Całość ma ograniczony zasięg i zawsze wraca na pokład.
	var dt_left=minf(dt,.07)
	while dt_left>.00001:
		var h=minf(dt_left,1./120.)
		var held=not _body.held.is_empty()
		_body.speed+=((_aim-_body.lift)*(475. if held else 224.)-_body.speed*(37. if held else 17.))*h
		_body.lift+=_body.speed*h
		if not held and _body.lift.y>0.:
			_body.lift.y=0.
			_body.speed.y*=-.23
		dt_left-=h
	var sway=clampf(-_body.speed.x*.00027,-.18,.18)
	var pivot=Vector2(180,87)*_body.scale
	_body.rotation=sway
	_body.position=_home+_body.lift+pivot-pivot.rotated(sway)
	if _turns or not _mounts.is_empty():_wing.queue_redraw()
	queue_redraw()

func _paint_wing() -> void:
	Model.paint(_wing, _canopy, Rect2(Vector2.ZERO, Model.CELL*(720.0/Model.CELL.x)), _time*3.6,false,_mounts,_time if is_processing() else -1.0)

func _brace(a: Vector2, b: Vector2, w: float = 6.0) -> void:
	draw_line(a,b,EDGE,w+7.0,true)
	draw_line(a,b,STEEL,w,true)
	var normal:Vector2=(a-b).normalized().orthogonal()
	if normal.x>0:normal=-normal
	draw_line(a+normal*w*.28,b+normal*w*.28,Color("#eafaff"),1.7,true)
	# Okucia zdradzają, że szkielet powstał w przydomowym warsztacie.
	if a.distance_squared_to(b)>13000:
		var sleeve=a.lerp(b,.25)
		var end=a.lerp(b,.36)
		draw_line(sleeve,end,EDGE,w+10.,true)
		draw_line(sleeve.lerp(end,.13),sleeve.lerp(end,.87),Color("#d17e2f"),w+4.,true)
		draw_line(sleeve.lerp(end,.13)+normal*w*.25,sleeve.lerp(end,.87)+normal*w*.25,Color("#ffdf68"),3.,true)

func _bolt(point: Vector2) -> void:
	draw_circle(point,9,EDGE,true,-1,true)
	draw_circle(point,5,Color("#ef9e27"),true,-1,true)
	draw_circle(point - Vector2(1,1),2,Color("#fff6d1"),true,-1,true)

func _draw() -> void:
	if _car.is_empty():
		return
	draw_set_transform(Vector2(360,TABLE_Y-2),0,Vector2(1,.052))
	draw_circle(Vector2.ZERO,343,Color("#451d283c"),true,-1,true)
	draw_circle(Vector2.ZERO,304,Color("#451d2848"),true,-1,true)
	draw_set_transform(Vector2.ZERO)

	# Króćce pod skrzydłem w modelach mają wspólny rozstaw 164..288.
	var left = Vector2(164.0*720/440, _wing.position.y + 165.0*_height)
	var right = Vector2(288.0*720/440, left.y)
	var grip = _home + _body.scale*Vector2(348,225)
	_brace(left, Vector2(174,_deck+11))
	_brace(left, _home + _body.scale*Vector2(198,225), 4.5)
	_brace(right, grip)
	_brace(grip, Vector2(588,_deck+11))
	_bolt(grip)
	if _engine != "none_boost":
		_brace(Vector2(118,_deck-61), Vector2(150,_deck+16), 13)
		_brace(Vector2(190,_deck-55), Vector2(190,_deck+16), 13)
	if _cargo != "none_load":
		_brace(Vector2(599,_deck-56), Vector2(567,_deck+21), 14)

	# Podwozie stoi na stole. Po zmianie części koła jeszcze chwilę się toczą.
	var t = _time if is_processing() else -1.0
	Model.vehicle(self,_car,_hull,t,_wheel_roll,0,0,Transform2D.IDENTITY,0,_mounts)
	if _engine != "none_boost":
		Model.paint(self, _engine, Rect2(Vector2(7,_deck-148), Model.CELL*.58),0,false,_mounts,t)
	if _cargo != "none_load":
		var payload = "parasol_folded" if _cargo == "parasol" else _cargo
		Model.paint(self, payload, Rect2(Vector2(503,_deck-112), Model.CELL*.45),0,false,_mounts,t)
