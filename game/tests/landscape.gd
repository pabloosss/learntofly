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
			view.f.x=border+direction*i*.25*scale_dist
			map.locate(view)
			var wet=map.bounds(view)
			var here=wet.x<view.origin and view.origin<wet.y
			check(here==Data.over_water(act,view.f.x,view.f.goal,false),"Inny brzeg dla wody i fizyki")
			var x=map.project(border/scale_dist,.123)
			check(direction*(x-last)<0.0,"Tło odwróciło się w trakcie lotu")
			check(absf(map.meter(x,.123)*scale_dist-border)<.001,"Nieodwracalne rzutowanie")
			if direction==1:outward.append(x)
			else:check(absf(outward[400-i]-x)<.001,"Po nawrocie latarnia przesunęła się na trasie")
			last=x
	if act==2:
		view.f.foes=[{}]
		view.f.x=10.0
		map.locate(view)
		check(map.bounds(view)==Vector2.ZERO and not Data.over_water(2,10.0,5000000.0,true),"Woda na trasie polarnego bossa")


# Zbieramy położenia zamiast rysować w teście uruchamianym bez okna.
class Spy:
	extends "res://FlightView.gd"
	var mills=[]
	var buoys=[]
	var sprites=[]
	func _mill(x:float,_y:float,_s:float):
		mills.append(x)
	func _tree(_x:float,_y:float,_s:float,_shade:float):
		pass
	func _blit(key,x,y,w,h,_col=Color.WHITE):
		sprites.append([key,Rect2(x,y,w,h)])
	func _move_canvas(x,y,_rot=0,_sc=1.0):
		buoys.append(Vector2(x,y))
	func _poly(_p:Array,_col:Color,_outline:Color=CLEAR,_thick:float=1.6):
		pass
	func _dot(_x,_y,_r,_col,_edge=CLEAR,_width=1.6):
		pass
	func _line(_a,_b,_c,_d,_col=DARK,_w=2):
		pass
	func _box(_x,_y,_w,_h,_col,_edge=CLEAR,_thick=1.6):
		pass
	func _reset():
		pass

func _visibility():
	var view=Spy.new()
	var map=view.landscape
	view.dist_scale=1.0
	view.f={"act":1,"goal":Data.OASIS,"x":0.0,"foes":[]}
	# Wiatrak pozostaje na ekranie, kiedy stodoła odjechała za lewą krawędź.
	for origin in [422.0,782.0,1100.0]:
		view.origin=origin
		for px in [-124.0,4.0,178.0,1160.0,1390.0]:
			view.f.x=84.0+((origin-map.CENTER)-((px-map.CENTER)/.232))/map.DENSITY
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
		_coast(view,2,scale_dist,5000000.0*Data.ICE_START)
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
	view.free()
	if failures==0:print("PASS  •  ciągłość krain, wiatraki, boje, brzegi, nawrót i lód w Akcie II")
	quit(1 if failures else 0)
