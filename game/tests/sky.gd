extends SceneTree

const Data=preload("res://Data.gd")
const View=preload("res://FlightView.gd")
const Sim=preload("res://Sim.gd")
var failures=0

func check(ok,why):
	if not ok:
		push_error(why)
		failures+=1

func _initialize():
	_run.call_deferred()

func _run():
	var view=View.new()
	root.add_child(view)
	view.size=Vector2(1280,800)
	var sim=Sim.new({"act":1,"gear":[1,2,1,0],"levels":[1,2,0],"record":386,"cleared":7})
	var f=sim.f
	view.f=f
	f.ramp=1.0
	f.t=10.0
	f.x=18.0
	f.vx=30.0
	f.vy=20.0
	f.speed=Vector2(f.vx,f.vy).length()
	var layers={5:"Łąki",31:"W chmurach",128:"Nad chmurami",600:"Wysokie chmury",
		1600:"Stratosfera",2800:"Pod gwiazdami",3600:"Krawędź kosmosu",
		3999.9:"Krawędź kosmosu",4000:"Kosmos",8100:"Kosmos"}
	var heights=layers.keys()
	var entered=-10.0
	for direction in [1,-1]:
		f.vx=30.0*direction
		f.vy=20.0*direction
		for h in heights:
			f.y=h
			f.t+=1.0/60
			f.x+=f.vx/60
			view.queue_redraw()
			await process_frame
			check(view.zone==layers[h],"Strefa przy %s m • %s" % [h,view.zone])
			check(view.actor.is_finite() and is_finite(view.rise),"Nieprawidłowa kamera")
			if entered<0 and h>=Data.SPACE_HEIGHT:entered=f.t
			check(is_equal_approx(view.sky.entered,entered),"Przedwczesny lub powtórzony napis Kosmos")
		heights.reverse()
	check(view.sky.trail.size()>=3,"Zawracanie przerwało ślad lotu")
	# Nowy start nie może dziedziczyć smug ani komunikatu z poprzedniej próby.
	f.ramp=.2
	f.t=.2
	view.queue_redraw()
	await process_frame
	check(view.sky.trail.is_empty() and not view.sky.was_in_space and view.sky.entered<0,"Ślad lub komunikat z poprzedniego lotu")
	view.queue_free()
	await process_frame
	if failures==0:print("PASS  •  strefy nieba do 8100 m i z powrotem, próg kosmosu, nawrót, nowy lot")
	quit(1 if failures else 0)
