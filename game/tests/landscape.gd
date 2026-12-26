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
	view.free()
	if failures==0:print("PASS  •  położenie budynków, oba brzegi, nawrót i lód w Akcie II")
	quit(1 if failures else 0)
