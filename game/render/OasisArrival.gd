extends RefCounted

# Czas sceny jest niezależny od kroku symulacji i prędkości ostatniego lotu.
const DURATION=4.4
const TOUCH=1.56
const STORK_FALL=2.2
const TITLE=2.67
const INK=Color("#261638")
const WHITE=Color("#fffdf0")
const BEAK=Color("#ff5637")

func prepare(v):
	v._svg("oa_tree",215,530,"""
	<path d="M9 508Q26 177 170 12L202 35Q82 240 110 522Z" fill="#ec8630" stroke="#291639" stroke-width="9"/>
	<path d="M95 509Q77 233 184 51Q56 231 63 510Z" fill="#b14b2d" stroke="none"/>
	<path d="M23 425Q70 411 100 435M39 327Q80 319 102 337M61 237Q93 232 115 256M95 153Q123 154 141 170M132 78Q157 86 173 101" stroke="#662035" stroke-width="8"/>
	<path d="M34 397L41 351M52 297L61 259M79 213L92 180" stroke="#ffc946" stroke-width="11"/>
	""",1.3)
	v._svg("oa_leaf",300,154,"""
	<path d="M7 79Q168 -92 294 146L250 125L226 87L235 120L160 96L144 62L146 94Q84 73 7 79Z" fill="#97dd23" stroke="#241837" stroke-width="8"/>
	<path d="M20 74Q143 -55 261 101Q145 5 20 74Z" fill="#def536" stroke="none"/>
	<path d="M17 76Q93 41 142 62L142 87Q72 71 17 76M153 63Q195 70 220 89L229 113L164 92Z" fill="#3ba035" stroke="none"/>
	<path d="M24 73Q158 22 266 117" stroke="#326329" stroke-width="4"/>
	""",1.3)
	v._svg("oa_cloud",380,112,"""
	<path d="M5 100Q24 65 64 74Q69 43 112 56C120 -1 201 -22 227 49Q284 19 307 74Q346 70 375 101Z" stroke="none" fill="#fffae5"/>
	<path d="M16 99Q90 85 109 88Q137 55 179 78Q203 63 222 80Q267 58 292 88Q354 87 375 101Z" fill="#ffd7a3" stroke="none"/>
	""",1.1)
	v._svg("oa_hills",680,186,"""
	<path d="M3 178Q45 125 110 140L163 105L188 104L306 22L419 105L474 62L592 145L635 154L674 178Z" fill="#ffb965" stroke="#bd6053" stroke-width="4"/>
	<path d="M306 22L316 120L386 134L419 105ZM474 62L486 140L625 169L592 145Z" fill="#de7050" stroke="none"/>
	<path d="M273 48L306 22L345 52L323 48L316 53L301 48L296 55Z" fill="#ffe59e" stroke="none"/>
	<path d="M9 177Q35 144 64 154Q109 111 166 144Q214 114 242 149Q295 138 311 164Q377 156 402 171Q465 125 534 161Q566 132 621 166Q650 155 674 177Z" fill="#39af75" stroke="#217679" stroke-width="4"/>
	""",1.2)
	v._svg("oa_chair",316,205,"""
	<g stroke="#281537" stroke-width="6">
	<path d="M22 182L262 66L271 79L32 197ZM12 78L23 63L263 183L255 198Z" fill="#c3733f"/>
	<path d="M21 71L126 104L237 7L304 12L196 126L18 89Z" fill="#fff5db"/>
	<path d="M36 73L60 79L98 91L99 97L35 84ZM82 87L106 101L152 112L147 96L251 10L273 12L164 116L121 110ZM180 118L287 13L299 14L195 123Z" fill="#ff4744" stroke="none"/>
	<path d="M95 191L286 5L302 15L112 199ZM82 88L94 78L305 179L297 197Z" fill="#efa347"/>
	<circle cx="161" cy="121" r="11" fill="#ffda79"/>
	</g>
	""")
	v._svg("oa_wing",134,88,"""
	<path d="M6 38Q30 -5 102 7Q139 14 112 34Q146 48 109 58Q125 76 85 75Q26 93 6 38Z" stroke="#261638" fill="#261638" stroke-width="6"/>
	<path d="M7 38Q29 3 97 10Q108 16 79 29Q129 29 83 46Q118 55 73 59Q99 75 58 72Q24 71 7 38Z" stroke="#261638" fill="#fffdf1" stroke-width="4"/>
	<path d="M18 45Q39 60 71 53L57 62L70 68Q30 69 18 45" stroke="none" fill="#c4b8db"/>
	""")
	v._svg("oa_stork",116,220,"""
	<path d="M87 169Q112 207 105 212L77 205Q18 213 8 163Q4 134 50 62L73 69Q35 140 70 142Z" stroke="#261638" fill="#fffdf1" stroke-width="6"/>
	<path d="M62 81Q24 159 62 175L56 163L94 202L70 196Q39 206 20 172Q9 153 62 81" stroke="none" fill="#c8c0de"/>
	""")
	v._svg("oa_bill",124,44,"""
	<path d="M116 37Q120 9 86 8Q53 5 6 29Q60 23 116 37Z" stroke="#261638" fill="#ff7724" stroke-width="6"/>
	<path d="M29 24Q74 3 98 14Q77 13 29 24" fill="#ffe950" stroke="none"/>
	<path d="M86 20L91 21" stroke="#992633" stroke-width="5"/>
	""")

	v._svg("oa_bush",296,192,"""
	<g stroke="#261638" stroke-width="7">
	<path d="M5 180V10Q39 9 67 70Q74 11 109 15Q145 21 117 86Q193 29 194 65Q194 86 166 100Q249 77 218 123Q273 119 289 160Q225 181 5 180Z" fill="#58b82b"/>
	<path d="M10 178L8 42Q37 27 61 74Q120 44 102 110Q153 85 146 126Q223 96 205 136Q233 131 265 164Z" fill="#148852" stroke="none"/>
	<path d="M6 183L5 88Q27 79 44 112Q68 77 94 102Q99 107 97 130Q180 98 161 159Q221 137 246 178Z" fill="#9edd26"/>
	<path d="M71 174Q150 141 140 166L183 174Z" fill="#4ea716" stroke="none"/>
	<path d="M72 71Q82 16 111 27M128 85Q169 52 180 65M179 106Q211 98 209 108M44 121Q61 92 84 108M109 138Q148 121 152 142" stroke="#dcf73f" stroke-width="9"/>
	</g>
	""")
	v._svg("oa_star",132,88,"""
	<path d="M49 32Q53 3 67 5Q76 5 80 32Q124 22 125 35Q127 44 94 53Q115 79 104 82Q97 85 67 67Q34 86 26 81Q20 77 39 55Q2 46 7 36Q10 30 49 32Z" fill="#ff583c" stroke="#9e3732" stroke-width="5"/>
	<path d="M19 38L50 42Q64 41 65 14M34 73L56 58M73 40L113 35M84 56L100 73" stroke="#ff9a45" stroke-width="7"/>
	<path d="M54 49L54 50M63 34L63 35M85 43L85 44M74 54L74 55" stroke="#ffd76e" stroke-width="7"/>
	""")

