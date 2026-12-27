extends RefCounted

const Enemies = preload("res://enemies/Enemies.gd")
## Przyrządy, znacznik celu i komunikaty korzystają z gotowego kadru lotu.
const World = preload("res://world/World.gd")

var card_id=-1
var card_time=-1.0
var warning_range=400.0
var passed_time=-1.0
var target_side=0.0
var marker_x=-1.0

# Środek i promień portretu w układzie 260 × 320. Każde kółko
# korzysta z dokładnie tej ilustracji, która stoi na trasie.
const FACES=[
	Vector3(128,125,124), Vector3(130,132,129), Vector3(127,132,126),
	Vector3(110,111,109), Vector3(122,130,120), Vector3(124,130,122),
	Vector3(123,122,120), Vector3(112,124,111), Vector3(115,128,114),
	Vector3(119,134,118), Vector3(130,146,126), Vector3(128,132,124),
	Vector3(130,132,126), Vector3(126,146,122), Vector3(130,148,126),
	Vector3(130,138,126)
]

static var portrait_points = PackedVector2Array()
static var portrait_uvs: Array[PackedVector2Array] = []
static var white = PackedColorArray([Color.WHITE])

func _init():
	# Koło i współrzędne wycinków są stałe dla wszystkich lotów.
	if not portrait_points.is_empty(): return
	for i in 64:
		portrait_points.append(Vector2.from_angle(i * TAU / 64.0) * 46)
	for face in FACES:
		var uv = PackedVector2Array()
		for i in 64:
			var dir = Vector2.from_angle(i * TAU / 64.0)
			uv.append((Vector2(face.x, face.y) + dir * face.z) / Vector2(260, 320))
		portrait_uvs.append(uv)

func _portrait(v, foe):
	var idx = foe.get("art_id", foe.index)
	v.draw_polygon(portrait_points, white, portrait_uvs[idx], v.art["enemy" + str(idx)])

func _hud_text(v, label,x,y,sz,col,font):
	var edge=Color("#142d4ac9") if col==v.WHITE else Color("#f3f5e878")
	v.draw_string_outline(font,Vector2(x,y),label,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,edge)
	v._text(label,x,y,sz,col,font)

func _space_stamp(v):
	var t=v.clock-v.sky.entered
	if t<0 or t>=2.6:return
	var a=smoothstep(0,.18,t)*(1.0-smoothstep(1.95,2.6,t))
	var w=1.0+.22*exp(-t*5.0)*sin(13*t)
	var y=203 if card_time>=0 else 132
	v._move_canvas(641,y-14*t,-.06,w)
	var title="KOSMOS!"
	var left=-.5*v.marker.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,51).x
	v.draw_string_outline(v.marker,Vector2(left,0),title,HORIZONTAL_ALIGNMENT_LEFT,-1,51,9,Color("#172846",a))
	v._text(title,0,0,51,Color("#ffdd73",a),v.marker,1)
	for side in [-1,1]:
		v._blit("spark",side*119-11,-33,22,29,Color(1,.93,.66,a))
	v._reset()

func _spin_stamp(v):
	var f = v.f
	var seconds=f.get("spin_flash",0.0)
	if seconds<=0 or f.over:return
	var fade=smoothstep(0,.27,seconds)
	var t=1.15-seconds
	var label="360°!"
	var ypos=v.actor.y-116-31*t
	if (v.clock-v.sky.entered<2.6 or f.impact>0) and absf(v.actor.x-640)<200 and ypos<255:
		ypos=v.actor.y+138-18*t
	v._move_canvas(v.actor.x+13,ypos,-.07,1.0+.14*sin(t*16)*exp(-t*5))
	var width=v.body.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x
	v.draw_string_outline(v.body,Vector2(-width*.5,0),label,HORIZONTAL_ALIGNMENT_LEFT,-1,36,8,Color(v.DARK,fade))
	v._text(label,0,0,36,Color("#ffe98a",fade),v.body,1)
	var px=-width*.5-25
	v.draw_arc(Vector2(px,-13),12,-2.36,2.4,22,Color(v.DARK,fade),7,true)
	v.draw_arc(Vector2(px,-13),12,-2.36,2.4,22,Color("#ffe98a",fade),3,true)
	v._poly([px-1,-12,px-6,1,px-16,-9],Color("#ffe98a",fade),Color(v.DARK,fade),2)
	var sparkle=1.0-smoothstep(.15,.55,t)
	if sparkle>0.0:
		for i in 3:
			var p=Vector2(12,-10)+Vector2.from_angle(-1.3+i*.72)*(43+t*39)
			v._blit("spark",p.x-8,p.y-10,15,20,Color(1,.92,.53,sparkle))
	v._reset()

