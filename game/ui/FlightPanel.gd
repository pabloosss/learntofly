extends RefCounted

## Wskaźniki w układzie 1280 × 800. Obudowy, emalie i nadruki trafiają do
## pamięci raz, tylko wskazówki i odczyty zależą od klatki symulacji.
const INK=Color("#211935")
const PETROL=Color("#124263")
const IVORY=Color("#fffae5")
const HONEY=Color("#ffce37")
const RED=Color("#b83027")
const SPEED=Vector2(1184,709)
const PITCH=Vector2(912,719)

var pitch_ticks = PackedVector2Array()
var speed_ticks: Array[PackedVector2Array] = []
var labels: Array[Vector2] = []
var cached_limit = -1.0
var redline = 0.0
var dial_max = 120.0

func _init():
	for i in 24:
		var d = Vector2.from_angle(i * PI / 12)
		pitch_ticks.append(PITCH + d * 45)
		pitch_ticks.append(PITCH + d * (37 if i % 2 == 0 else 41))

# Każdy kolor i grubość kresek to jedna grupa. Aktualizacja tylko po zmianie sprzętu.
func _set_dial(limit: float):
	if limit == cached_limit: return
	cached_limit = limit
	dial_max = maxf(120.0, ceilf(limit * 1.35 / 40) * 40)
	redline = PI * (-.68 + 1.36 * limit / dial_max)
	labels.clear()
	speed_ticks.clear()
	for i in 4:
		speed_ticks.append(PackedVector2Array())
	for j in 25:
		var a = (-.68 + j / 24.0 * 1.36) * PI
		var d = Vector2(sin(a), -cos(a))
		var major = j % 6 == 0
		var group = int(major) + 2 * int(a >= redline)
		speed_ticks[group].append(SPEED + d * 67)
		speed_ticks[group].append(SPEED + d * (54 if major else 61))
		if major: labels.append(SPEED + d * 41)

