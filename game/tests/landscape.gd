extends SceneTree

const Data=preload("res://Data.gd")
const View=preload("res://FlightView.gd")
var failures=0

func check(ok,why):
	if not ok:
		push_error(why)
		failures+=1

func _coast(view,act,scale_dist,border):
	var map=view.landscape
	view.dist_scale=scale_dist
	view.scale_x=25
	view.origin=468.0
	view.f={"act":act,"x":0.0,"goal":6000 if act==1 else 5000000,"foes":[]}
	var outward=[]
	for direction in [1,-1]:
		var last=INF if direction==1 else -INF
		for i in range(-400,401):
			view.f.x=Data.map_m(border+direction*i*.25,scale_dist)
			map.locate(view)
			var wet=map.bounds(view)
			var here=wet.x<view.origin and view.origin<wet.y
			check(here==Data.over_water(act,view.f.x,view.f.goal,false,scale_dist),"Inny brzeg dla wody i fizyki")
			var x=map.project(border,.123)
			check(direction*(x-last)<0.0,"Tło odwróciło się w trakcie lotu")
			check(absf(map.meter(x,.123)-border)<.001,"Nieodwracalne rzutowanie")
			if direction==1:outward.append(x)
			else:check(absf(outward[400-i]-x)<.001,"Po nawrocie latarnia przesunęła się na trasie")
			last=x
	if act==2:
		view.f.foes=[{}]
		for m in [10.0,border-1,border,border+1]:
			view.f.x=Data.map_m(m,scale_dist)
			map.locate(view)
			var wet=map.bounds(view)
			var here=wet.x<view.origin and view.origin<wet.y
			check(here==Data.over_water(2,view.f.x,view.f.goal,true,scale_dist),"Mors zmienił położenie brzegu na %d m"%m)
			if m==10.0:check(wet.x==wet.y,"Rampa w Akcie II stoi w wodzie")

func _crossing(view):
	var map=view.landscape
	view.origin=468.0
	view.scale_x=map.DENSITY
	view.f={"act":2,"x":0.0,"y":9.0,"angle":0.0,"foes":[{}],"goal":Data.POLAR_GOAL}
	for rate in [1.0,1.7,100.0,1201.0]:
		view.dist_scale=rate
		for sample in [[12,"Łąki"],[1050,"Lasy"],[2150,"Morze"],[4200,"Klify"],[5400,"Pustynia"],
				[6000,"Oaza"],[6240,"Plaża"],[6350,"Ocean Południowy"],[6800,"Kra lodowa"],[7250,"Antarktyda"]]:
			view.f.x=Data.map_m(sample[0],rate)
			view._update_zone()
			check(view.zone==sample[1],"Zła kraina w Akcie II przy %d m"%sample[0])
		for mark in [(Data.SEA_END+Data.SOUTH_SEA)*.5,Data.OASIS,Data.SOUTH_SEA,Data.ICE_SHORE]:
			view.sky.clear_trail()
			for i in range(-4,5):
				var m=mark+i*.5
				view.f.x=Data.map_m(m,rate)
				view.clock+=.016
				map.locate(view)
				view.sky._trail(view,0.0,.2)
				check(absf(view.sky.trail[-1].x-m)<.001,"Skok smugi przy %d m"%mark)
				check(absf(map.position_m-m)<.001,"Skok terenu przy %d m"%mark)
				var dx=view._target_x(Data.map_m(mark,rate))-view.origin
				check(absf(dx+i*.5*view.scale_x)<.001,"Skok punktu na ziemi przy %d m"%mark)
				for layer in 7:
					var a=map._tone(m-.05,layer)
					var b=map._tone(m+.05,layer)
					check(maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))<.002,"Skok koloru przy %d m"%mark)
		# Te same wzgórza i światło w obu aktach aż po oazę.
		for m in [10,1050,2150,3800,4200,5100,5820,6000]:
			view.f.x=m
			view.f.act=1
			map.locate(view)
			var tone=map._tone(m,4)
			var crest=map._profile(m,.053,48,310,134,4)
			view.f.act=2
			map.locate(view)
			check(tone==map._tone(m,4) and is_equal_approx(crest,map._profile(m,.053,48,310,134,4)),"Akt II zmienił krajobraz przy %d m"%m)

