extends Control

## Tło rysujemy raz. Ruchome części to osobne warstwy wycięte z atlasu 2,5×.
## Prostokąty SPOTS opisują stałe pola klikania, niezależne od pozy rekwizytu.
const ATLAS = preload("res://ui/barn/Workshop.svg")
const Draft = preload("res://ui/Drafting.gd")
const Equipment = preload("res://progression/Equipment.gd")
const PolarDecor = preload("res://ui/barn/PolarDecor.gd")
const SPOTS = {
	"map": Rect2(394,86,254,172),
	"cup": Rect2(690,88,210,130),
	"tasks": Rect2(941,110,230,135),
	"mirror": Rect2(1110,420,90,155),
	"chest": Rect2(9,706,215,180),
	"book": Rect2(225,759,126,134)
}
const INK = Color("#291324")
const FRAME = Color("#391627")
var _polar := false
var _ramp: Sprite2D
var _mast: Node2D
var _construction: Tween
var _props = {}
var _swings = {}
var _motion := true
var still := false # Nieruchome tło pod panelami.

func setup(u):
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_polar = u.s.act == 2
	_motion = u.s.motion and not still
	# Osobna warstwa za prawym słupem, razem z masztem.
	var opening = Control.new()
	opening.position = Vector2(1243,161)
	opening.size = Vector2(331,430)
	opening.clip_contents = true
	opening.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(opening)
	_mast = Node2D.new()
	opening.add_child(_mast)
	_mast.draw.connect(func():
		_mast.draw_line(Vector2.ZERO,Vector2(0,70),INK,9.0,true)
		_mast.draw_line(Vector2.ZERO,Vector2(0,70),Color("#ffbc21"),3.8,true)
	)
	_ramp = _cut(opening,Rect2(552,185,356,356))
	if _polar:
		PolarDecor.paint_ramp(_ramp)
	_ramp.offset = -_ramp.region_rect.size
	_ramp.position = Vector2(1582,572) - opening.position
	_set_ramp(_levels(u))
	var sock := Node2D.new()
	sock.rotation = -0.07
	sock.draw.connect(_draw_sock.bind(sock))
	_mast.add_child(sock)
	_arrange_props()
	if _polar:
		PolarDecor.pin(_props.map, u.s.polar)
	if _motion:
		var flutter := sock.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		for a in [0.07,-0.10,0.12,-0.05,0.03,-0.07]:
			flutter.tween_property(sock, "rotation", a, 0.52)
	queue_redraw()

func _levels(u) -> Vector2:
	return Vector2(u.s.levels[0],u.s.levels[1]) / Vector2(Equipment.max_level(0),Equipment.max_level(1))

func _set_ramp(amount:Vector2):
	_ramp.scale=Vector2(220+126*amount.x,174+151*amount.y)/_ramp.region_rect.size
	_mast.position=Vector2(225-37*amount.x,197-151*amount.y)

func upgrade_ramp(u):
	if _construction: _construction.kill()
	var before = (_ramp.scale*_ramp.region_rect.size-Vector2(220,174))/Vector2(126,151)
	if not _motion:
		_set_ramp(_levels(u))
		return
	_construction=create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_construction.tween_method(_set_ramp,before,_levels(u),.42)

func _draw_sock(sock):
	sock.draw_texture_rect_region(ATLAS,Rect2(-5,-25,90,38),Rect2(1155,587.5,225,95))
	sock.draw_circle(Vector2.ZERO,7,INK)
	sock.draw_circle(Vector2.ZERO,4,Color("#ffc21c"))

func _stamp(target: Rect2, atlas_box: Rect2):
	draw_texture_rect_region(ATLAS,target,Rect2(atlas_box.position*2.5,atlas_box.size*2.5))

func _poly(shape, fill, width=0.0):
	Draft.polygon(self,shape,Color(fill),FRAME if width>0 else Color.TRANSPARENT,width)