func _palm(v,x,y,s,t):
	v.draw_set_transform(Vector2(x,y),0,Vector2(s,absf(s)))
	v._blit("oa_tree",-179,-19,215,530)
	for k in range(6):
		var side=1 if k%2==0 else -1
		var r=[-.85,-.74,-.08,-.13,.53,.64][k]+.045*sin(t*3+k*.8)
		var a=absf(s)*[.9,1.1,1.05,1.18,.74,.85][k]
		v.draw_set_transform(Vector2(x,y),r*side*signf(s),Vector2(side*signf(s)*a,a))
		v._blit("oa_leaf",-6,-76,300,154,Color("#72b79d") if k<2 else Color.WHITE)
	v._reset()
	for k in range(3):
		var a=x+s*(k-1)*32
		var b=y+absf(s)*(29 if k==1 else 8)
		v._dot(a,b,24*absf(s),Color("#a83d21"),INK,6*absf(s))
		v._dot(a-5*absf(s),b-6*absf(s),14*absf(s),Color("#de672b"))

func _beach(v,t,pan):
	v._grad(0,397,Color("#12adff"),Color("#98efff"))
	v._dot(939+pan*.15,172,121,Color(1,1,.6,.21))
	v._dot(939+pan*.15,172,100,Color("#fff396"))
	v._dot(935+pan*.15,161,87,Color("#fffcd5"))
	for i in 4:
		var s=[.89,.52,.78,1.15][i]
		v._blit("oa_cloud",i*360-98-t*11+pan*.21,[98,225,172,80][i],380*s,112*s)
	v._blit("oa_hills",-180+pan*.32,191,719,198)
	v._blit("oa_hills",746+pan*.32,232,580,158)
	v._grad(379,221,Color("#008ebf"),Color("#45efcf"))
	v._line(-72,380,1352,380,Color("#14729b"),4)
	for i in 42:
		var x=fposmod(v._rand(i+9)*1430+sin(2*t+i)*17+pan*.57,1540)-130
		var y=391+v._rand(i+129)*128+3*sin(3*t+i)
		var a=19+fposmod(i*12.3,34)
		var col=Color(1,1,.96,.91 if x>820 and x<1030 else .58)
		v.draw_arc(Vector2(x,y-a*1.6),a*1.6,1.07,2.07,10,col,3.8,true)
		if i%6==0:
			var r=sin(4*t+i)*8
			v._line(x,y-8-r,x,y-8+r,WHITE,3)
			v._line(x-r,y-8,x+r,y-8,WHITE,3)
	v._grad(566,240,Color("#fff18d"),Color("#ffbd4d"))
	for i in range(-4,16):
		var x=i*102+pan*.76
		var y=601+11*sin(t*2.7+.3*i)+5*sin(t*4+.9*i)
		v._oval(x,y,125,70,Color("#fffce1"))
	for i in range(-4,16):
		var x=i*102+pan*.76
		var y=615+11*sin(t*2.7+.3*i)+5*sin(t*4+.9*i)
		v._oval(x,y,126,69,Color("#ffd36a"))
	v._grad(620,189,Color("#ffd36a"),Color("#ffb950"))
	for i in 68:
		var x=fposmod(i*137.1+pan,1470)-95
		var y=567+v._rand(i+210)*229
		v._oval(x,y,4+fmod(i*5.7,11),3,Color("#eca047") if i%2 else Color("#ffee9b"))
	_palm(v,1204+pan*.8,117,-.92,t+3)
	_palm(v,102+pan,133,1.0,t)
	v._blit("oa_star",218+pan,695,84,56)
	v._blit("oa_star",923+pan,709,55,36)
	v._blit("oa_bush",-108+pan*.38,490,300,175)
	v.draw_set_transform(Vector2(1358+pan,445),0,Vector2(-1,1))
	v._blit("oa_bush",0,0,226,146)
	v._reset()

