extends RefCounted

## Dodatki wyprawy polarnej. Kontur i mocowania pozostają w tej samej
## przestrzeni co ładunki z atlasu. Ruch nie przesuwa zaczepu ładunku.
const Island = preload("res://render/IslandParts.gd")
const IDS = ["winglets","thermal","nitro","dewar","harpoon","ram"]
const INK = Island.INK
const STEEL = Island.STEEL
const DEEP = Island.DEEP
const ICE = Island.ICE
const SEA = Island.SEA
const HOT = Island.HOT
const GOLD = Island.GOLD
const FOAM = Island.FOAM
const SHADE = Color("#405473")
const RUST = Color("#ad3533")
const BLUE = Color("#3685ce")
const SNOW = Color("#def6ff")

static func paint(c,id:String,r:Rect2,t:float) -> void:
	var b := Island.Brush.new()
	b.c=c
	b.origin=r.position
	b.k=r.size/Vector2(440,260)
	var pulse:=sin(t*5.2) if t>=0.0 else 0.0
	match id:
		"winglets":_fins(b,pulse)
		"thermal":_balloon(b,pulse)
		"nitro":_injector(b,pulse)
		"dewar":_tank(b,pulse)
		"harpoon":_spear(b,pulse)
		"ram":_ram(b,pulse)

static func _bolt(b:Island.Brush,x:float,y:float) -> void:
	b.dot(x,y,9,INK)
	b.dot(x,y,5,STEEL)
	b.dot(x-1,y-2,2,SNOW)

static func _fins(b:Island.Brush,w:float) -> void:
	var tip:=6*w
	# Odgięte końcówki z czerwonym i zielonym światłem pozycyjnym.
	b.poly([78,138,39,44+tip,86,53+tip,143,113,282,133,235,182,115,192],DEEP,7)
	b.poly([49,53+tip,84,59+tip,140,121,119,130],SEA)
	b.poly([46,57+tip,82,64+tip,109,92,58,87+tip],FOAM,4)
	b.poly([39,44+tip,86,53+tip,98,67+tip,45,61+tip],HOT,5)
	b.line([72,119,123,128,168,158],ICE,5)
	b.poly([102,148,174,113,281,103,333,117,344,149,285,182,243,210,177,197],STEEL,7)
	b.poly([108,149,177,121,263,112,225,129,161,154],SNOW)
	b.poly([123,159,208,169,290,142,276,179,241,203,179,192],SHADE)
	b.poly([102,155,167,133,201,143,156,163,112,168],GOLD,5)
	b.poly([172,173,301,126,356,42-tip,400,27-tip,369,161,245,219,177,201],SEA,8)
	b.poly([181,180,314,135,369,51-tip,390,40-tip,337,157,243,197],ICE)
	b.poly([181,181,241,198,339,151,372,114,365,156,244,214,181,197],DEEP)
	b.poly([350,54-tip,356,42-tip,400,27-tip,393,55-tip,332,83-tip],GOLD,5)
	b.line([250,155,276,143,265,165],FOAM,8)
	b.line([281,141,307,129,296,151],FOAM,8)
	b.dot(389,41-tip,11,INK)
	b.dot(389,41-tip,7,ICE if w>0 else SEA)
	_bolt(b,193,184)
	_bolt(b,229,191)