func _draw():
	_wall()
	_stamp(Rect2(383,425,126,150),Rect2(222,385,132,153))
	if _polar:
		_stamp(Rect2(1045,260,131,137),Rect2(373,376,160,169))
	_window_light()
	_outside()
	_table()
	if _polar:
		PolarDecor.supplies(self)

func _wall():
	var upper = Color("#11243d") if _polar else Color("#452139")
	var lower = Color("#408c86") if _polar else Color("#ac5b37")
	Draft.quad(self,Rect2(0,0,1600,900),upper,lower)
	for i in 18:
		var x := 1.0 + i*73.5
		if i%3==0:
			draw_rect(Rect2(x,0,73.5,900),Color("#320f261c"))
		draw_line(Vector2(x,0),Vector2(x,900),Color("#173346") if _polar else Color("#461e2b"),3.4)
		draw_line(Vector2(x+4,0),Vector2(x+4,900),Color("#83e9db3b") if _polar else Color("#ac64503b"),2)
		var y := (i*251)%540
		_poly([x+22,y,x+17,y+140,x+23,y+200,x+21,y+149], "#4314293a")
		if i<5 or i>15:continue
		var knot := Vector2(x+34+(i*59)%19,260+(139*i)%352)
		draw_set_transform(knot,.04,Vector2(.44,1))
		draw_circle(Vector2.ZERO,11,Color("#160d2255"),true,-1,true)
		draw_circle(Vector2.ZERO,17,Color("#160d2240"),false,2.7,true)
		draw_set_transform(Vector2.ZERO)
		for side in [-1,1]:
			var grain:=PackedVector2Array()
			for j in 17:
				var d:=float(j-8)
				grain.append(knot+Vector2(side*(7+5*exp(-d*d*.33))+sin(j*.8),d*18))
			draw_polyline(grain,Color("#ffc77821") if side==1 else Color("#35142644"),2.6,true)
		for row in [104,642]:
			var nail:=Vector2(x+16+28*(i%2),row)
			draw_circle(nail,4.7,Color("#170f2a87"),true,-1,true)
			draw_circle(nail+Vector2(1,-1),2.6,Color("#e2ba8878"),true,-1,true)
	Draft.quad(self,Rect2(0,80,1194,148),Color("#160e2c70"),Color("#160e2c00"))
	Draft.quad(self,Rect2(0,535,1194,130),Color("#260f2900"),Color("#260f296d"))
	# Poprzeczki, rygle i łaty dachu.
	for i in 19:
		var x := i*68-38
		_poly([x,35,x+30,-2,x+94,-2,x+63,35],"#381927",3.0)
		_poly([x+5,35,x+34,-2,x+91,-2,x+60,35],"#753339")
	_poly([0,31,1212,31,1212,87,0,87],"#381525")
	_poly([0,34,1200,34,1200,73,0,73],"#d27536",6)
	_poly([0,40,1180,37,1152,43,801,43,541,49,310,42,0,44],"#ef8b3e")
	_poly([0,57,485,61,810,58,1180,65,991,67,0,64],"#a94b26")
	_poly([0,653,1200,659,1200,686,0,697],"#522331",4)
	_poly([0,685,1207,678,1600,697,1600,900,0,900],"#764239")
	_poly([1200,685,1600,685,1600,900,1371,900,1109,720],"#c17c67")
	_poly([1149,757,1600,792,1600,801,1087,765],"#782e3355")
	_poly([197,-8,259,-8,255,663,202,663],"#753733",5)
	_poly([203,0,249,0,250,648,209,657],"#b75b30")
	_poly([-10,125,98,-16,160,-16,-10,209],"#ac522c",6)
	_poly([279,139,420,-8,482,-8,297,182],"#c36533",6)
	_poly([330,122,439,-3,452,-3,345,119],"#ef853d")