func _fronds(v,t,pan):
	for side in [-1,1]:
		var x=(-31 if side<0 else 1324)+pan*.21
		for i in 3:
			var a=side*(1.16-i*.62+.035*sin(3*t+i))
			var s=(.95 if side<0 else .61)-.085*i
			v.draw_set_transform(Vector2(x,833),a,Vector2(-side*s,s))
			v._blit("oa_leaf",-6,-76,300,154,[Color("#379d89"),Color("#60cf92"),Color.WHITE][i])
	v._reset()

func _leg(v,start,knee,foot):
	var joints=PackedVector2Array([start,knee,foot,foot+Vector2(-28,3)])
	v.draw_polyline(joints,INK,17,true)
	v.draw_polyline(joints,BEAK,8,true)
	v._oval(foot.x-13,foot.y,27,9,INK)
	v._oval(foot.x-13,foot.y,22,5,BEAK)

# Bocian z leżaka traci równowagę kilka klatek po pierwszym.
func _stork(v,t,pan,seated):
	var u=t-(1.46 if seated else 1.12)
	var alarm=smoothstep(.0,.13,u)
	var leap=clampf((u-.04)/(.68 if seated else .49),0,1)
	var jump=4*leap*(1-leap)
	var fall=smoothstep(.23,.74,u) if seated else 0.0
	var x=(1057 if seated else 815)+pan+fall*15
	var y=(497 if seated else 480)-(119 if seated else 67)*jump+123*fall+sin(t*5)*3
	var s=.89 if seated else 1.0
	var rot=fall*1.22-.16*jump
	if seated:
		v._move_canvas(1048+pan,598,fall*-.18-.23*jump,.86)
		v._blit("oa_chair",-163,-200,316,205)
		v._reset()
	v._move_canvas(x,y,rot,s)
	if seated:
		_leg(v,Vector2(-9,6),Vector2(-73,-24-37*jump),Vector2(-139+46*alarm,-5-77*alarm))
		_leg(v,Vector2(7,6),Vector2(-93,6-32*jump),Vector2(-123,62-69*alarm))
	else:
		_leg(v,Vector2(-7,6),Vector2(-26-44*alarm,56-37*alarm),Vector2(-41-36*alarm,141-59*alarm))
		_leg(v,Vector2(8,7),Vector2(1,63),Vector2(17,140+13*jump-sin(t*5)*3))
	var flap=alarm*(1+.35*sin(17*u)*exp(-1.3*u))
	v.draw_set_transform(Vector2(x,y)+Vector2(0,-12*s).rotated(rot),rot-.34+.69*flap,Vector2(-.85,.85)*s)
	v._blit("oa_wing",-8,-35,134,88)
	v._move_canvas(x,y,rot,s)
	v._blit("oa_stork",-47,-169,116,220)
	v._dot(19,-113,43,WHITE,INK,6)
	v._dot(10,-97,28,WHITE)
	for i in 2:
		var a=i*29-10
		var b=-127+i*5
		v._dot(a,b,24+i*3,WHITE,INK,5)
		v._oval(a-9,b-2+alarm*7,5,8,INK)
		v._line(a-13,b-28-12*alarm,a-2,b-32-12*alarm,INK,5)
	var gap=.94*alarm+.04*sin(t*9)
	if alarm>0:
		v._poly([9,-95,-67,-99,9-74*cos(gap),-95+74*sin(gap)],Color("#701628"),INK,4)
		v._dot(-6,-91+14*alarm,8*alarm,Color("#ff4348"))
	v._blit("oa_bill",-111,-132,124,44)
	v.draw_set_transform(Vector2(x,y)+Vector2(4,-98).rotated(rot)*s,rot-gap,Vector2(.94,-.66)*s)
	v._blit("oa_bill",-114,-33,124,44)
	v._move_canvas(x,y,rot+.99-1.69*flap,s)
	v._blit("oa_wing",-6,-36,134,88)
	v._reset()
	if u>0 and u<.61:
		v._move_canvas(x,y-200,0,sin(u*PI/.61))
		for j in [-1,0,1]:
			v._poly([j*18,-6,j*49-11,-52,j*49+12,-58,j*18+10,-5],WHITE,INK,5)
		v._reset()