static func _balloon(b:Island.Brush,w:float) -> void:
	var a:=5*w
	b.poly([195,164,151,129,123,92,126,61,146,34,178,18,220,12,263,18,294,34,314,61,317,92,292,130,245,164],HOT,7)
	b.poly([134,95,162,100,196,104,248,99,289,83,311,63,313,90,289,127,244,160,197,160,154,127],RUST)
	b.poly([197,18,170,41,160,70,165,99,199,155,181,141,144,99,139,70,151,41,175,25],FOAM,4)
	b.poly([240,17,273,33,295,58,301,84,284,116,242,160,257,115,271,83,269,56,258,33],FOAM,4)
	b.poly([216,15,209,46,206,77,215,156,231,157,239,90,237,53,225,15],GOLD,4)
	b.line([128,80,170,99,217,106,267,98,313,81],INK,7)
	b.line([133,79,172,96,217,103,266,95,308,80],FOAM,3)
	b.line([179,55,186,42,197,34],Color("#ffa069"),8)
	b.poly([187,150,253,150,248,167,192,167],STEEL,6)
	for x in [195,245]:b.line([x,166,x-4+a,210],INK,6)
	b.poly([210+a,210,207+a,196,218+a,171-a,226+a,186,233+a,180,235+a,203,228+a,210],HOT,4)
	b.poly([216+a,208,220+a,190-a,229+a,204,226+a,211],GOLD)
	b.poly([182+a,207,258+a,207,251+a,241,192+a,241],Color("#b76434"),6)
	b.poly([177+a,202,262+a,202,260+a,216,180+a,216],GOLD,6)
	b.line([204+a,218,206+a,238,226+a,238,229+a,218],INK,5)
	b.dot(217+a,226,5,FOAM)

static func _injector(b:Island.Brush,w:float) -> void:
	# Szybkozłącze, zawór i wskazówka ciśnieniomierza.
	b.line([94,145,54,143,34,116,36,83,62,65,136,68,176,112],INK,24)
	b.line([94,145,54,143,34,116,36,83,62,65,136,68,176,112],GOLD,10)
	b.poly([63,122,91,92,264,92,304,108,328,138,330,177,309,207,272,218,108,218,73,202,58,166],HOT,8)
	b.poly([65,169,102,181,268,177,309,156,322,135,326,175,305,202,270,213,109,213,78,198],RUST)
	b.line([89,124,111,110,239,109],Color("#ffb570"),10)
	b.poly([97,93,119,93,107,125,108,181,124,218,101,218,86,179,85,129],STEEL,6)
	b.poly([254,92,276,95,289,126,289,182,271,218,249,218,264,178,265,130],STEEL,6)
	b.poly([188,108,227,107,198,141,233,141,170,202,181,161,152,162],GOLD,6)
	b.line([196,117,182,138],FOAM,6)
	b.poly([324,125,355,125,373,145,373,165,353,184,324,184],GOLD,7)
	b.poly([353,135,391,136,407,125,406,184,389,171,353,171],STEEL,6)
	b.line([364,149,394,149],SNOW,6)
	b.line([338,140,338,169],RUST,5)
	b.line([304,114,304,85,341,85,341,58],INK,19)
	b.line([304,114,304,85,341,85,341,58],STEEL,9)
	b.poly([316,41,367,41,367,58,315,58],HOT,6)
	b.dot(276,65,39,INK)
	b.dot(276,65,32,FOAM)
	b.line([254,62,262,47,281,43,292,48],SEA,7)
	b.line([296,53,300,65],HOT,7)
	b.line([276,66,286+w*5,50+w*2],INK,6)
	b.dot(276,66,7,INK)
	_bolt(b,100,151)
	_bolt(b,276,151)

static func _tank(b:Island.Brush,w:float) -> void:
	b.line([130,62,78,78,62,114,70,159,109,181],INK,26)
	b.line([130,62,78,78,62,114,70,159,109,181],STEEL,13)
	b.poly([114,54,128,28,160,28,169,58],STEEL,6)
	b.poly([96,19,164,19,166,35,102,35],GOLD,6)
	b.poly([101,64,126,51,288,50,328,77,342,112,342,168,315,201,276,217,123,217,96,197,84,165,84,99],BLUE,8)
	b.poly([91,153,132,180,276,177,314,156,337,116,338,166,312,197,275,212,125,212,101,194],DEEP)
	b.poly([101,70,127,57,284,55,311,74,284,84,138,89,101,109],ICE)
	for x in [118,275]:
		b.poly([x,52,x+20,51,x+8,88,x+8,175,x+18,216,x-3,216,x-16,176,x-16,94],STEEL,6)
		_bolt(b,x-4,145)
	b.poly([151,46,249,46,271,55,255,69,244,68,237,92,226,71,206,71,194,81,184,68,164,69,147,58],SNOW,5)
	b.poly([315,80,344,74,360,87,367,136,355,183,325,193,309,176,324,133],STEEL,6)
	b.poly([330,101,351,99,355,135,345,163,325,163,334,132],DEEP,5)
	b.line([341,113,343,133,338,149],ICE if w>-.4 else SEA,7)
	# Płatek śniegu na przedniej ściance zbiornika.
	for arm in 6:
		var v:=Vector2.from_angle(arm*PI/3.-PI/2.)
		var p:=Vector2(191,138)
		for twig in [v*40.,v*32.+v.orthogonal()*11.,v*32.-v.orthogonal()*11.]:
			var a:=p+(Vector2.ZERO if twig.length()>38. else v*20.)
			b.line([a.x,a.y,p.x+twig.x,p.y+twig.y],SNOW,6)
	for j in 3:
		var x:=371.+j*15.
		b.dot(x,116.-j*15.+w*6.,8.-j*2.,ICE)

