extends Control

## Podgląd na stole w warsztacie. Wspólne modele i punkty mocowań
## z FlightView. Podwozie wyznacza miejsce stóp i wysokość drążka.
const Model = preload("res://render/GearModel.gd")
const Ink = preload("res://ui/rig/PilotInk.gd")
const Meta = preload("res://progression/Expeditions.gd")
const EDGE = Color("#241731")
const STEEL = Color("#91a1ac")
const TABLE_Y = 490.0
const NECK = Vector2(141, 169)
const KNOT = Vector2(207, 129)

var _car: String
var _canopy: String
var _engine: String
var _cargo: String
var _deck: float
var _body = Node2D.new()
var _head = Node2D.new()
var _wing = Node2D.new()
var _pupils: Sprite2D
var _lids: Sprite2D
var _scarf: Node2D
var _time = 0.0
var _turns: bool
var _hull: Rect2
var _height: float

func setup(u) -> void:
	size = Vector2(720, 500)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_car = u.gear(0).id
	_canopy = u.gear(1).id
	_engine = u.gear(2).id
	_cargo = u.gear(3).id
	_turns = Model.ENDS.has(_canopy)
	# Pozycja toru to y=228 w lokalnym układzie modelu podwozia.
	var chassis_scale = Vector2(1.48, 1.21)
	_hull = Rect2(Vector2(360, TABLE_Y) - Vector2(220,228)*chassis_scale, Model.CELL*chassis_scale)
	_deck = _hull.position.y + Model.FOOT_Y[_car] * chassis_scale.y
	_height = 1.02 if _turns else 1.28
	var top = 36.0 if _turns else 20.0
	if _canopy in ["napkin", "bag", "duck", "cloth", "alba", "ray"]:
		top = 48.0
	_wing.position = Vector2(0, 7.0 - top * _height)
	_wing.scale.y = _height / (720.0 / Model.CELL.x)
	_wing.draw.connect(_paint_wing)
	add_child(_wing)

	var shade: String = Meta.SKINS[u.s.get("skin", 0)].shade
	_assemble(u.s.act == 2, shade if shade != "#ffffff" else "#fffdf4")
	set_process(u.s.motion)

func _assemble(polar: bool, shade: String) -> void:
	# Szerokie skrzynie mają wyższą podłogę niż deski i narty.
	# Pilot ugina nogi, ale za każdym razem staje w tym samym punkcie.
	_body.scale = Vector2(1.03, clampf((_deck - 96.0)/285.0, .84, 1.10))
	_body.position = Vector2(207, _deck + 3.0 - 285.0 * _body.scale.y)
	add_child(_body)
	Ink.layer(_body, "legs", Ink.LEGS, Rect2i(55,160,210,134))
	_body.add_child(_head)
	if polar:
		_scarf = Node2D.new()
		_head.add_child(_scarf)
		Ink.layer(_scarf, "scarf", Ink.SCARF, Rect2i(68,111,150,43))
	Ink.layer(_head, "head", Ink.HEAD, Rect2i(62,0,328,182), shade)
	_pupils = Ink.layer(_head, "pupils", Ink.EYES, Rect2i(284,63,50,30))
	_lids = Ink.layer(_head, "lids", Ink.BLINK, Rect2i(256,64,80,30))
	_lids.hide()
	if polar:
		Ink.layer(_head, "cap", Ink.GOGGLES, Rect2i(227,9,108,95))
		Ink.layer(_head, "knot", Ink.KNOT, Rect2i(187,103,49,49))
	Ink.layer(_body, "body", Ink.BODY, Rect2i(13,116,302,120), shade)
	Ink.layer(_body, "grip", Ink.GRIP, Rect2i(90,144,277,107), shade)

func _process(dt: float) -> void:
	_time += dt
	# Obroty wokół nasady szyi i węzła szalika. Stopy, dłonie i napęd
	# pozostają nieruchome. Zmieniają się tylko transformacje wycinanek.
	var glance = maxf(0.0, sin(_time*1.12 - 2.4))
	_head.rotation = .019*sin(_time*2.7) - .055*glance*glance
	_head.position = NECK - NECK.rotated(_head.rotation)
	if _scarf != null:
		_scarf.rotation = .042*sin(_time*3.2) + .019*sin(_time*5.4)
		_scarf.position = KNOT - KNOT.rotated(_scarf.rotation)
	var cycle = fposmod(_time, 8.8)
	var closed = absf(cycle-2.6)<.066 or absf(cycle-7.5)<.065 or absf(cycle-7.76)<.048
	_lids.visible = closed
	_pupils.visible = not closed
	_pupils.position.y = 63.0 - 5.0*glance
	if _turns:
		_wing.queue_redraw()

func _paint_wing() -> void:
	Model.paint(_wing, _canopy, Rect2(Vector2.ZERO, Model.CELL*(720.0/Model.CELL.x)), _time*3.6)

func _brace(a: Vector2, b: Vector2, w: float = 6.0) -> void:
	draw_line(a,b,EDGE,w+7.0,true)
	draw_line(a,b,STEEL,w,true)
	draw_line(a,b,Color("#dfedf0"),1.7,true)

func _bolt(point: Vector2) -> void:
	draw_circle(point,9,EDGE,true,-1,true)
	draw_circle(point,5,Color("#ef9e27"),true,-1,true)
	draw_circle(point - Vector2(1,1),2,Color("#fff6d1"),true,-1,true)

func _draw() -> void:
	if _car.is_empty():
		return
	draw_set_transform(Vector2(360,TABLE_Y-2),0,Vector2(1,.052))
	draw_circle(Vector2.ZERO,343,Color("#451d2869"),true,-1,true)
	draw_set_transform(Vector2.ZERO)

	# Króćce pod skrzydłem w modelach mają wspólny rozstaw 164..288.
	var left = Vector2(164.0*720/440, _wing.position.y + 165.0*_height)
	var right = Vector2(288.0*720/440, left.y)
	var grip = _body.position + _body.scale*Vector2(348,225)
	_brace(left, Vector2(174,_deck+11))
	_brace(left, _body.position + _body.scale*Vector2(198,225), 4.5)
	_brace(right, grip)
	_brace(grip, Vector2(588,_deck+11))
	_bolt(grip)
	if _engine != "none_boost":
		_brace(Vector2(118,_deck-61), Vector2(150,_deck+16), 13)
		_brace(Vector2(190,_deck-55), Vector2(190,_deck+16), 13)
	if _cargo != "none_load":
		_brace(Vector2(599,_deck-56), Vector2(567,_deck+21), 14)

	Model.paint(self, _car, _hull)
	if _engine != "none_boost":
		Model.paint(self, _engine, Rect2(Vector2(7,_deck-148), Model.CELL*.58))
	if _cargo != "none_load":
		var payload = "parasol_folded" if _cargo == "parasol" else _cargo
		Model.paint(self, payload, Rect2(Vector2(503,_deck-112), Model.CELL*.45))
