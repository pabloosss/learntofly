extends Control

## Identyczne wykroje na wieszaku, w warsztacie i na trasie. Punkty mocowania
## podajemy w pikselach pozy, przed obrotem i oddaleniem kamery.
const PINS = {
	0:Vector4(232,82,91,193), 5:Vector4(263,81,133,190), 6:Vector4(292,64,160,103),
	7:Vector4(292,60,158,98), 8:Vector4(289,69,173,140),
	10:Vector4(300,148,169,149), 11:Vector4(284,55,159,61),
	12:Vector4(239,82,98,193), 13:Vector4(205,54,104,192),
	14:Vector4(260,105,87,163), 15:Vector4(275,141,148,150),
	16:Vector4(283,65,161,78), 17:Vector4(274,53,165,146)
}
const CLASSIC=["#ffffff","#ffdc76","#82ecc5","#c3a0ff","#86d8ff","#ff8baf"]
# Kurtka, lamówka, pióra. Dla każdej serii inne kroje nakrycia i własny haft.
const THREAD=[
	"327799 f8c047 ffe7c5","9e4724 66e3ff fff3cd","7e4432 ffbe15 ffe165","d84119 fffd79 ffb972",
	"343054 ea3745 ffe3cd","802856 ffa734 ffd2ba","14285b fed153 fff0db","16435b 62ffd4 6eece9",
	"ba6019 ffd457 ffd68e","f2e7c2 16689b e1f4ff","773180 f486ce d2a2ff","165580 82ffe8 80fff9",
	"b45529 75d8be ffd6a4","fbf3d9 e89c13 fff9e7","116099 ffc832 ffde76","212448 ffd433 ffaf42",
	"198e96 ff7149 b9fdee","53733a e7b970 e1fea3","602e46 ff691f ff974c","be1c27 fff24a ffc133",
	"297aa6 fff0c0 c1f1ff","71503f bbdbe4 e7fcff","467fda 93ffff 8ff8ff","511e92 46ffba bab4ff",
	"f2f4ff f56728 b7edff","e84737 fbe7b6 ffd1cf","423583 fcce51 cabaee","352567 ff83eb abb1ff",
	"279a63 f16d9b ecffa6","a4213b f4ba47 ff9681","1a4681 ffdb60 b5fbff","b02e38 5df6b3 ffc5be"
]
const SIGNS=[
	"M0 -13Q19 1 0 14Q-19 1 0 -13M0 5V-6",
	"M-11 0Q-12 -14 0 -13Q12 -14 11 0L6 5V10H-6V5ZM-6 -3H-4M4 -3H6",
	"M0 -14V10M-5 -7H5M-10 2Q0 19 10 2",
	"M-14 0Q0 -13 14 0Q0 13 -14 0ZM-1 0H1",
	"M-9 10L0 -13L9 10L0 6Z",
	"M0 -12V12M-11 -7L11 7M-11 7L11 -7",
	"M0 -14L4 -5L14 -4L7 3L9 12L0 7L-9 12L-7 3L-14 -4L-4 -5Z",
	"M-10 -2H10V10H-10ZM0 10V-2Q-14 -7 -8 -12Q-2 -15 0 -2Q2 -15 8 -12Q14 -7 0 -2"
]
static var _cuts={}
static var _colors={}
const Actor=preload("res://ui/rig/Personality.gd")
var pilot
var outfit=""
var feathers=[]
var base_tint=Color.WHITE

static func worn(s:Dictionary)->String:
	return str(s.get("closet",{}).get("wear",""))

static func number(id:String)->int:
	if id.length()!=3 or not id.begins_with("s") or not id.substr(1).is_valid_int():return -1
	var n=int(id.substr(1))
	return n if n>=0 and n<THREAD.size() else -1

static func _path(d:String,fill:String="A",width:int=4)->String:
	return '<path d="%s" fill="%s" stroke-width="%d"/>'%[d,fill,width]

static func _dot(x:int,y:int,r:int,fill:String="B")->String:
	return '<circle cx="%d" cy="%d" r="%d" fill="%s"/>'%[x,y,r,fill]

const STAMP='<path d="M-13 6Q-1 16 13 3Q7 19 -8 12Z" stroke="none" fill="#51244a" opacity=".38"/><path d="M-12 -7L-8 -11" stroke="#fffce1" stroke-width="3"/>'

static func _badge(i:int,x:int,y:int)->String:
	return '<g transform="translate(%d %d) scale(.8)">'%[x,y]+_dot(0,0,17)+STAMP+_path(SIGNS[i>>2],"none",3)+'</g>'