static func _spear(b:Island.Brush,w:float) -> void:
	var point:=4*w
	b.poly([76,138,189,136,248,152,254,178,207,192,117,181,75,165],Color("#93502d"),7)
	b.poly([60,81,112,99,318,101,333,131,294,152,81,151,50,127],STEEL,7)
	b.poly([71,129,319,122,289,147,84,147],SHADE)
	b.line([92,106,258,106],SNOW,6)
	b.poly([92,100,36,64,47,108,26,135,78,143,108,124],HOT,6)
	b.line([42,118,341+point,118],INK,22)
	b.line([42,118,341+point,118],GOLD,10)
	for j in 5:
		var x:=111.+j*23.
		b.line([x-9,148,x+8,90],INK,21)
		b.line([x-9,148,x+8,90],SEA,11)
		b.dot(x+5,99,4,ICE)
	b.poly([256,86,282,86,282,157,255,157],GOLD,7)
	b.poly([300+point,62,408+point,118,302+point,179,319+point,142,291+point,134,291+point,102,319+point,97],SNOW,7)
	b.poly([301+point,118,395+point,118,313+point,168,326+point,139,297+point,131],STEEL)
	b.line([322+point,90,358+point,108],FOAM,7)
	b.dot(167,187,42,INK)
	b.dot(167,187,35,GOLD)
	b.dot(167,187,25,RUST)
	_bolt(b,167,187)
	b.line([194,207,272,209,296,192,304,166],INK,7)
	_bolt(b,269,119)

static func _ram(b:Island.Brush,w:float) -> void:
	b.poly([70,84,148,84,148,182,65,182,46,163,46,106],DEEP,8)
	b.line([64,107,65,158],ICE,7)
	for y in [94,167]:
		b.line([106,y,238,y],INK,31)
		b.line([106,y,238,y],STEEL,17)
		b.line([104,y-4,208,y-4],SNOW,5)
		b.poly([86,y-24,109,y-24,109,y+23,86,y+23],GOLD,6)
	b.poly([151,60,205,29,270,45,375,130,272,216,204,231,151,200],GOLD,8)
	b.poly([158,138,311,125,363,136,267,211,205,226,158,195],Color("#e47127"))
	b.poly([209,29,272,42,390,130,274,218,208,231,248,171,259,129,246,86],STEEL,8)
	b.poly([218,35,268,47,377,128,265,123,251,81],SNOW)
	b.poly([265,144,359,140,270,211,222,221,252,174],SHADE)
	b.line([266,130,383,130],INK,7)
	b.line([156,61,207,36,242,89,255,130,238,177,207,223,155,200],INK,6)
	for y in [73,126]:
		b.poly([158,y,179,y-8,207,y+21,179,y+50,158,y+43,178,y+21],INK)
	for y in [59,201]:_bolt(b,202,y)
	_bolt(b,236,130)
	var flash:=maxf(0.,w)*11.
	if flash>1.:
		b.line([307-flash,98,307+flash,98],Color.WHITE,4)
		b.line([307,98-flash*1.6,307,98+flash*1.6],Color.WHITE,4)