# Podziałka co 10 m porusza się razem z wysokością. Kreski nikną na
# końcach, pozostawiając miejsce na przycisk pauzy i znacznik celu.
func _altimeter(v):
	var f = v.f
	var h=f.y
	if f.over or f.ramp<1 or h<=46:return
	var alpha=smoothstep(46,100,h)*smoothstep(World.RAMP_TIME,World.RAMP_TIME+.42,v.clock)
	var center=309.0
	for n in range(floori(h/10.0)-6,floori(h/10.0)+7):
		if n<0:continue
		var m=n*10
		var d=(h-m)*3.35
		var opacity=alpha*(1.0-smoothstep(117,182,absf(d)))
		if opacity<.01:continue
		var line=Vector2(1256,center+d)
		var whole=n%5==0
		var a=line-Vector2(25 if whole else 12,0)
		var tone=Color("#ffdd6c") if m==World.SPACE_HEIGHT else v.WHITE
		v.draw_line(a,line,Color(v.DARK,.63*opacity),5.0,true)
		v.draw_line(a,line,Color(tone,opacity),2.6 if whole else 1.8,true)
		if whole:
			var txt=str(m)
			var pos=a+Vector2(-v.body.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x-8,7)
			v.draw_string_outline(v.body,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,22,4,Color(v.DARK,.77*opacity))
			v.draw_string(v.body,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color(tone,opacity))
	v._poly([1269,center-10,1251,center,1269,center+10],Color("#ffd35d",alpha),Color(v.DARK,alpha),2.2)

func paint(v):
	var f = v.f
	_altimeter(v)
	var speed = f.speed * 3.6 if not f.over else 0.0
	var text=v.sky_ink
	v.panel.distance(v)
	v._move_canvas(24,18)
	var row=132
	if f.get("hud_level",0)>0 and f.ramp>=1 and !f.over:
		_hud_text(v, "Pion   %+.1f m/s"%f.vy,1,row,24,text,v.hand)
		row+=27
		if !f.get("submerged",false) and !f.soft:
			_hud_text(v, "Opór   %.1f%%/s"%f.get("drag_pct",0.0),1,row,24,text,v.hand)
			row+=27
	if f.gear[1]=="fan" and !f.over:
		var charge=clampf(f.get("rotor_fuel",1.0),0,1)
		_hud_text(v, "Wirnik",1,row,24,text,v.hand)
		v._box(69,row-13,101,12,Color("#fff6dd"),v.DARK,2)
		if charge>0:v._box(71,row-11,97*charge,8,v.RED if charge<.2 else Color("#297b74"))
		row+=28
	if f.get("series",false):
		_hud_text(v, "Trafienia   %d / %d"%[f.next,f.foes.size()],1,row,26,text,v.hand)
		row+=31
	if f.get("spins",0)>0:
		# Trwałe oznaczenie wyniku, także po zniknięciu animacji obok pilota.
		v._dot(14,row-8,15,v.DARK,v.WHITE,1.5)
		v.draw_arc(Vector2(14,row-8),9,-2.36,2.4,22,Color("#ffe98a"),2.4,true)
		v._poly([13,row-8,9,row+3,3,row-5],Color("#ffe98a"))
		_hud_text(v, "360°  ×%d"%f.spins,38,row+1,26,text,v.body)
	v._reset()
	marker_x=-1.0
	_goal_card(v)
	_space_stamp(v)
	_spin_stamp(v)
	if f.ramp<1 and f.get("active_car",false):
		v._move_canvas(644,132)
		v._poly([-174,-30,162,-33,165,33,-175,31],Color("#fff6e2"),Color("#62584a"))
		v._box(-146,7,293,14,Color("#d3cbc3"))
		v._box(53,7,94,14,Color("#5eb375"))
		v._box(-146,7,293,14,v.CLEAR,v.DARK)
		v._box(-148+293*f.ramp,1,6,25,Color("#e96250"),v.DARK)
		var kick=f.get("kicked",false)
		v._text(("Wybicie!" if kick else v.controls.caption(4)+"  ·  Wybij się na zielonym"),0,-3,26,Color("#136532") if f.ramp>=.68 else v.DARK,v.hand,1)
		v._reset()
	var mode=f.get("mode",0)
	v.panel.instruments(v,speed,mode)
	if v.clock<5.4 and !f.over and (marker_x<0 or marker_x>775):
		v.panel.controls(v,mode,1.0-smoothstep(4.5,5.4,v.clock))
	elif !f.over and !v.attached and (marker_x<0 or marker_x>315):
		v.panel.location(v)

