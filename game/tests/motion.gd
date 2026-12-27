extends SceneTree

const World = preload("res://world/World.gd")

# Kierunek i tempo przewijania, wspólne współrzędne oraz klatki pomiędzy
# krokami fizyki. Nie potrzeba renderera ani pliku zapisu.
const View=preload("res://view/FlightView.gd")
const Sim=preload("res://flight/FlightSession.gd")
const DT=1.0/60.0
var failures=0
var checks=0

func check(passed,why):
	checks+=1
	if not passed:
		failures+=1
		if failures<=5:push_error(why)

func flight(rank=0):
	return Sim.new({"act":1,"gear":[0,0,0,0],"levels":[rank,rank,0],"record":0,"cleared":0})

func ramp():
	for rank in range(11):
		var run=flight(rank)
		var v=View.new()
		v.f=run.f
		v.dist_scale=1.0
		v.camera.ramp_length=v.camera.RAMP_LENGTH+v.camera.RAMP_LENGTH_STEP*rank
		v.camera.pan(v,0.0,0.0,0.0,true)
		var prev=0.0
		for i in roundi(World.RAMP_TIME/DT):
			var vx=run.f.vx
			var px=v.travel
			run.step(DT)
			var cam=v.camera.pan(v,0.0,run.f.ramp,DT,false)
			var delta=v.travel-px
			check(absf(delta-.5*(vx+run.f.vx)*DT*World.TRACK_PIXELS)<.00001,"Tempo zjazdu nie odpowiada prędkości")
			check(delta>prev and cam.y>=0.0 and cam.y<=1.0,"Tło zwalnia na rozbiegu")
			prev=delta
		check(absf(v.travel)<.00001 and absf(v.camera.ramp_lip-v.camera.CRUISE_X)<.00001,"Próg w chwili wybicia")
		run.step(DT)
		v.camera.pan(v,run.f.x,1.0,DT,false)
		check(absf(v.travel-run.f.x*World.TRACK_PIXELS)<.00001,"Skok kadru po oderwaniu")
		v.free()

func turn(fps,scale_factor,mark):
	var v=View.new()
	var state=flight().f
	v.f=state
	v.dist_scale=scale_factor
	state.act=2 if scale_factor>1.0 else 1
	state.scale_dist=scale_factor
	var m=mark-7.0
	state.x=World.map_m(m,scale_factor)
	v.camera.pan(v,m,1.0,0.0,true)
	var map=v.landscape
	var dt=1.0/fps
	for i in 6*fps:
		var t=float(i)*dt
		state.vx=40.0-40.0*t if t<2.0 else (0.0 if t<3.0 else minf(35.0,(t-3.0)*25.0))
		var old=v.travel
		var distance=state.vx*dt
		m+=distance
		state.x=World.map_m(m,scale_factor)
		v.camera.pan(v,World.track_m(state.x,scale_factor),1.0,dt,false)
		var shift=v.travel-old
		if distance==0:
			check(shift==0.0,"Obraz płynie przy zerowej prędkości poziomej")
		else:
			var ratio=shift/(distance*World.TRACK_PIXELS)
			check(ratio>=.81999 and ratio<=1.18001,"Zły kierunek lub zbyt szybki ruch przy nawrocie")
		map.locate(v)
		check(absf(map.project(mark,1.0)-v._target_x(World.map_m(mark,scale_factor)))<.00001,"Cel odrywa się od terenu")
		for rate in [map.FARM,map.GROVE,map.VERGE]:
			var x=map.project(mark,rate)
			check(absf(x-(map.CENTER+(mark*World.TRACK_PIXELS-v.travel)*rate))<.00001,"Inna pozycja kamery w warstwie tła")
			check(absf(map.meter(x,rate)-mark)<.00001,"Punkt nie wraca na swoje miejsce")
	check(v.camera.anchor_x<v.camera.CRUISE_X+1.0,"Kamera po powrocie do lotu w prawo")
	v.free()

func between_steps():
	var v=View.new()
	var f=flight().f
	f.angle=deg_to_rad(179)
	v.record_step(f)
	f.x=2.0
	f.angle=deg_to_rad(-179)
	v.record_step(f)
	var mid=v.frames.sample_at(.5)
	check(mid.x==1.0 and absf(absf(mid.angle)-PI)<.00001,"Obrót przez ±180°")
	check(f.x==2.0 and f.angle==deg_to_rad(-179),"Widok zmienił symulację")
	f.x=3.0
	f.submerged=true
	v.record_step(f)
	check(v.frames.sample_at(.15).x==3.0,"Interpolacja przez granicę wody")
	f.x=4.0
	v.record_step(f)
	v.freeze_motion()
	check(v.frames.sample_at(.5).x==4.0 and v.frames.earlier.is_empty(),"Przesunięcie podczas pauzy")
	f.scale_dist=1000.0
	for direction in [1,-1]:
		f.x=World.map_m(World.OASIS-direction, f.scale_dist)
		v.record_step(f)
		f.x=World.map_m(World.OASIS+direction, f.scale_dist)
		v.record_step(f)
		for fraction in [.25,.5,.75]:
			var sample=v.frames.sample_at(fraction)
			var m=World.track_m(sample.x,f.scale_dist)
			check(absf(m-World.OASIS-(2*fraction-1)*direction)<.00001,"Nieciągła interpolacja w oazie")
	var widths={}
	for i in range(-5,25):
		var span=v.landscape._post(v,i+1)-v.landscape._post(v,i)
		check(span>2.6 and span<6.0,"Przęsła zachodzą na siebie")
		widths[roundi(span*10)]=true
	check(widths.size()>8,"Zbyt regularny płot")
	v.free()

func _initialize():
	ramp()
	for fps in [30,60,120,144]:
		turn(fps,1.0,165.0)
		# W obie strony przez miejsce, w którym zmienia się licznik kilometrów.
		for mark in [165.0,World.OASIS,World.SOUTH_SEA,World.ICE_SHORE]:
			turn(fps,1000.0,mark)
	between_steps()
	print("Ruch tła • %d kontroli • %d błędów • 11 ramp • 30/60/120/144 Hz • dwa kierunki i postój" % [checks,failures])
	quit(1 if failures else 0)