static func _hat(i:int)->String:
	var band=_path("M-54 -27Q-22 -41 31 -40L32 -24Q-17 -25 -51 -10Z","B")
	var brim=_path("M-59 -11Q-16 -23 40 -27Q61 -38 33 -39Q-72 -32 -59 -11Z","A")
	var cap=_path("M-54 -11Q-71 -78 -20 -77Q26 -77 33 -29Q-7 -33 -54 -11Z")
	cap+='<path d="M-52 -47Q-40 -77 1 -69Q-32 -66 -52 -47Z" fill="white" opacity=".38" stroke="none"/>'
	var crown=_path("M-54 -14L-81 -80L-34 -58L-21 -104L9 -63L39 -88L29 -30Z")
	var fin=_path("M-38 -56Q-94 -54 -101 -103Q-64 -96 -38 -56Z","B")+_path("M-80 -85L-34 -44","none",3)
	var badge=_badge(i,-8,-51)
	var hat=""
	match i:
		0,28: # słomiany kapelusz
			hat=_path("M-64 -31L-53 -73Q-18 -89 15 -76L29 -37Z","#e8a43b")+band
			hat+=_path("M-95 4L-80 -8L-94 -7Q-43 -45 49 -46L66 -35Q-9 -27 -95 4Z","#ffda6d")
			hat+=_path("M-64 -17L-56 -12M-48 -22L-41 -17M-27 -30L-20 -24M0 -34L6 -28","none",2)
			if i==28:
				for a in 5:hat+=_dot(roundi(-31+14*cos(TAU*a/5)),roundi(-49+14*sin(TAU*a/5)),10)
				hat+=_dot(-31,-49,9,"#ffe946")
		1,26:
			hat=cap+band+_path("M-60 -34Q-64 -2 -47 16L-34 7L-32 -28Z")
			for x in [-23,12]:
				hat+=_dot(x,-46,18,"#fdb530")+_dot(x,-46,13,"#50d0ec")
				hat+=_path("M%d -44l11 -10"%[x-7],"none",2).replace("/>",' stroke="white"/>')
			if i==26:hat+=fin
		2:
			hat=_path("M-53 -24L-62 -72L-23 -61L11 -80L26 -34Z")+band+brim+badge
		3,15:
			for a in 7:
				hat+='<g transform="rotate(%d)">'%[-81+22*a]+_path("M-17 -38L0 -105L17 -38Z","B")+'</g>'
			hat+=cap+band+_dot(-12,-54,21)+_dot(-11,-55,13,"#fc720e")
		4,5,6,7:
			if i==5 or i==7:hat+=fin
			if i==6:
				hat+=_path("M-55 -13L-75 -79L-17 -91L41 -82L28 -26Z")+band+brim+badge
			else:
				hat+=_path("M-62 -6L-96 -45Q-61 -32 -43 -68Q-20 -105 14 -68Q42 -37 57 -62L38 -24Q-22 -28 -62 -6Z")
				hat+=_path("M-80 -36Q-59 -28 -40 -54Q-12 -95 13 -58Q34 -36 43 -46L41 -38Q21 -29 5 -51Q-14 -77 -32 -49Q-57 -19 -75 -28Z","B",2)
				hat+=_badge(i,-13,-45)
			if i==4:
				hat+=_path("M-45 -8L-3 -14L-4 0Q-15 24 -34 9Z","#322439")
		8,24,25:
			hat=_dot(0,-3,58)+_dot(0,-3,49,"A")+_dot(0,-3,44,"#bcf7ff")
			# Przezroczysta szyba i dwie plamy światła.
			hat=hat.replace('fill="#bcf7ff"','fill="#bcf7ff" fill-opacity=".12"')
			hat=hat.replace('r="58" fill="B"','r="58" fill="none" stroke-width="15"').replace('r="49" fill="A"','r="49" fill="none" stroke="A" stroke-width="12"')
			hat+=_path("M-34 -20Q-24 -40 0 -41L-24 -20Z","white",0)+_badge(i,-54,8)
			if i==8:hat+=_path("M-38 -55L-46 -76H-13V-59Z")
			else:hat+=_path("M-47 -31L-65 -74","none",5)+_dot(-65,-76,8)
		9:
			hat+=_path("M-56 -12L-82 -55Q-29 -100 49 -61L25 -28Z")+band+badge
		10:
			hat+=_path("M-56 4Q-99 -3 -72 -57Q-64 -99 -16 -93Q31 -90 32 -33L-33 -16Q-63 23 -92 13Q-110 8 -85 -15Q-88 4 -56 4Z")
			for x in [-38,-7]:
				hat+=_dot(x,-56,14,"white")+_dot(x+4,-57,5,"#201830")
			hat+=_path("M-47 -31Q-30 -44 -7 -25L-26 -34Z","B")
		11,22,30:
			hat+=crown+band+badge
			for x in [-81,-21,39]:hat+=_dot(x,-104 if x==-21 else (-80 if x==-81 else -88),7)
		12,13,14:
			hat+=_path("M-46 66L-86 2Q-88 -77 -20 -83Q25 -80 35 -30L-38 -21L-13 65Z")
			for j in 4:
				hat+=_path("M-75 %dl34 -9l4 9l-33 10Z"%[-8+j*15],"B",2)
			hat+=band+_badge(i,-4,-41)
			if i==14:hat+=_path("M-7 -56Q-29 -89 2 -96Q32 -93 7 -55Z","B")+_dot(4,-83,5,"#ff5135")
			if i==13:hat+=_dot(-16,-73,19)
		16,17:
			if i==16:
				hat+=band+_path("M-54 -17L-80 -42L-65 -11L-95 9Z","B")
				hat+=_path("M-42 -6L29 -19L26 0L6 5L0 -5L-9 -4L-13 9L-34 11Z","#253245")
				hat+=_path("M-32 6L-20 -6M10 -4L20 -14","none",4).replace("/>",' stroke="B"/>')
			else:hat+=cap+band+brim+badge
		18,19,23,27:
			hat+=_path("M-53 -10Q-91 -29 -78 -87L-56 -53Q-66 -80 -27 -108L-25 -65L-4 -98L-2 -51L26 -66L33 -24Z")
			hat+=_path("M-42 -14L-60 -51L-37 -36L-33 -76L-14 -36L6 -63L7 -28Z","B",2)+band+badge
		20,31:
			hat+=_path("M-56 -18Q-50 -86 -82 -59Q-13 -121 33 -34Z")+_dot(-81,-60,15,"#fffcf2")
			hat+=_path("M-65 -24Q-24 -52 37 -48L38 -26Q-11 -27 -57 -5Z","#fffcf2")+badge
		21,29:
			hat+=cap+band
			if i==21:hat+=_path("M-46 -28Q-98 -39 -92 -90Q-76 -53 -43 -53ZM17 -49Q44 -57 46 -92Q65 -47 26 -30Z","#fff2cf")
			else:hat+=_path("M-19 -41Q-68 -43 -66 -95Q-27 -36 30 -100Q27 -53 -19 -41Z","B")+_path("M-43 -28L-27 30L-81 24L-64 -23Z")
			hat+=badge
	return hat