# Karta z siłą i pułapem wyprzedza spotkanie. Na wysokości dodajemy zapas na
# nurkowanie. Raz znalezionego celu nie tracimy po zwolnieniu ani minięciu.
func _warning_distance(v, foe):
	var f = v.f
	var base=Enemies.radar_distance(foe)
	var extra=maxf(0.0,f.y-foe.h)
	return maxf(base,maxf(absf(f.vx)*v.dist_scale*11.0,extra*1.65))

func pin_position(v, world_x:float) -> Vector2:
	var f = v.f
	var d=v.screen_x(world_x)-v.origin
	# Podczas zjazdu początek trasy może być daleko za ekranem.
	# Kotwicą portretu jest wtedy kurczak widoczny na rampie.
	var anchor=v.actor.x if f.get("ramp",1.0)<1.0 else v.origin
	var room=1207.0-anchor if d>0 else anchor-73.0
	var near=minf(room*.62,402.0)
	var offset=absf(d)
	if offset>near:
		var sweep=room-near
		var beyond=offset-near
		var bend=minf(78.0,sweep*.42)
		var span=maxf(1,absf(v.screen_x(f.x+warning_range)-v.origin)-near)
		var u=clampf(beyond/span,0,1)
		# Przy dalekich celach zostawiamy dużo miejsca na ruch portretu.
		offset=near+bend*(1-exp(-beyond/bend))+(sweep-bend)*sqrt(u)*smoothstep(0,.15,u)
	var x=anchor+signf(d)*offset
	var y=729.0-137.0*smoothstep(730,875,x)-38.0*smoothstep(958,1120,x)
	if v.attached:y=minf(y,650.0)
	return Vector2(x,y)

func _encounter(v, dx,reveal):
	var enemy = v.enemy
	var f = v.f
	var low=f.y<=enemy.h
	var repeat=enemy.get("returning",false)
	var strong=repeat or f.power>=enemy.power
	var side=signf(dx)
	if side!=0 and target_side!=0 and side!=target_side:passed_time=v.clock
	if side!=0:target_side=side
	if dx*f.vx>0:passed_time=-1.0
	var missed=passed_time>=0
	var green=Color("#18745d")
	var danger=Color("#af392e")
	var rim=green if repeat or (low and strong and not missed) else danger
	var incoming=clampf(1.0-absf(dx)/warning_range,0,1)
	var pin=pin_position(v, enemy.x)
	marker_x=pin.x
	var full_power=maxf(1,enemy.get("full_power",enemy.power))
	var remaining=clampf(enemy.power/full_power,0,1)
	# Dane zostają w stałym miejscu, żeby dało się je odczytać nawet
	# w ostatnich metrach, gdy portret przejeżdża przez cały ekran.
	v._move_canvas(640,48-115*(1-reveal),-.009)
	v._blit("goal_note",-202,-47,404,96)
	v._text(enemy.name,0,-13,30,v.panel.IVORY,v.hand,1)
	if repeat:
		v._text("Cel pokonany  ·  "+v._m(ceili(absf(dx))),0,24,25,green,v.hand,1)
	elif missed:
		v._text("Cel za tobą!  Zawróć",0,25,25,danger,v.hand,1)
	else:
		v._text("Siła  %d / %d"%[int(f.power),int(enemy.power)],-96,24,23,green if strong else danger,v.body,1)
		v._line(-4,1,-4,30,Color("#cfbba0"),1.5)
		var aim="Do "+v._m(enemy.h) if low else "Zniż o "+v._m(ceili(f.y-enemy.h))
		v._text(aim,89 if low else 80,24,23,green if low else danger,v.body,1)
		if !low:v._poly([159,4,166,4,166,12,172,12,162,24,152,12,159,12],danger)
	v._reset()
	# Wskazówka celuje w najbliższy punkt strefy trafienia, także po jej minięciu
	# i podczas lotu wysoko nad ziemią.
	var altitude = World.pilot_height(f.y) - World.pilot_height(clampf(f.y,0.0,enemy.h))
	var angle=atan2(altitude,v.screen_x(enemy.x)-v.origin)
	if dx==0.0 and low:angle=-PI*.5
	var pulse=1.0+.026*sin(v.clock*12)*smoothstep(.72,1.0,incoming)
	var close=1.0-smoothstep(65.0,138.0,pin.distance_to(v.actor))
	if v.attached:
		pin.y-=112.0*close
	else:
		pin.y+=15.0*close
	var size=lerpf(.73,.86,reveal)*pulse*(1.0-.24*close)
	v._move_canvas(pin.x,pin.y,0,size)
	v._dot(1,5,60,Color("#12243855"))
	v._dot(0,0,59,v.panel.PETROL,v.panel.INK,3.2)
	v._dot(0,0,56,Color("#946038"),v.panel.HONEY,2)
	v._dot(0,0,52,rim,v.panel.INK,2)
	v._dot(0,0,46,Color("#9fe4f2") if enemy.index>=7 else Color("#ffeb95"))
	v.draw_arc(Vector2.ZERO,57,3.54,4.46,18,Color("#fff6b8"),2.4,true)
	_portrait(v, enemy)
	v.draw_arc(Vector2.ZERO,46,0,TAU,65,v.DARK,1.65,true)
	if incoming>.002:
		v.draw_arc(Vector2.ZERO,55,-PI*.5,-PI*.5+TAU*incoming,70,Color("#ffcc51"),4.0,true)
	if remaining<1.0:
		# Wyrwa w pierścieniu oznacza siłę odebraną w poprzednich lotach.
		var hole=PI*(1.0-remaining)
		v.draw_arc(Vector2.ZERO,50,-PI*.5-hole,-PI*.5+hole,48,Color("#453b39"),6,true)
	v._poly([-50,27,-44,23,44,23,50,27,46,52,40,55,-40,55,-46,52],v.panel.INK,v.panel.HONEY,2.8)
	v._line(-43,27,42,27,Color("#7fa8c166"),2)
	v._text("%d m"%ceili(absf(dx)),0,47,26,v.WHITE,v.marker,1)
	if repeat:
		v._dot(-39,-42,17,green,v.panel.INK,3)
		v._line(-47,-42,-41,-36,v.WHITE,4)
		v._line(-41,-36,-30,-49,v.WHITE,4)
	v._move_canvas(pin.x,pin.y,angle,size)
	v._poly([52,-16,82,0,52,16,58,0],Color("#ff9627"),v.panel.INK,3.8)
	v._poly([56,-12,78,0,60,1],Color("#fff49d"))
	v._reset()