func _sand(v,t,x,y):
	for j in 17:
		var u=(t-.018*j)/.62
		if u<0 or u>=1:continue
		var a=x-(130+j*7)*u+sin(j)*38
		var b=y-4*u*(1-u)*(34+fmod(j*23,85))
		v._dot(a,b,(9+j%4*7)*(1-u),Color("#fff6bc"),Color("#e59138"),3*(1-u))

func _pilot(v,t):
	var u=t-TOUCH
	var approach=clampf((t-.35)/(TOUCH-.35),0,1)
	var glide=clampf(u/.93,0,1)
	var x=lerpf(-245,337,approach)+202*(2-glide)*glide
	var floor_y=662.0
	var pose=7
	var w=421.0
	var rot=.21
	var y=160+445*approach*approach
	var h=.56
	var bounce=clampf((u-.11)/.34,0,1)
	v._oval(x,floor_y+4,94+75*approach,16,Color(0.82,.38,.09,.63*smoothstep(.71,.95,approach)))
	if u<0:
		rot=.18+.28*approach-.44*smoothstep(-.31,-.02,u)
		pose=6 if u>-.27 else 7
		y=minf(y,584)
		for j in 4:
			var a=x-212-fmod(540*t+44*j,91)
			var b=y-96+j*36
			v._line(a,b,a-98,b-25,Color(1,1,1,.75),5)
	else:
		pose=15 if u<.11 else (17 if u<.32 else 16)
		rot=sin(TAU*bounce)*.19
		h=1
		y=floor_y-244*bounce*(1-bounce)
		if u>.77:
			pose=12 if u<.88 else (13 if u<1.06 else 0)
			w=283 if pose==12 else (255 if pose==13 else 275)
			y=floor_y
	if u>.11:
		v._oval((x+342)*.5,floor_y-2,(x-342)*.5,6,Color("#bb662d"))
		v._oval((x+342)*.5,floor_y+3,(x-342)*.5,3,Color("#ffea91"))
	var stretch=1.0
	if u>.77:
		var a=u-.77
		stretch=1-.32*exp(-a*4)*cos(a*22)+.014*sin(a*7)
	v.draw_set_transform(Vector2(x,y),rot,Vector2(1/sqrt(stretch),stretch))
	v._bird(pose,0,0,w,.5,h)
	v._reset()
	_sand(v,u,287,656)
	_sand(v,u-.43,410,660)