func _window_light():
	# Trzy smugi na deskach. Leżą pod maszyną, pamiątkami i przyciskami.
	for beam in [[164,280,365,520],[328,352,620,640],[371,462,773,902]]:
		var points:=PackedVector2Array([Vector2(1188,beam[0]),Vector2(1188,beam[1]),
			Vector2(beam[3],676),Vector2(beam[2],676)])
		var light:=Color("#fff6a82b") if _polar else Color("#ffde6c4a")
		var fade:=Color(light,.01)
		draw_polygon(points,PackedColorArray([light,light,fade,fade]))
	for i in 16:
		var x := 1160-(i*107)%684
		var y := 198+(1160-x)*.57+((i*37)%57)
		draw_circle(Vector2(x,y),1.2+i%3*.55,Color("#fff8cb80"),true,-1,true)

func _outside():
	if _polar:
		PolarDecor.beach(self)
	else:
		_stamp(Rect2(1230,133,355,571),Rect2(986,3,337,549))
	# Kratownica zostaje za słupami wrót również przy najdłuższej rampie.
	_poly([1205,98,1593,98,1593,136,1205,150],"#cf6735",6)
	_poly([1234,237,1318,141,1350,141,1234,274],"#df7736",5)
	_poly([1576,-10,1605,-10,1605,708,1576,706],"#d47932",5)
	_poly([1578,293,1584,238,1587,698,1579,704],"#ffab49")
	_poly([1186,-10,1240,-10,1240,696,1190,696],"#cd6d39",5)
	_poly([1196,-10,1212,-10,1216,690,1202,690],"#ef8a42")
	_poly([1221,319,1227,123,1230,461,1223,558],"#aa512c")
	_poly([1229,93,1238,93,1238,677,1233,670,1235,337],"#ffce69")
	for y in [157,572]:
		_poly([1184,y,1238,y-2,1238,y+40,1185,y+42],"#405266",4)
		_poly([1190,y+3,1236,y+1,1236,y+10,1190,y+8],"#8ab2b8")
		for x in [1198,1225]:
			draw_circle(Vector2(x,y+21),7,INK,true,-1,true)
			draw_circle(Vector2(x+1,y+20),4,Color("#ffc258"),true,-1,true)
	_poly([1410,-10,1473,-10,1606,129,1606,214],"#c8692f",6)
	_poly([1482,45,1605,177,1605,190],"#f69a47")
	_poly([962,-10,1015,-10,1059,33,1008,33],"#ad502b",5)

func _table():
	# Ciężki blat z miejscem na koła podwozia.
	_poly([347,740,1204,740,1228,900,321,900],"#351727",6)
	for x in [381,1140]:
		var shift := -25 if x<600 else 25
		_poly([x,749,x+86,749,x+86+shift,907,x+shift,907],"#cd6932",6)
		_poly([x,754,x+73,754,x+73+shift*.2,792,x-4,792],"#a44b2a")
		_poly([x+33,772,x+45,772,x+45+shift,900,x+41+shift,900],"#a94421")
		draw_circle(Vector2(x+44,822),6,Color("#612b2b"))
	_poly([311,722,1222,718,1223,752,1216,764,329,766,315,753],"#33112390")
	_poly([315,722,411,675,1157,675,1222,717,1225,723,1225,745,1218,754,325,756,314,749],"#a44d30",7)
	_poly([316,724,414,676,1157,676,1220,717,1222,724,1208,730,324,730],"#ffa44c")
	_poly([345,714,418,679,668,683,420,686],"#ffbd65")
	_poly([321,729,744,731,1178,730,1221,724,1214,733,862,736,351,735],"#db6936")
	_poly([359,707,399,704,462,707,402,710],"#bf6230")
	_poly([1030,698,1118,693,1162,696,1137,700],"#bd5e2c")
	_poly([1104,715,1116,711,1148,713,1130,717],"#bd5e2c")
	_poly([403,688,1168,681,1198,697,844,712,671,709],"#ffdb7c")
	_poly([943,709,1181,692,1207,714,1185,719],"#fff3a4")
	for i in 2:
		var y:=691+18*i
		draw_line(Vector2(394-28*i,y),Vector2(1175+21*i,y-2),Color("#83362d6e"),2.2,true)
		draw_line(Vector2(393-28*i,y+2),Vector2(1175+21*i,y),Color("#ffe289"),1.8,true)
	draw_line(Vector2(340,727),Vector2(1201,724),Color("#ffe47f"),4,true)
	for x in [357,474,1005,1180]:
		draw_circle(Vector2(x,741),6.5,FRAME,true,-1,true)
		draw_circle(Vector2(x+1,740),4.3,Color("#adb2ac"),true,-1,true)
		draw_line(Vector2(x-2,741),Vector2(x+3,739),FRAME,2,true)
	draw_set_transform(Vector2(768,707),0.0,Vector2(1.0,.049))
	draw_circle(Vector2.ZERO,306,Color("#66262ac4"))
	draw_set_transform(Vector2.ZERO)