# Zbieramy położenia zamiast rysować w teście uruchamianym bez okna.
class Spy:
	extends "res://FlightView.gd"
	var mills=[]
	var buoys=[]
	var sprites=[]
	var flags={}
	var canvas=Transform2D.IDENTITY
	func _flag(x:float,s:String,_col:Color):
		flags[s]=x
	func _oasis_sign(x:float):
		flags[_m(DATA.OASIS)]=x
	func _mill(x:float,y:float,s:float):
		mills.append(x)
		super._mill(x,y,s)
	func _tree(_x:float,_y:float,_s:float,_shade:float):
		pass
	func _blit(key,x,y,w,h,_col=Color.WHITE):
		sprites.append([key,canvas*Rect2(x,y,w,h)])
	func _move_canvas(x,y,_rot=0,_sc=1.0):
		buoys.append(Vector2(x,y))
		canvas=Transform2D(_rot,Vector2(_sc,_sc),0,Vector2(x,y))
	func _poly(_p:Array,_col:Color,_outline:Color=CLEAR,_thick:float=1.6):
		pass
	func _dot(_x,_y,_r,_col,_edge=CLEAR,_width=1.6):
		pass
	func _line(_a,_b,_c,_d,_col=DARK,_w=2):
		pass
	func _box(_x,_y,_w,_h,_col,_edge=CLEAR,_thick=1.6):
		pass
	func _reset():
		canvas=Transform2D.IDENTITY

func _visibility():
	var view=Spy.new()
	var map=view.landscape
	view.dist_scale=1.0
	view.f={"act":1,"goal":Data.OASIS,"x":0.0,"foes":[]}
	# Wiatrak pozostaje na ekranie, kiedy stodoła odjechała za lewą krawędź.
	for origin in [422.0,782.0,1100.0]:
		view.origin=origin
		for px in [-124.0,4.0,178.0,1160.0,1390.0]:
			view.f.x=84.0+((origin-map.CENTER)-((px-map.CENTER)/map.FARM))/map.DENSITY
			map.locate(view)
			view.mills.clear()
			map._fields(view)
			check(view.mills.any(func(x):return absf(x-px)<.01),"Zniknął wiatrak przy x = %d"%px)
	view.origin=450.0
	view.f.x=2250.0
	# Boja w środkowym planie pozostaje widoczna po zejściu ziemi poza kadr.
	for h in [0,227,233,320,460,380,199]:
		view.rise=h
		view.ground=671+h
		map.locate(view)
		view.buoys.clear()
		map._fields(view)
		check(view.buoys.any(func(p):return absf(p.x-map.project(2250,.504))<.01),"Boja zniknęła jeszcze w kadrze")
	# Pozycja każdej ilustracji wynika z tego samego metra trasy także po nawrocie.
	for m in [840,1260,1770,3780,4010,4600,5180,5830,6000]:
		var expected=[]
		for shift in [0,800,-256,0]:
			view.f.x=float(m+shift)
			view.rise=44.0 if shift==0 else 1780.0
			map.locate(view)
			view.sprites.clear()
			map._peaks(view)
			map._headlands(view)
			map._groves(view)
			map._dunes(view)
			if shift!=0:continue
			if expected.is_empty():
				expected=view.sprites.duplicate()
				check(not expected.is_empty(),"Brak krajobrazu w %d m"%m)
			else:check(view.sprites==expected,"Zmiana kształtu lub położenia obiektu w %d m"%m)
	# Wybór morsa nie może wymazać gospodarstw, klifów ani oazy.
	view.f.act=2
	view.f.goal=Data.POLAR_GOAL
	view.rise=44
	view.origin=500.0
	for rate in [1.0,1000.0]:
		view.dist_scale=rate
		view.f.foes=[{}] if rate==1 else []
		for part in [[12,"barn",map._fields],[2077,"lighthouse",map._harbour],
				[4190,"arch",map._headlands],[5010,"pyramid",map._headlands],
				[6035,"palace",map._dunes],[6240,"spring",map._groves],
				[6760,"ice",map._headlands],[7221,"station",map._outposts]]:
			view.f.x=Data.map_m(part[0],rate)
			map.locate(view)
			view.sprites.clear()
			part[2].call(view)
			check(view.sprites.any(func(sprite):return sprite[0]==part[1] and absf(sprite[1].get_center().x-view.origin)<160),"Brak %s przy %d m w Akcie II"%[part[1],part[0]])
	# Flaga oazy nie może zniknąć, kiedy licznik na ekranie już przyspieszył.
	view.dist_scale=1000.0
	view.f.merge({"record":0,"impact":0,"crash":0,"next":0,"scale_dist":view.dist_scale},true)
	for m in [5999.0,6000.0,6001.0,6094.0]:
		view.f.x=Data.map_m(m,view.dist_scale)
		view.flags.clear()
		view._course()
		var mark=6000.0 if m<6090 else 100000.0
		var text=view._m(mark)
		check(view.flags.has(text) and absf(view.flags[text]-view._target_x(mark))<.001,"Brak flagi przy %s"%text)
	view.free()

