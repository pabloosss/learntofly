extends RefCounted

# Dystans na mapie wskazuje płaszczyznę trafienia, a nie środek obrazka.
# Profile brzegów pobieramy raz z pomniejszonej kopii każdej ilustracji.
const INK=Color("#211935")
const GOLD=Color("#ffd22b")
const CREAM=Color("#fffbe3")
const ORANGE=Color("#ff6122")
const WIDTH=260.0/320.0
const ROWS=120
static var profiles=[]
var last_hit=-1.0
var center=Vector2.ZERO
var touch=Vector2.ZERO
var size=Vector2.ZERO

func prepare(v):
	if not profiles.is_empty():return
	for i in v.FACES.size():
		var tex=v.art["enemy"+str(i)]
		var im=tex.get_image()
		var rows=PackedVector2Array()
		profiles.append(rows)
		if im==null or im.is_empty():continue
		if im.is_compressed() and im.decompress()!=OK:continue
		if im.has_mipmaps():im.clear_mipmaps()
		im.resize(98,ROWS,Image.INTERPOLATE_BILINEAR)
		for y in ROWS:
			var a=0
			var b=97
			while a<=b and im.get_pixel(a,y).a<.10:a+=1
			while b>=a and im.get_pixel(b,y).a<.10:b-=1
			rows.append(Vector2(49-a,b-48)/98.0 if b>=a else Vector2.ZERO)
		# Obwiednia obejmuje dziób i skrzydło. Nie wciąga kurczaka we
		# wgłębienie między ręką i brzuchem ani pod rondo kapelusza.
		var profile=PackedVector2Array()
		for y in ROWS:
			var edge=Vector2(.065,.065)
			for k in range(maxi(0,y-30),mini(ROWS,y+31)):
				var pad=maxi(0,absi(k-y)-6)*.014
				edge=edge.max(rows[k]-Vector2(pad,pad))
			profile.append(edge)
		profiles[i]=profile

func extent(idx,y_norm,side):
	if idx>=profiles.size() or profiles[idx].is_empty():return .5
	var p=clampf(y_norm*ROWS-.5,0,ROWS-1.001)
	var k=floori(p)
	var row=profiles[idx][k].lerp(profiles[idx][k+1],p-k)
	return row.x if side>0 else row.y

func reach(angle):
	# Dziób leży 84 px od osi obrotu. Przy locie pionowym pierwszy
	# kontakt przejmuje grzebień lub skrzydło.
	return 49.0+35.0*absf(cos(angle))

func offset(v,foe,side,top,h,angle):
	var edge=extent(foe.get("art_id",foe.index),(v.actor.y-top)/h,side)
	return side*(reach(angle)+h*WIDTH*edge+3.0)

func approaching(v,foe):
	var d=v._boss_x(foe.x)-v.origin
	var side=signf(d) if d!=0.0 else (-1.0 if v.f.vx<0 else 1.0)
	var h=v._boss_size(foe)
	var top=v._boss_top(foe,h)
	var high=smoothstep(0,4.0,v.f.y-foe.h)
	if v.f.y>foe.h:
		high=maxf(high,1.0-smoothstep(0,375,absf(d)))
	var push=offset(v,foe,side,top,h,v.f.angle)
	# Przy przelocie nad czubkiem rysunek przechodzi płynnie pod graczem.
	# Ostatnie metry przy ziemi są wspólne dla dzioba i krawędzi celu.
	var gap=absf(d)
	var near=side*(.57*gap+.43*105*(1-exp(-gap/105.0)))
	return v.origin+lerpf(near+push,d,high)

func _capture(v,hit):
	if last_hit==hit.at:return
	last_hit=hit.at
	var h=v._boss_size(hit.foe)
	var top=v._boss_top(hit.foe,h)
	size=Vector2(h*WIDTH,h)
	center=Vector2(v.actor.x+offset(v,hit.foe,hit.side,top,h,hit.angle),top+h*.5)
	touch=v.actor+Vector2(hit.side*reach(hit.angle),-6.0)

func scene(v):
	var f=v.f
	var hit=f.get("contact",{})
	if not v.enemy.is_empty() and (hit.is_empty() or hit.broken):
		var x=approaching(v,v.enemy)
		if x>=-610 and x<=1890:v._enemy(v.enemy,x)
	if hit.is_empty():return
	var t=maxf(0,v.clock-hit.at)
	if t>.72 and hit.broken:return
	_capture(v,hit)
	if not hit.broken:
		# Sprężysta reakcja całej bryły. Cofnięcie nie przekracza punktu trafienia.
		var kick=62.0*exp(-5.4*t)*absf(sin(14*t))
		v._enemy(hit.foe,center.x+hit.side*kick)
	elif t<.055:
		v._enemy(hit.foe,center.x+hit.side*490*t)
	else:
		_fragments(v,hit,(t-.055)/.665)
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
	var im=v.art["enemy"+str(idx)]
	var alpha=1-smoothstep(.43,1,u)
	var ink=PackedColorArray([Color(1,1,1,alpha)])
	var dir=hit.side
	for row in 5:
		for col in 4:
			var id=idx*41+row*4+col
			var uv=PackedVector2Array([_node(v,col,row,idx),_node(v,col+1,row,idx),_node(v,col+1,row+1,idx),_node(v,col,row+1,idx)])
			var mid=(uv[0]+uv[1]+uv[2]+uv[3])*.25
			var source=center+(mid-Vector2(.5,.5))*size
			var outward=(source-touch).normalized()
			var speed=Vector2(dir*(198+v._rand(id+38)*240),-324-v._rand(id)*246)
			var pos=source+(speed+outward*268)*u+Vector2(dir*24,634*u*u)
			if pos.x< -225 or pos.x>1505 or pos.y< -240 or pos.y>1040:continue
			var spin=(v._rand(id+40)*2-1)*3.1*u
			var pts=PackedVector2Array()
			for point in uv:pts.append((point-mid)*size)
			v._move_canvas(pos.x,pos.y,spin,1-.48*u)
			v.draw_polygon(pts,ink,uv,im)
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
	var u=clampf((t-.05)/.72,0,1)
	var back=(2*u-u*u)*minf(253,195+hit.power*.35)
	var x=v.actor.x-dir*back
	# Na dużej wysokości kurczak wypada dołem kadru. Przy niskim
	# zderzeniu odbija się od widocznej ziemi lub tafli.
	var end_y=minf(1000,v.ground-4)
	var y=lerpf(v.actor.y,end_y,u*u)-419*u*(1-u)
	var tint=Color(v.f.shade)
	if u>=1 and end_y>830:return
	if u<1:
		var rot=-hit.angle-dir*(u*TAU+.48*u)
		var squash=.30*sin(PI*clampf(t/.16,0,1))
		v.draw_set_transform(Vector2(x,y),rot,Vector2(1-squash,1+squash)*v.zoom)
		if u<.1:v._pilot(tint)
		else:v._bird(10,0,0,217,.5,.5,tint)
		v._reset()
	else:
		var elapsed=t-.77
		var hop=absf(sin(elapsed*15))*maxf(0,1-2.6*elapsed)*38
		v._move_canvas(x,end_y-hop,-.02,v.zoom)
		v._bird(11,0,0,257,.44,.89,tint)
		v._reset()
		for i in 3:
			var angle=t*6+i*TAU/3
			v._move_canvas(x+20+cos(angle)*54,end_y-78-hop+sin(angle)*16,angle*.9,.77)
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
	var x=clampf(touch.x+hit.side*99,225,1040)
	var y=clampf(touch.y-106,245,488)-40*smoothstep(.09,duration,t)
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