static func _coat(i:int)->String:
	var jacket=_path("M-44 1Q-33 -27 13 -24L44 -15L39 10L16 22L-40 23L-30 13Z")
	jacket+='<path d="M-29 17Q4 17 40 1L37 9L14 20L-35 21Z" stroke="none" fill="#220f3a" opacity=".4"/>'
	jacket+='<path d="M-25 16L-20 16M-15 16L-10 16M-5 16L0 16M32 -14L37 -12" stroke="#fff1ba" stroke-width="2"/>'
	jacket+=_path("M-4 -19L10 19L23 14L18 -24Z","B",3)
	jacket+=_path("M-46 5Q-35 -19 2 -14L-6 -6L7 0L-25 16L-21 7Z","C",3)
	jacket+=_path("M-38 4L-18 -3M-34 10L-12 2","none",2)
	match i>>2:
		0,7:jacket+=_path("M-25 -15L-11 7L-4 5L-18 -20Z","B",2)
		1,3:jacket+=_path("M-47 -7L-63 -33L-29 -20L-19 -37L-8 -14Z","B")
		2,6:jacket+=_path("M-54 -4L-54 -17Q-36 -30 -5 -27L-1 -13Q-33 -13 -54 -4Z","B")
		4,5:jacket+=_path("M-22 -14Q-56 -6 -66 -38L-49 -26L-47 -46L-14 -19Z","B")
	return jacket+_badge(i,21,0)

static func _cut(n:int,hat:bool)->Texture2D:
	var key=n*2+int(hat)
	if not _cuts.has(key):
		var colors=THREAD[n].split(" ")
		var html=_hat(n) if hat else _coat(n)
		for j in 3:html=html.replace('"'+["A","B","C"][j]+'"','"#'+colors[j]+'"')
		var svg='<svg xmlns="http://www.w3.org/2000/svg" width="184" height="196" viewBox="-110 -119 184 196" stroke="#241631" stroke-width="4" stroke-linecap="round" stroke-linejoin="round" fill="none">'+html+'</svg>'
		var img=Image.new()
		img.load_svg_from_string(svg,2.0)
		img.generate_mipmaps()
		_cuts[key]=ImageTexture.create_from_image(img)
	return _cuts[key]

static func _color(n:int,channel:int)->Color:
	if n not in _colors:
		_colors[n]=Array(THREAD[n].split(" ")).map(func(hex):return Color(hex))
	return _colors[n][channel]

static func tint(id:String)->Color:
	var n=number(id)
	if n<0:return Color.WHITE
	return Color.WHITE.lerp(_color(n,2),.55)

