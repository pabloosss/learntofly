extends RefCounted

const DATA=preload("res://Data.gd")
const Mill=preload("res://Windmill.gd")
const INK=Color("#211935")
const GOLD=Color("#ffd22b")
const CREAM=Color("#fffbe3")
const ORANGE=Color("#ff6122")
const WIDTH=260.0/320.0
const ROWS=120
static var profiles={}
var center=Vector2.ZERO
var touch=Vector2.ZERO
var size=Vector2.ZERO

# Kadr i symulacja korzystają z identycznego rozmiaru oraz przekroju przeszkody.
static func height_for(foe):
	if foe.index==7:return 960.0+clampf((foe.power-220.0)*.62,0,145)
	return 810.0+49.0*foe.index

static func depth(foe,h,y):
	# Dopóki widać grunt, podstawa stoi na nim. Wyżej przewijamy sylwetkę
	# wzdłuż jej wysokości bez przesuwania jej w bok ani zmiany rozmiaru.
	var altitude=clampf(y,0.0,float(foe.h))
	var high=DATA.elevation(altitude)+32.0+(h-560.0)*(1.0-altitude/foe.h)
	var blend=maxf(0.0,64.0-absf(h-high))
	return maxf(h,high)+blend*blend/256.0

func prepare(v):
	for i in v.FACES.size():
		if not profiles.has(i):
			var key="mill_body" if i==1 else "enemy"+str(i)
			_profile(i,v.art[key].get_image())

static func _profile(idx,im):
	if im.is_compressed():im.decompress()
	if im.has_mipmaps():im.clear_mipmaps()
	im.resize(98,ROWS,Image.INTERPOLATE_BILINEAR)
	var rows=PackedVector2Array()
	for y in ROWS:
		var a=0
		var b=97
		while a<=b and im.get_pixel(a,y).a<.10:a+=1
		while b>=a and im.get_pixel(b,y).a<.10:b-=1
		rows.append(Vector2(49-a,b-48)/98.0 if b>=a else Vector2(-1,-1))
	profiles[idx]=rows

static func _ensure_profile(idx):
	if profiles.has(idx):return
	# Symulacja może ruszyć również bez widoku, np. w trybie obliczania wyniku.
	if idx==1:
		var im=Image.new()
		im.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="260" height="320"><g fill="none" stroke-linejoin="round" stroke-linecap="round">'+Mill.HOUSING+'</g></svg>',3.0)
		_profile(idx,im)
	else:
		_profile(idx,load("res://art/foe%d.webp"%idx).get_image())

static func _slice(idx,y_norm):
	if y_norm<0 or y_norm>1:return Vector2(-1,-1)
	var p=clampf(y_norm*ROWS-.5,0,ROWS-1.001)
	var k=floori(p)
	var a=profiles[idx][k]
	var b=profiles[idx][k+1]
	return a.max(b) if a.x==-1 or b.x==-1 else a.lerp(b,p-k)

# Przekroje obróconej sylwetki kurczaka. Wartość x to odstęp środków
# w chwili styku. Wartości y i z to punkt na obrysie względem kurczaka.
static func surface(foe,y,angle,side,time,offset=INF):
	var idx=foe.get("art_id",foe.index)
	_ensure_profile(idx)
	var h=height_for(foe)
	var row=depth(foe,h,y)-DATA.elevation(maxf(0,y))-32+12*(1-smoothstep(0,1.8,y))
	var sn=sin(angle)
	var cs=cos(angle)
	var ry=sqrt(78*78*sn*sn+28*28*cs*cs)
	var skew=-(78*78-28*28)*cs*sn/ry
	var result=Vector3(-INF,0,0)
	var blades=Mill.corners(time) if idx==1 else PackedVector2Array()
	for i in range(-5,6):
		var u=i*.20
		var dy=ry*u-6*sn
		var mid=6*cs+skew*u
		var half_width=78*28/ry*sqrt(maxf(0,1-u*u))
		var dx=mid+side*half_width
		var left=offset+mid-half_width if is_finite(offset) else -INF
		var right=offset+mid+half_width if is_finite(offset) else INF
		var level=(row+dy)/h
		var body=_slice(idx,level)*WIDTH*h
		var edge=-INF
		if body.x+body.y>=0 and -body.x<=right and body.y>=left:
			edge=body.x if side>0 else body.y
		if idx==1:
			var unit=h/320.0
			edge=maxf(edge,Mill.edge(blades,level*320.0-Mill.AXLE.y,side,left/unit,right/unit)*unit)
		if edge+side*dx>result.x:
			if is_finite(offset):dx=clampf(-side*edge,left,right)-offset
			result=Vector3(edge+side*dx,dx,dy)
	return result