func _goal_card(v):
	var enemy = v.enemy
	var f = v.f
	var duel=f.get("duel",false)
	var has_enemy=not enemy.is_empty() and not duel
	var distance=(enemy.x if has_enemy else f.goal)-f.x
	var free=f.get("free_flight",false)
	var indefinite=duel or (!has_enemy and (f.act==2 or free))
	var number=enemy.index if has_enemy else -2
	if number!=card_id:
		card_id=number
		card_time=-1.0
		passed_time=-1.0
		target_side=0.0
	if not indefinite and f.over:return
	if has_enemy:
		# W każdym nowym locie pokazujemy po kolei także powracające
		# cele. Już na rampie widać kółko, pełną kartę dopiero po wybiciu.
		if f.ramp<1:
			warning_range=maxf(_warning_distance(v, enemy),absf(distance))
			_encounter(v, distance,0.0)
			return
		if card_time<0:
			var reach=_warning_distance(v, enemy)
			if target_side==0:
				warning_range=maxf(reach,absf(distance))
				target_side=signf(distance)
				passed_time=v.clock if distance<0 and f.vx>=0 else -1.0
			if distance<=reach:card_time=v.clock
		var reveal=0.0 if card_time<0 else smoothstep(0,.21,v.clock-card_time)
		# Do spotkania z celem trasy zostaje karta z następną krainą.
		if f.act==2 and reveal<1.0 and not f.over and not f.get("submerged",false) and not f.get("hunt",false):
			_goal_note(v,1.0-reveal,"Cel lotu","Biegun",f.goal-f.x)
		_encounter(v, distance,reveal)
		return
	if f.get("submerged",false):return
	if card_time<0:
		if not indefinite and distance>clampf(absf(f.vx)*v.dist_scale*5.0,110.0,350.0):return
		card_time=v.clock
	_goal_note(v,smoothstep(.0,.28,v.clock-card_time),"Cel lotu","Oaza",distance)

func _goal_note(v, reveal:float, heading:String, who:String, distance:float):
	var f = v.f
	var duel=f.get("duel",false)
	var free=f.get("free_flight",false)
	if free:
		heading="Lot po rekord"
		who="Rekord" if f.x<f.record else "Nowy rekord"
		distance=maxf(f.x,f.record)
	if f.act==2 and not duel:
		for i in World.SOUTH_STOPS.size():
			var stop=World.SOUTH_STOPS[i]
			if f.x>=stop and (free or stop!=f.goal):continue
			heading="Akt II   ·   Etap %d/%d"%[i+1,World.SOUTH_STOPS.size()]
			who=World.SOUTH_NAMES[i]
			distance=stop-f.x
			break
	v._move_canvas(640,48-115*(1-reveal),-.009)
	v._blit("goal_note",-202,-47,404,96)
	v._text("Pojedynek na dystans" if duel else heading,0,-13,29,v.panel.IVORY,v.hand,1)
	v._text("Jak najdalej!" if duel else who+"   ·   "+v._m(distance),0,24,24,v.panel.INK,v.body,1)
	v._reset()