func _cut(parent,source:Rect2) -> Sprite2D:
	var sprite=Sprite2D.new()
	sprite.centered=false
	sprite.texture=ATLAS
	sprite.region_enabled=true
	sprite.region_filter_clip_enabled=true
	sprite.region_rect=Rect2(source.position*2.5,source.size*2.5)
	parent.add_child(sprite)
	return sprite

func _piece(key:String,target:Rect2,source:Rect2,pivot:Vector2):
	var sprite=_cut(self,source)
	sprite.scale=target.size/sprite.region_rect.size
	sprite.position=target.position+target.size*pivot
	sprite.offset=-sprite.region_rect.size*pivot
	_props[key]=sprite

func _arrange_props():
	_piece("map",SPOTS.map,Rect2(260 if _polar else 0,0,260,180),Vector2(.86,.08))
	_piece("shelf",SPOTS.cup,Rect2(520,0,220,140),Vector2.ZERO)
	_piece("cup",Rect2(701 if _polar else 747,94,98,81),Rect2(0,368,105,91),Vector2(.5,1))
	if _polar:
		_piece("mask",Rect2(795,91,95,84),Rect2(105,368,105,91),Vector2(.5,1))
	_piece("tasks",SPOTS.tasks,Rect2(740,0,240,140),Vector2(.5,.04))
	_piece("mirror",SPOTS.mirror,Rect2(364,180,100,170),Vector2(.5,.06))
	if not _polar:_piece("book",SPOTS.book,Rect2(230,180,134,142),Vector2(.1,.9))
	var n=0
	for p in [Vector2(424,131),Vector2(794,97),Vector2(1140,126),Vector2(1192,409)]:
		var glint=_cut(self,Rect2(464,181,50,50))
		glint.position=p
		glint.centered=true
		glint.scale=Vector2.ONE*.352
		if _motion:
			var pulse=glint.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
			pulse.tween_interval(.65+.83*n)
			pulse.tween_property(glint,"scale",Vector2.ONE*.43,.18)
			pulse.tween_property(glint,"scale",Vector2.ONE*.352,.32)
			pulse.tween_interval(4.7-.83*n)
		n+=1

func nudge(key:String):
	if not _motion or not _props.has(key):return
	if _swings.has(key):_swings[key].kill()
	var sprite=_props[key]
	var swing=sprite.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_swings[key]=swing
	var angle:float={"map":-3.1,"cup":9.0,"tasks":2.4,"mirror":-11.0,"chest":-3.8,"book":-7.5}[key]
	swing.tween_property(sprite,"rotation_degrees",angle,.13)
	swing.tween_property(sprite,"rotation_degrees",-.55*angle,.23)
	swing.tween_property(sprite,"rotation_degrees",.20*angle,.19)
	swing.tween_property(sprite,"rotation_degrees",0.0,.16)