# Kolizja w metrach trasy, niezależna od liczby wyświetlanych klatek.
# W szybkim przelocie szukamy pierwszego kontaktu wewnątrz kroku symulacji.
static func crossing(foe,previous,prev_y,prev_angle,f,dt):
	if minf(prev_y,f.y)>foe.h:return {}
	if minf(previous,f.x)>foe.x+16 or maxf(previous,f.x)<foe.x-16:return {}
	var a=DATA.track_m(previous,f.scale_dist)
	var b=DATA.track_m(f.x,f.scale_dist)
	var m=DATA.track_m(foe.x,f.scale_dist)
	var steps=clampi(ceili(maxf(absf(b-a)*DATA.TRACK_PIXELS,absf(f.y-prev_y)*34.0)/13.0),1,64)
	var side=signf(b-a) if absf(b-a)>.00001 else (1.0 if m>=a else -1.0)
	var lo=0.0
	for j in range(steps+1):
		var hi=float(j)/steps
		var part=hi
		var found={}
		for k in 7:
			var x=lerpf(a,b,part)
			var y=lerpf(prev_y,f.y,part)
			var angle=lerp_angle(prev_angle,f.angle,part)
			var when=f.t-dt*(1-part)
			var shape=surface(foe,y,angle,side,when,(x-m)*DATA.TRACK_PIXELS) if y<=foe.h else Vector3(-INF,0,0)
			if is_finite(shape.x):
				found={"x":DATA.map_m(x,f.scale_dist),"y":y,"angle":angle,"side":side,
					"point":Vector2(shape.y,shape.z),"at":when}
				hi=part
				if j==0:break
			else:
				lo=part
				if k==0:break
			part=(lo+hi)*.5
		if not found.is_empty():return found
	return {}

func _capture(v,hit):
	# Fragment, iskry i punkt uderzenia zachowują współrzędne w świecie.
	var h=height_for(hit.foe)
	size=Vector2(h*WIDTH,h)
	center=Vector2(v._target_x(hit.foe.x),v.ground-depth(hit.foe,h,hit.y)+h*.5)
	touch=Vector2(v._target_x(hit.x),v.ground-DATA.elevation(hit.y)-32+12*(1-smoothstep(0,1.8,hit.y)))+hit.point

func scene(v):
	var hit=v.f.get("contact",{})
	if not v.enemy.is_empty() and (hit.is_empty() or hit.broken):
		var x=v._boss_x(v.enemy.x)
		if x>=-610 and x<=1890:v._enemy(v.enemy,x)
	if hit.is_empty():return
	var t=maxf(0,v.clock-hit.at)
	if t>.72 and hit.broken:return
	_capture(v,hit)
	if not hit.broken:
		v._enemy(hit.foe,center.x)
	else:
		_fragments(v,hit,t/.72)
	_burst(v,t,hit.side,hit.broken)

func _node(v,x,y,id):
	var uv=Vector2(x*.25,y*.2)
	if x>0 and x<4:uv.x+=.107*(v._rand(id+x+5*y)-.5)
	if y>0 and y<5:uv.y+=.113*(v._rand(id+x+5*y+74)-.5)
	return uv

func _fragments(v,hit,u):
	# Wspólne wierzchołki dają poszarpane krawędzie bez dziur w pierwszej
	# klatce. Każdy kawałek zachowuje własny fragment oryginalnego rysunku.
	var idx=hit.foe.get("art_id",hit.foe.index)
	var im=v.art["mill_body" if idx==1 else "enemy"+str(idx)]
	var alpha=1-smoothstep(.43,1,u)
	var ink=PackedColorArray([Color(1,1,1,alpha)])
	var dir=hit.side
	var carry=clampf(absf(hit.vx)*5,64,480)
	var split=1-exp(-12*u)
	for row in 5:
		for col in 4:
			var id=idx*41+row*4+col
			var uv=PackedVector2Array([_node(v,col,row,idx),_node(v,col+1,row,idx),_node(v,col+1,row+1,idx),_node(v,col,row+1,idx)])
			var mid=(uv[0]+uv[1]+uv[2]+uv[3])*.25
			var source=center+(mid-Vector2(.5,.5))*size
			var outward=(source-touch).normalized()
			var speed=Vector2(dir*(carry+v._rand(id+38)*161),-202-v._rand(id)*230-clampf(hit.vy*4,-130,130))
			var pos=source+(speed+outward*268)*u+Vector2(dir*24,634*u*u)
			# Odłamki najbliżej toru ruchu szybko rozchodzą się nad i pod nim.
			var gap=source.y-touch.y
			pos.y+=(1 if gap>0 else -1)*split*maxf(0,164-absf(gap))
			if pos.x< -225 or pos.x>1505 or pos.y< -240 or pos.y>1040:continue
			var spin=(v._rand(id+40)*2-1)*3.1*u
			var pts=PackedVector2Array()
			for point in uv:pts.append((point-mid)*size)
			v._move_canvas(pos.x,pos.y,spin,1-.48*u)
			v.draw_polygon(pts,ink,uv,im)
	v._reset()

	if idx==1:
		var s=size.y/320.0
		var axis=center+Vector2(0,(Mill.AXLE.y-160)*s)+Vector2(dir*440*u,-320*u+890*u*u)
		v._move_canvas(axis.x,axis.y,Mill.angle(hit.at)+u*(.75+dir*2.7),s*(1-.48*u))
		v._blit("mill_rotor",-124,-124,248,248,Color(1,1,1,alpha))
		v._reset()