func _climb():
	var view=Spy.new()
	var map=view.landscape
	view.origin=500.0
	view.dist_scale=1.0
	view.f={"act":1,"goal":Data.OASIS,"x":0.0,"foes":[]}
	# Ten sam kadr podczas wznoszenia i nurkowania, z pułapem
	# w metrach przeliczonym dokładnie tak jak w trakcie rozgrywki.
	var frames=[]
	for h in range(901):
		view.rise=view._lift_camera(view._elevation(h))
		map.locate(view)
		if h>0:
			var dy=map.horizon-frames[h-1]
			check(dy>0 and dy<3.0,"Skok horyzontu na %d m"%h)
		frames.append(map.horizon)
	for h in range(900,-1,-1):
		view.rise=view._lift_camera(view._elevation(h))
		map.locate(view)
		check(map.horizon==frames[h],"Horyzont przesunięty po nawrocie na %d m"%h)
	# Punkt trasy, ilustracja, minimalny pułap widoczności i plan.
	for sample in [
		[494,"poplar",33,map._verge],[1068,"pines",38,map._verge],
		[5032,"cactus",25,map._verge],
		[504,"barn",120,map._fields],[558,"mill",165,map._fields],
		[643,"cottage",240,map._valley],[1055,"summit",450,map._peaks],
		[1972,"cottage",120,map._fields],[2077,"lighthouse",410,map._harbour],
		[4190,"arch",410,map._headlands],[5010,"pyramid",240,map._headlands],
		[6035,"palace",180,map._dunes],[7221,"station",150,map._outposts]
	]:
		var south=sample[1]=="station"
		view.dist_scale=1000.0 if south else 1.0
		view.f.act=2 if south else 1
		view.f.goal=5000000 if south else Data.OASIS
		view.f.x=Data.map_m(sample[0],view.dist_scale)
		var last=Rect2()
		var last_lift=0.0
		for h in range(901):
			view.rise=view._lift_camera(view._elevation(h))
			view.ground=view.FLOOR_Y+view.rise
			map.locate(view)
			view.sprites.clear()
			view.buoys.clear()
			sample[3].call(view)
			var current=Rect2()
			for sprite in view.sprites:
				if sprite[0]!=sample[1]:continue
				var rect=sprite[1]
				if absf(rect.get_center().x-view.origin)<160:current=rect
			if not current.has_area() or current.position.y>=800:
				check(h>sample[2],"Za wcześnie zniknął %s na %d m"%[sample[1],h])
				check(last.position.y>793,"Ucięcie %s na %d m"%[sample[1],h])
				break
			if last.has_area():
				var dy=current.position.y-last.position.y
				var step=map.lift-last_lift
				check(current.position.x==last.position.x and current.size.is_equal_approx(last.size) and dy>0 and dy<step*.7,"Skok %s na %d m"%[sample[1],h])
			last=current
			last_lift=map.lift
	view.free()

func _transitions(view):
	var map=view.landscape
	view.f={"act":1,"x":0.0,"foes":[]}
	view.dist_scale=1.0
	map.locate(view)
	for m in [355,486,610,750,888,1040,1430,1638,1750,Data.SEA_START,3740,Data.SEA_END,3990,4280,4644,4760,5730,5868,5970]:
		for layer in 7:
			var a=map._tone(m-.05,layer)
			var b=map._tone(m+.05,layer)
			check(maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))<.002,"Nagła zmiana barwy przy %d m"%m)
		var shape=map._profile(m,.053,38,310,134,4)
		for height in [0,25,180,745,1200,0]:
			view.f.x=m+height*.1
			view.rise=height
			view.origin=500+height*.35
			map.locate(view)
			check(is_equal_approx(map._profile(m,.053,38,310,134,4),shape),"Kamera zmieniła sylwetkę wzgórza")
			for rate in [.053,.099,.201,.375,.556]:
				var span=map.STEP/(map.DENSITY*rate)
				var first=floori(map.meter(0,rate)/span)-1
				check(map.project(first*span,rate)<0 and map.project((first+map.SAMPLES-1)*span,rate)>1280,"Odsłonięty brzeg siatki")

func _initialize():
	var view=View.new()
	for edge in [Data.SEA_START,Data.SEA_END]:_coast(view,1,1.0,edge)
	for scale_dist in [1.0,1.7,100.0,1201.0]:
		for edge in [Data.SEA_START,Data.SEA_END,Data.SOUTH_SEA,Data.ICE_SHORE]:
			_coast(view,2,scale_dist,edge)
	_crossing(view)
	# Pozycja domu zależy od miejsca i ramy kamery, a nie od historii zoomu.
	view.f={"act":1,"goal":Data.OASIS,"x":1900.0,"foes":[]}
	view.dist_scale=1.0
	view.landscape.locate(view)
	var house=view.landscape.project(1934,.123)
	for speed in [12.0,86.0,48.0]:
		view.camera_speed=speed
		view.scale_x=28.0-4*speed/100
		view.landscape.locate(view)
		check(view.landscape.project(1934,.123)==house,"Zmiana prędkości przesunęła dom")
	_transitions(view)
	_visibility()
	_climb()
	view.free()
	if failures==0:print("PASS  •  ciągłość krain, wznoszenie i nurkowanie, wiatraki, boje, brzegi, nawrót i lód w Akcie II")
	quit(1 if failures else 0)