func prepare(v):
	v._svg("ticket",218,114,"""
	<path d="M4 13L212 10L213 85L190 111H8Z" fill="#192441" opacity=".32" stroke="none"/>
	<path d="M3 9L11 3H202L211 11V83L191 105H11L4 100Z" fill="#b86632" stroke="#241934" stroke-width="4"/>
	<path d="M7 10L12 6H200L207 12V80L186 99H12L7 95Z" fill="#fff1ce" stroke="#ffc460" stroke-width="3"/>
	<path d="M7 11L13 6H199L206 12V61H7Z" fill="#114262" stroke="#261935" stroke-width="2.8"/>
	<path d="M9 13L14 8H198L204 13V18L9 39Z" fill="#28668b" stroke="none"/>
	<path d="M12 14L18 10H67M73 10H78" stroke="#7ab5c5" stroke-width="2.5"/>
	<path d="M9 63H205" stroke="#faa837" stroke-width="4"/>
	<path d="M188 101L186 80L207 80" fill="#ffa041" stroke="#762f26"/>
	<path d="M22 48V18L43 25L22 35Z" fill="#ff6137" stroke="#fff5c9" stroke-width="3"/>
	<path d="M16 48H30M49 16V50" stroke="#fdd884" stroke-width="2"/>
	<path d="M16 89L25 74L32 80L36 76L45 89Z" fill="#39aa95" stroke="#274c52"/>
	<path d="M22 79L25 74L30 79L26 78L23 80Z" fill="#fff6da" stroke="none"/>
	""",2.5)
	v._svg("goal_note",404,96,"""
	<path d="M5 9H400V83L373 91H9Z" stroke="none" fill="#183942" opacity=".32"/>
	<path d="M4 5L399 4L396 82L361 83L359 80L327 84L9 86Z" fill="#fff3d6" stroke="#211935" stroke-width="3"/>
	<path d="M6 7L397 6V40H8Z" fill="#124263" stroke="none"/>
	<path d="M7 8L396 7V14L8 24Z" fill="#29678a" stroke="none"/>
	<path d="M9 42L395 41" stroke="#e5b35b" stroke-width="3"/>
	<circle cx="31" cy="24" r="13" fill="#f6cf73" stroke="#152f38"/>
	<circle cx="31" cy="24" r="8" fill="#ca5038" stroke="#fffbe0" stroke-width="2.6"/>
	<circle cx="31" cy="24" r="2" fill="#fff9df" stroke="none"/>
	<path d="M349 11L359 22L350 35M362 11L372 22L363 35M375 11L385 22L376 35" stroke="#fec463" stroke-width="4"/>
	""")
	v._svg("panel",440,128,"""
	<path d="M4 135L15 79Q20 38 62 35L192 31L250 9L433 2L447 142Z" fill="#99442b" stroke="#211935" stroke-width="6"/>
	<path d="M12 135L21 80Q23 44 66 40L198 36L252 14L431 7L440 135Z" fill="#ff9a2c" stroke="#ffed96" stroke-width="4"/>
	<path d="M20 134L29 90Q34 55 73 50L194 44L261 22L432 13L438 136Z" fill="#1e6482" stroke="#211935" stroke-width="4"/>
	<path d="M57 77L292 48L270 122H54Z" fill="#143a56" stroke="none"/>
	<path d="M122 84L126 79H259L265 85V113L259 118H125L120 112Z" fill="#141931" stroke="#72aeb7" stroke-width="2"/>
	<path d="M134 50L238 48L231 53L131 56Z" fill="#5a9db3" stroke="none"/>
	<g fill="#ffc957" stroke="#251835" stroke-width="2.5">
	<circle cx="142" cy="65" r="6"/><circle cx="238" cy="65" r="6"/>
	<path d="M140 67L144 63M236 67L240 63"/>
	</g>
	<path d="M160 35L169 41M175 34L184 40M190 33L199 39" stroke="#a84420" stroke-width="4"/>
	""",2.5)
	# Trzy płaskie kolory metalu i światło z lewej strony obręczy.
	v._svg("ring",192,192,"""
	<circle cx="95" cy="99" r="92" fill="#221939" opacity=".38" stroke="none"/>
	<circle cx="96" cy="96" r="89" fill="#f89414" stroke="#211935" stroke-width="6"/>
	<path d="M11 91A85 85 0 0 1 181 91L157 143H35Z" fill="#ffce39" stroke="none"/>
	<path d="M29 48A83 83 0 0 1 102 13M119 16L128 19" stroke="#fff9af" stroke-width="6"/>
	<path d="M31 143A81 81 0 0 0 160 145" stroke="#da5816" stroke-width="6"/>
	<circle cx="96" cy="96" r="74" fill="#ffebae" stroke="#211935" stroke-width="5"/>
	<circle cx="96" cy="99" r="68" fill="#fffcdf" stroke="none"/>
	<path d="M31 92Q37 27 99 30Q65 37 44 78Z" fill="#ffe4a0" stroke="none"/>
	<path d="M41 117Q104 154 153 89Q151 143 96 162Q60 161 41 117Z" fill="#ffb751" opacity=".26" stroke="none"/>
	<path d="M50 95A47 47 0 0 1 124 56L71 120Z" fill="#fff" opacity=".47" stroke="none"/>
	<path d="M35 90A61 61 0 0 1 82 37M90 36H99" stroke="#fff" stroke-width="5"/>
	<g fill="#fff999" stroke="#211935" stroke-width="2.8">
	<circle cx="37" cy="37" r="4.3"/><circle cx="155" cy="37" r="4.3"/><circle cx="155" cy="155" r="4.3"/><circle cx="37" cy="155" r="4.3"/>
	<path d="M35 39L39 35M153 35L157 39M153 157L157 153M35 153L39 157"/>
	</g>""",2.5)
	v._svg("horizon",96,96,"""
	<circle cx="48" cy="48" r="46" fill="#83d3ea"/>
	<path d="M4 40Q8 21 25 12L13 33L25 26L40 42L52 37L74 18L85 26L93 47L90 62H7Z" fill="#55abbf" stroke="none"/>
	<path d="M9 32C24 39 19 24 32 31Q36 39 53 36L46 42H10Z" fill="#e5fdff" stroke="none"/>
	<path d="M3 48H93A45 45 0 0 1 3 48" fill="#d58a45" stroke="none"/>
	<path d="M8 52L38 64L59 54L90 53Q84 81 48 92Q18 89 8 52Z" fill="#ba703c" stroke="none"/>
	<path d="M15 66L30 59L62 71L79 59L85 67Q46 118 15 66" fill="#975534" stroke="none"/>
	<path d="M5 48H91" stroke="#fff7d6" stroke-width="4.5"/>
	<circle cx="48" cy="48" r="46.5" stroke="#1d353e" stroke-width="3.5"/>
	""",2.5)
	v._svg("badge",118,46,"""
	<path d="M6 5H111L116 11L113 41H4L2 12Z" fill="#211935" stroke="#211935" stroke-width="3"/>
	<path d="M6 13L9 9L108 8L111 12" stroke="#59818c"/>
	<path d="M5 41H113" stroke="#f6c271" stroke-width="3"/>
	""")
	v._svg("keycap",40,40,"""
	<rect x="2" y="4" width="36" height="34" rx="6" fill="#885d35" stroke="#1f3239" stroke-width="2"/>
	<rect x="2" y="1" width="36" height="32" rx="5" fill="#fff0c9" stroke="#21333c" stroke-width="2"/>
	<path d="M7 6H31" stroke="#fffef2" stroke-width="2.5"/>
	""")
	v._svg("panel_feather",62,23,"""
	<path d="M10 15C16 9 44 -1 58 3Q54 11 33 17L37 12L30 17L19 19L23 16L10 19Z" fill="#e5d9bb" stroke="none"/>
	<path d="M3 21L44 8" stroke="#9db3b0"/>
	""")