func _star(v,r):
	v._poly([0,-19*r,5*r,-6*r,18*r,-8*r,8*r,3*r,13*r,16*r,0,9*r,-14*r,16*r,-8*r,2*r,-19*r,-7*r,-5*r,-6*r],GOLD,INK,2.4)

func _burst(v,t,side,broken):
	var k=(1-smoothstep(.09,.27,t))*(.48+.52*smoothstep(0,.068,t))
	if k>.01:
		v._move_canvas(touch.x,touch.y,-.11,k*(1.16 if broken else .92))
		for scale in [1.0,.76,.48]:
			var pts=[]
			for i in 26:
				var p=Vector2.from_angle(i*TAU/26)*scale*(66.0 if i%2 else 115+v._rand(i)*56)
				pts.append(p.x)
				pts.append(p.y)
			v._poly(pts,ORANGE if scale==1.0 else (GOLD if scale>.5 else CREAM),INK if scale==1.0 else Color.TRANSPARENT,5)
		v._reset()
	if t>.63:return
	var u=t/.63
	for j in 17:
		var ray=Vector2.from_angle(j*TAU/17+.16)
		var p=touch+ray*((1-pow(1-u,2))*(116+204*v._rand(j+46)))+Vector2(side*32*u,148*u*u)
		if j%3==0:
			var r=(16+v._rand(j)*23)*(1-u)
			v._dot(p.x,p.y,r,CREAM,INK,(1-u)*3)
			v._dot(p.x-r*.3,p.y-r*.4,.65*r,Color.WHITE)
		else:
			v._move_canvas(p.x,p.y,j+u*6,.42+.55*(1-u))
			if j%3==1:_star(v,1-u)
			else:v._poly([0,-6,38*(1-u),0,1,9,-11,0],ORANGE,INK,2.5)
			v._reset()

func recoil(v,hit):
	var t=v.f.crash
	var dir=hit.side
	# Odbicie zachowuje część pędu. Stromy lot w dół daje krótki odskok.
	var vx=clampf(absf(hit.vx)*11.0,210,840)
	var vy=clampf(175+absf(hit.vx)*3.1+hit.vy*7,45,470)
	var x=v.actor.x-dir*vx*(1-exp(-2.9*t))/2.9
	var floor_y=v.ground-4
	var clearance=maxf(0,floor_y-v.actor.y-22)
	var gravity=1900.0
	var land=(vy+sqrt(vy*vy+2*gravity*clearance))/gravity
	var tint=Color(v.f.shade)
	if t<land:
		var y=v.actor.y-vy*t+.5*gravity*t*t
		if y>930:return
		var rot=-hit.angle-dir*(.72+vx*.004)*(1-exp(-2.8*t))
		var squash=.19*sin(PI*clampf(t/.115,0,1))
		v.draw_set_transform(Vector2(x,y),rot,Vector2(1-squash,1+squash)*v.zoom)
		if t<.09:v._pilot(tint)
		else:v._bird(10,0,0,217,.5,.5,tint)
		v._reset()
		return
	if floor_y>940:return
	var age=t-land
	var bounce=minf(214,(gravity*land-vy)*.31)
	var hop=maxf(0,bounce*age-.5*gravity*age*age)
	v._move_canvas(x,floor_y-hop,-.02,v.zoom)
	v._bird(11,0,0,257,.44,.89,tint)
	v._reset()
	for i in 3:
		var angle=t*6+i*TAU/3
		v._move_canvas(x+20+cos(angle)*54,floor_y-78-hop+sin(angle)*16,angle*.9,.77)
		_star(v,1)
	v._reset()

func lettering(v):
	var hit=v.f.get("contact",{})
	if hit.is_empty():return
	var t=v.clock-hit.at
	var duration=.69 if hit.broken else 1.17
	if t<.012 or t>duration:return
	var k=smoothstep(.01,.08,t)*(1-smoothstep(duration-.14,duration,t))
	if k<.01:return
	var text="TRACH!" if hit.broken else "BĘC!"
	var x=clampf(v.actor.x+hit.side*174,225,1040)
	var y=clampf(v.actor.y-106,245,488)-40*smoothstep(.09,duration,t)
	v._move_canvas(x,y,-.132,k*(1+.18*sin(22*t)*exp(-t*5)))
	var pos=Vector2(-v.marker.get_string_size(text,0,-1,88).x*.5,0)
	v.draw_string_outline(v.marker,pos+Vector2(0,7),text,0,-1,88,18,INK)
	v.draw_string_outline(v.marker,pos,text,0,-1,88,15,INK)
	v.draw_string(v.marker,pos,text,0,-1,88,CREAM)
	v.draw_string(v.marker,pos+Vector2(0,4),text,0,-1,88,GOLD)
	if not hit.broken:
		var s="Brakuje %d siły"%(hit.foe.power-hit.power)
		var width=v.hand.get_string_size(s,0,-1,32).x/2+14
		v._box(-width,14,2*width,44,INK)
		v._text(s,0,45,32,CREAM,v.hand,1)
	v._reset()
