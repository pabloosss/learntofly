extends RefCounted

## Warsztat nad zatoką. Rekwizyty rysujemy raz przy otwarciu, za przyciskami.
const Draft = preload("res://ui/Drafting.gd")
const World = preload("res://world/World.gd")
const INK = Color("#291324")
const CREAM = Color("#fff9df")
const RED = Color("#f33d31")
static var _steel: ShaderMaterial

# Zachowujemy rozmiary i punkty mocowania rampy z atlasu. Kolorujemy tylko
# ciepłe barwy kratownicy i pasów. Kontury oraz biel zostają bez zmian.
static func paint_ramp(ramp: Sprite2D) -> void:
	if _steel != null:
		ramp.material = _steel
		return
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec3 steel = vec3(COLOR.b * 0.75, COLOR.g * 0.45 + COLOR.r * 0.48, COLOR.r);
	COLOR.rgb = mix(COLOR.rgb, steel, smoothstep(0.13, 0.52, COLOR.r - COLOR.b));
}
"""
	_steel = ShaderMaterial.new()
	_steel.shader = shader
	ramp.material = _steel

# Pinezka podąża za szlakiem na pocztówce i obraca się razem z nią.
static func pin(card: Sprite2D, best: float) -> void:
	var trail := PackedVector2Array([Vector2(61,125), Vector2(92,124), Vector2(116,113),
		Vector2(126,100), Vector2(134,82), Vector2(148,76), Vector2(170,78)])
	var n := clampf(best / World.POLAR_GOAL, 0.0, 1.0) * (trail.size() - 1)
	var i := mini(floori(n), trail.size() - 2)
	var mark := Node2D.new()
	mark.position = card.offset + (Vector2(2,2) + trail[i].lerp(trail[i+1], n-i)) * 2.5
	mark.scale = Vector2.ONE * 2.5
	card.add_child(mark)
	mark.draw.connect(func():
		mark.draw_line(Vector2.ZERO, Vector2(6,-14), INK, 4.0, true)
		mark.draw_circle(Vector2(6,-15), 10, INK, true, -1, true)
		mark.draw_circle(Vector2(6,-15), 7.5, RED, true, -1, true)
		mark.draw_circle(Vector2(4,-18), 2.5, CREAM, true, -1, true)
	)

static func beach(c) -> void:
	Draft.quad(c,Rect2(1230,133,355,232),Color("#159de6"),Color("#fff0b3"))
	c.draw_circle(Vector2(1377,234),72,Color("#fffac027"),true,-1,true)
	c.draw_circle(Vector2(1377,234),51,Color("#fffac044"),true,-1,true)
	c.draw_circle(Vector2(1377,234),37,Color("#ffcf41"),true,-1,true)
	c.draw_circle(Vector2(1377,234),36,CREAM,false,5,true)
	for pos in [Vector2(1320,295),Vector2(1497,212)]:
		for dot in [Vector3(-29,0,14),Vector3(-6,-8,22),Vector3(18,-3,15),Vector3(37,2,9)]:
			c.draw_circle(pos + Vector2(dot.x,dot.y),dot.z,CREAM,true,-1,true)
		c.draw_line(pos+Vector2(-45,9),pos+Vector2(48,9),CREAM,7,true)
		c._poly([pos.x-37,pos.y+6,pos.x-13,pos.y+2,pos.x,pos.y+5,pos.x+21,pos.y+2,pos.x+42,pos.y+7],"#c0ece9")
	for bird in [Vector2(1448,270),Vector2(1480,251)]:
		c.draw_polyline(PackedVector2Array([bird+Vector2(-12,-3),bird+Vector2(-5,-2),bird+Vector2(1,3),bird+Vector2(5,-3),bird+Vector2(11,-6)]),Color("#316284"),2.6,true)
	c._poly([1438,362,1475,349,1517,314,1532,331,1553,302,1583,324,1583,365],"#63b2ac")
	c._poly([1471,363,1500,346,1518,348,1559,324,1582,332,1582,369],"#319c96")
	# Latarnia na końcu cypla.
	c._poly([1450,362,1475,345,1494,341,1505,350,1528,353,1538,360],"#226b78")
	c._poly([1471,347,1480,294,1494,294,1502,346],"#fff4cf",2)
	c._poly([1479,305,1494,313,1496,324,1477,315],"#e74335")
	c._poly([1476,296,1476,282,1498,282,1498,296],"#ffc032",2)
	c._poly([1471,282,1487,271,1503,282],"#ec4935",2)
	c.draw_line(Vector2(1470,298),Vector2(1503,298),INK,3,true)
	c.draw_circle(Vector2(1486,289),5,CREAM,true,-1,true)
	Draft.quad(c,Rect2(1230,360,355,243),Color("#117ebd"),Color("#75f1c2"))
	c.draw_line(Vector2(1230,360),Vector2(1584,360),Color("#d3ffed"),3)
	c._poly([1355,362,1399,362,1427,496,1303,475],"#fffad023")
	for i in 12:
		var x := 1376+(i*61)%51-25
		var y := 366+i*7+i*i*.31
		var w := 8+((i*73)%23)
		c._poly([x-w,y,x-5,y-2,x+w,y,x,y+2],"#ffe998" if i%4==0 else "#fdffdb")
	for j in 17:
		var x := 1248 + j*71 % 283
		var y := 371 + j*37 % 144
		c.draw_line(Vector2(x,y), Vector2(x+17+j%4*7,y), Color("#e8ffe6aa"), 3, true)
	# Mały kuter na horyzoncie.
	c._poly([1392,372,1444,372,1434,383,1403,383],"#e34832",3)
	c._poly([1416,320,1416,367,1390,367],"#fffcdd",2.5)
	c._poly([1420,329,1440,363,1420,363],"#ffbe31",2.5)
	c.draw_line(Vector2(1384,384),Vector2(1447,384),CREAM,3,true)
	c._poly([1399,388,1435,388,1426,392,1411,392],"#155b82")
	c._poly([1400,398,1434,398,1414,402],"#b8ffff")
	for pos in [Vector2(1358,409),Vector2(1440,445),Vector2(1317,464)]:
		c.draw_line(pos-Vector2(8,0),pos+Vector2(8,0),CREAM,2.7,true)
		c.draw_line(pos-Vector2(0,7),pos+Vector2(0,7),CREAM,2.4,true)
	c._poly([1230,476,1266,478,1303,492,1317,501,1382,513,1428,530,1516,538,1584,514,1584,704,1230,704],"#fff5ce")
	c._poly([1230,489,1260,485,1315,513,1377,521,1425,539,1516,546,1584,523,1584,704,1230,704],"#f8cb72")
	c._poly([1230,565,1354,549,1423,562,1584,548,1584,704,1230,704],"#f2a952")
	c._poly([1230,566,1351,550,1434,566,1382,565,1345,560],"#ffe192")
	for x in [1268,1420,1507]:
		var y: int = 597 + x%71
		c._poly([x,y,x+18,y-5,x+43,y+1,x+20,y+3],"#cc793e")
	_palm(c)

static func _palm(c) -> void:
	c._poly([1232,528,1256,458,1270,382,1275,316,1284,313,1292,392,1284,463,1269,530],"#c07337",4)
	c._poly([1264,499,1284,388,1280,326,1286,376,1288,410,1279,465],"#ffc468")
	for i in 4:
		var y := 391 + i*30
		var x := 1281 - i*i*2
		c.draw_line(Vector2(x-12,y),Vector2(x+8,y-10),Color("#833d23"),3.5,true)
	c._poly([1230,297,1247,286,1264,287,1257,266,1262,250,1282,265,1290,291,1303,276,1336,273,1354,289,1328,289,1318,301,1304,308,1342,311,1359,325,1369,355,1344,341,1340,330,1333,337,1303,324,1320,345,1318,371,1301,360,1281,328,1260,364,1242,372,1253,338,1230,354],"#459b4c",4)
	c._poly([1243,299,1262,293,1285,308,1262,262,1278,271,1288,302,1308,281,1338,281,1317,289,1298,310,1341,316,1358,339,1337,322,1292,317,1312,344,1285,322,1250,350,1274,318],"#a4d838")
	for pos in [Vector2(1270,330),Vector2(1291,332),Vector2(1281,319)]:
		c.draw_circle(pos,11,INK,true,-1,true)
		c.draw_circle(pos,8,Color("#965129"),true,-1,true)
	c._poly([1230,549,1230,489,1254,510,1271,472,1276,504,1309,485,1295,516,1321,510,1303,539],"#88c936",4)

static func supplies(c) -> void:
	# Kokos z parasolką tuż pod lusterkiem.
	c.draw_set_transform(Vector2(1140,695),0,Vector2(1,.17))
	c.draw_circle(Vector2.ZERO,49,Color("#62253184"))
	c.draw_set_transform(Vector2.ZERO)
	c._poly([1111,652,1124,640,1156,640,1167,652,1168,670,1157,690,1138,696,1117,686,1107,670],"#99572c",4)
	c._poly([1111,653,1124,640,1156,640,1166,653,1152,658,1129,657],"#ffedbc",3)
	c._poly([1116,663,1125,666,1131,686,1120,679],"#e99540")
	c.draw_line(Vector2(1143,649),Vector2(1157,614),INK,4,true)
	c._poly([1122,613,1156,604,1176,635,1157,626,1148,628,1138,617],"#ff4a38",3.5)
	c._poly([1138,616,1155,607,1147,624],"#fff4cf")
	for style in [[INK,9],[Color("#63edd8"),4]]:
		c.draw_line(Vector2(1132,649),Vector2(1124,623),style[0],style[1],true)
		c.draw_line(Vector2(1124,623),Vector2(1107,621),style[0],style[1],true)
	# Kompas w mosiężnej oprawie.
	c.draw_set_transform(Vector2(414,698),-.15,Vector2(1,.64))
	for ring in [[35,INK],[31,Color("#ffab12")],[25,INK],[22,CREAM]]:
		c.draw_circle(Vector2.ZERO,ring[0],ring[1],true,-1,true)
	c._poly([-14,14,-5,-5,14,-14,5,5],"#398faf",2.5)
	c._poly([-5,-5,14,-14,5,5],"#ff3928",2.5)
	c.draw_circle(Vector2.ZERO,4,INK,true,-1,true)
	c.draw_set_transform(Vector2.ZERO)