static func _piece(c,n:int,hat:bool,pin:Vector2,s:float):
	c.draw_texture_rect(_cut(n,hat),Rect2(pin-Vector2(110,119)*s,Vector2(184,196)*s),false)

static func _spats(c,n:int,p:Vector2,s:float):
	var a=p-Vector2(7,3)*s
	var b=p+Vector2(10,4)*s
	c.draw_line(a,b,Color("#241631"),18*s,true)
	c.draw_line(a,b,_color(n,0),12*s,true)
	c.draw_circle(b,7*s,Color("#241631"),true,-1,true)
	c.draw_circle(b,4*s,_color(n,1),true,-1,true)

static func dress(c,id:String,pose:int,corner:Vector2,s:float,head=Vector2.ZERO,clock_s=0.0):
	var n=number(id)
	if n<0 or not PINS.has(pose):return
	var pin=PINS[pose]
	var anchor=corner+Vector2(pin.x,pin.y)*s+head
	var chest=corner+Vector2(pin.z,pin.w)*s
	_piece(c,n,false,chest,s*(.63 if pose in [6,7,11,15,16] else .92))
	_piece(c,n,true,anchor,s*(.78 if pose in [6,7,11,15,16] else 1.0))
	if pose in [0,12]:
		_spats(c,n,corner+Vector2(35,292)*s,s)
		_spats(c,n,corner+Vector2(140,292)*s,s)
	if n%4<2:return
	var color=_color(n,1)
	for i in (3 if n%4==2 else 6):
		var t=fposmod(clock_s*1.14+i*.36,1.)
		var p=(anchor if i%2==0 else chest)+Vector2(-45-66*t,12*sin(i*2.)-62*t)*s
		var r=sin(t*PI)*s*(4+i%3)
		if r<.2:continue
		c.draw_circle(p,r,Color(color,.45),true,-1,true)
		c.draw_line(p-Vector2(0,r*1.6),p+Vector2(0,r*1.6),color,r*.66,true)
		c.draw_line(p-Vector2(r,0),p+Vector2(r,0),Color.WHITE,r*.44,true)

static func fit_rig(rig,id:String):
	var n=number(id)
	if n<0:return
	for i in 2:
		var pin=[Vector2(204,263),Vector2(87,264)][i]
		var shoe=Node2D.new()
		shoe.draw.connect(_spats.bind(shoe,n,pin,1.08))
		rig._feet[i].add_child(shoe)
	for hat in [false,true]:
		var layer=Node2D.new()
		layer.draw.connect(_piece.bind(layer,n,hat,Vector2(296,77) if hat else Vector2(116,172),1.05))
		var root=rig._head if hat else rig._torso
		root.add_child(layer)

static func actor(parent,id:String,motion:bool,free=true,polar=false,base=Color.WHITE):
	var chicken=Actor.new()
	parent.add_child(chicken)
	if number(id)>=0:base=tint(id)
	elif id in ["c0","c1","c2","c3","c4","c5"]:base=Color(CLASSIC[int(id[1])])
	chicken.start("#fffdf4" if base==Color.WHITE else "#"+base.to_html(false),free,polar and number(id)<0,motion)
	fit_rig(chicken,id)
	return chicken

static func preview(u,parent,box:Rect2,id:String,reaction:String="idle")->Control:
	var p=new()
	p.position=box.position
	p.size=box.size
	p.clip_contents=true
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.outfit=id
	p.base_tint=tint(id)
	if id.length()==2 and id[0]=="c":
		p.base_tint=Color(CLASSIC[clampi(int(id[1]),0,5)])
	parent.add_child(p)
	p.set_process(false)
	if box.size.x>200:
		p.pilot=actor(p,id,u.s.get("motion",true))
		p.resized.connect(p._fit)
		p._fit()
		if reaction=="soot":p.pilot.modulate=Color("#776878")
		if reaction!="idle":p.pilot.react(reaction)
	else:
		p.feathers.append(load("res://bird/0.png"))
	return p

func _fit():
	var k=minf(size.x/422.,size.y/414.)
	pilot.position=Vector2(size.x*.5-170*k,size.y*.95-316*k)
	pilot.scale=Vector2.ONE*k
	queue_redraw()

func _draw():
	if pilot:
		draw_set_transform(Vector2(size.x*.5,size.y*.95),0,Vector2(pilot.scale.x,.13*pilot.scale.y))
		draw_circle(Vector2.ZERO,122.,Color("#351a2834"),true,-1,true)
		return
	if feathers.is_empty():return
	var s=minf(size.x/375.,size.y/438.)
	var wh=feathers[0].get_size()
	var corner=Vector2(-wh.x*.5,-wh.y)
	draw_set_transform(Vector2(size.x*.5,size.y*.95),0,Vector2.ONE*s)
	draw_texture(feathers[0],corner,base_tint)
	dress(self,outfit,0,corner,1.)