func distance(v):
	var f=v.f
	var meters=v._m(absf(f.x)).split(" ")
	if f.x<=-.5:meters[0]="-"+meters[0]
	var km=meters[1]=="km"
	var size=46 if not km else 39
	var w=v.marker.get_string_size(meters[0],HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var span=maxf(236,(w+(69 if km else 57))/.74)
	v._move_canvas(13,12,-.016)
	v._blit("ticket",0,0,span,114)
	var x=55*span/218.0
	v._text(meters[0],x,50,size,IVORY,v.marker)
	v._text(meters[1],x+w+7,49,26,HONEY,v.body)
	var h=floori(f.y)
	if not v.enemy.is_empty() and f.y>v.enemy.h and h==v.enemy.h:h+=1
	var title="Głębokość" if f.y<0 else "Wysokość"
	var value="%.1f m" % -f.y if f.y<0 else v._m(h)
	v._text(title,x-7,90,22,INK,v.hand)
	v._text(value,span-36,90,23 if value.length()<7 else 19,INK,v.body,2)
	v._reset()

func _fuel(v,mode):
	var f=v.f
	var title=["Bez napędu","Paliwo","Fajerwerki","Impulsy"][mode]
	v._text(title,1030,746,23 if mode in [0,2] else 25,IVORY,v.body,1)
	if mode==0:
		v._blit("panel_feather",1000,762,61,23)
	elif mode==3:
		for i in 3:
			var x=981+12*i
			v._poly([x,782,x+6,772,x,762,x+6,762,x+12,772,x+6,782],HONEY if f.charges else PETROL)
		v._text("× "+str(f.charges),1054,781,25,IVORY,v.body,1)
	else:
		var col=Color("#44efaa") if f.fuel>=.25 else Color("#ff7754")
		if mode==2 and f.boost:col=HONEY
		for i in 10:
			var x=977+11*i
			var r=clampf(float(f.fuel)*10-i,0,1)
			v._box(x,763,9,20,Color("#47575a"))
			if r<=0.0:continue
			v._box(x,763,9*r,20,col)
			v._box(x,765,9*r,4,col.lightened(.5))

func instruments(v,speed,mode):
	v._blit("panel",840,672,440,128)
	_fuel(v,mode)
	v._blit("ring",SPEED.x-96,SPEED.y-96,192,192)
	var limit=maxf(1.0,v.f.get("cap",50.0)*3.6)
	_set_dial(limit)
	v.draw_arc(SPEED,62,redline-PI/2,.18*PI,48,Color("#f8ab82"),12,true)
	v.draw_arc(SPEED,68,redline-PI/2,.18*PI,48,RED,3,true)
	for i in speed_ticks.size():
		if not speed_ticks[i].is_empty():
			v.draw_multiline(speed_ticks[i], RED if i >= 2 else INK, 3.5 if i%2 else 1.8, true)
	for i in labels.size():
		v._text(int(i*dial_max/4.0),labels[i].x,labels[i].y+6,17,INK,v.body,1)
	v._move_canvas(SPEED.x,SPEED.y,(-.68+clampf(speed/dial_max,0,1)*1.36)*PI)
	v._poly([-3,13,1,-63,5,13],Color("#4f352942"))
	v._poly([-4,10,0,-62,4,10],Color("#fa2949"),Color("#842f25"),1.5)
	v._line(0,-46,1,-6,Color("#ffb684"),1.15)
	v._reset()
	v._dot(SPEED.x,SPEED.y,7,HONEY,INK,2.4)
	v._dot(SPEED.x,SPEED.y,3,INK)
	v._blit("badge",1129,738,110,45)
	if speed>limit:v._box(1135,747,98,29,RED)
	v._text("%d km/h"%roundi(speed),1184,772,24,IVORY,v.body,1)
	_attitude(v)

func _attitude(v):
	var f=v.f
	var active=f.ramp>=1 and !f.over and !f.get("soft",false)
	var pitch=wrapf(f.angle,-PI,PI) if active else 0.0
	var course=atan2(f.vy,f.vx) if active and f.speed>.5 else pitch
	var stall=active and f.get("stall",false)
	v._blit("ring",PITCH.x-65,PITCH.y-65,130,130)
	v._blit("horizon",PITCH.x-48,PITCH.y-48,96,96)
	if stall:v.draw_arc(PITCH,56,0,TAU,52,RED,6,true)
	v.draw_multiline(pitch_ticks, INK, 2, true)
	v._move_canvas(PITCH.x,PITCH.y,-course)
	v._poly([36,0,51,-8,51,8],Color("#25d7ff"),INK,2)
	v._move_canvas(PITCH.x,PITCH.y,-pitch)
	v._poly([-29,-3,21,-3,20,-7,37,0,20,7,21,3,-29,3],IVORY,INK,2.5)
	v._poly([4,-2,23,-2,22,-5,34,0,23,5,23,2,4,2],Color("#da3924"))
	v._reset()
	v._dot(PITCH.x,PITCH.y,5,HONEY,INK,2.3)
	v._blit("badge",875,760,74,37)
	v._text("%d°"%roundi(rad_to_deg(pitch)),PITCH.x,787,22,IVORY,v.body,1)
	if stall:
		v._move_canvas(1094,598-145*smoothstep(762,850,v.hud.marker_x),-.028)
		v._poly([-167,-26,157,-22,153,25,-171,20],RED,INK,2.5)
		v._text("Przeciągnięcie!    S   wyrównaj",-8,8,26,IVORY,v.hand,1)
		v._reset()

func _key(v,x,width,caption,alpha):
	v._blit("keycap",x,-20,width,40,Color(Color.WHITE,alpha))
	v._text(caption,x+width*.5,5,13 if width<50 and caption.length()>1 else 23,Color(INK,alpha),v.body,1)

func controls(v,mode,alpha):
	var end=472 if mode==0 else 715
	var shadow=Color(INK,.95*alpha)
	var text=Color(IVORY,alpha)
	v._move_canvas(22,686 if v.attached else 750,-.013)
	v._poly([-10,-27,end+7,-27,end-5,0,end+7,27,-10,27],shadow,Color(INK,alpha),2)
	v._line(-8,26,end+4,26,Color(HONEY,alpha),3)
	var input=v.controls
	_key(v,0,40,input.caption(0),alpha)
	_key(v,40,40,input.caption(1),alpha)
	v._text("Kąt  ·  trzymaj do 360°",89,8,24,text,v.hand)
	_key(v,318,40,input.caption(2),alpha)
	v._text("Wyrównaj",365,8,24,text,v.hand)
	if mode:
		_key(v,462,94,input.caption(3),alpha)
		v._text(["","Przytrzymaj","Odpal raz","Jeden impuls"][mode],565,8,24,text,v.hand)
	v._reset()

func location(v):
	var w=v.hand.get_string_size(v.zone,HORIZONTAL_ALIGNMENT_LEFT,-1,30).x+70.0
	v._move_canvas(13,757,-.013)
	v._poly([0,-24,w,-24,w-11,0,w,24,0,24],Color(INK,.93),INK,2)
	v._line(0,22,w-3,22,HONEY,2)
	v._dot(22,-4,9,HONEY)
	v._poly([14,1,22,14,30,1],HONEY)
	v._dot(22,-4,4,INK)
	v._text(v.zone,42,9,30,IVORY,v.hand)
	v._reset()