func _title(v,t):
	var u=t-TITLE
	if u<=0:return
	var k=smoothstep(0,.15,u)*(1+.17*sin(16*u-1)*exp(-3*u))
	v._move_canvas(593,150,-.082,k)
	var msg="Doleciałem!"
	var pos=Vector2(-v.marker.get_string_size(msg,0,-1,125).x*.5,42)
	for a in [10,0]:
		v.draw_string_outline(v.marker,pos+Vector2(0,a),msg,0,-1,125,24,INK)
	v.draw_string(v.marker,pos,msg,0,-1,125,WHITE)
	v.draw_string(v.marker,pos+Vector2(0,5),msg,0,-1,125,Color("#ffda2d"))
	v._reset()
	for i in 11:
		var a=i*TAU/11
		var b=fmod(u*1.8+i*1.517,2.0)
		var d=sin(PI*b*.5)
		v._move_canvas(590+cos(a)*(348+53*d),149+sin(a)*(94+35*d),u+i,d)
		v._poly([0,-16,5,-5,15,0,4,4,0,17,-4,4,-15,0,-4,-4],WHITE,INK,3)
	v._reset()

func paint(v,t:float):
	if t<=0:return
	v._reset()
	if t>.23:
		var pan=245*pow(1-clampf((t-.23)/1.94,0,1),2)
		_beach(v,t,pan)
		v._oval(823+pan,623,127,17,Color("#e68e3c"))
		v._oval(1059+pan,608+47*smoothstep(1.7,STORK_FALL,t),158,18,Color("#e68e3c"))
		_stork(v,t,pan,true)
		_stork(v,t,pan,false)
		_sand(v,t-STORK_FALL,1138,656)
		_pilot(v,t)
		_fronds(v,t,pan)
		_title(v,t)
	if t<.46:
		v._box(-72,0,1424,800,Color(1,.98,.85,1-smoothstep(0,.23,absf(t-.23))))
