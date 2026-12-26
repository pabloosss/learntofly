extends SceneTree

# Kierunek i tempo przewijania, wspólne współrzędne oraz klatki pomiędzy
# krokami fizyki. Nie potrzeba renderera ani pliku zapisu.
const View=preload("res://FlightView.gd")
const Sim=preload("res://Sim.gd")
const Data=preload("res://Data.gd")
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
		v.ramp_length=v.RAMP_LENGTH+82.0*rank
		v._pan(0.0,0.0,0.0,true)
		var prev=0.0
		for i in roundi(Data.RAMP_TIME/DT):
			var vx=run.f.vx
			var px=v.travel
			run.step(DT)
			var cam=v._pan(0.0,run.f.ramp,DT,false)
			var delta=v.travel-px
			check(absf(delta-.5*(vx+run.f.vx)*DT*v.scale_x)<.00001,"Tempo zjazdu nie odpowiada prędkości")
			check(delta>prev and cam.y>=0.0 and cam.y<=1.0,"Tło zwalnia na rozbiegu")
			prev=delta
		check(absf(v.travel)<.00001 and absf(v.ramp_lip-v.CRUISE_X)<.00001,"Próg w chwili wybicia")
		run.step(DT)
		v._pan(run.f.x,1.0,DT,false)
		check(absf(v.travel-run.f.x*v.scale_x)<.00001,"Skok kadru po oderwaniu")
		v.free()

func turn(fps,scale_factor):
	var v=View.new()
	var state=flight().f
	v.f=state
	v.dist_scale=scale_factor
	state.x=158.0*scale_factor
	v._pan(158.0,1.0,0.0,true)
	var map=v.landscape
	var dt=1.0/fps
	for i in 6*fps:
		var t=float(i)*dt
		state.vx=40.0-40.0*t if t<2.0 else (0.0 if t<3.0 else minf(35.0,(t-3.0)*25.0))
		var old=v.travel
		var distance=state.vx*dt
		state.x+=distance*scale_factor
		v._pan(state.x/scale_factor,1.0,dt,false)
		var shift=v.travel-old
		if distance==0:
			check(shift==0.0,"Obraz płynie przy zerowej prędkości poziomej")
		else:
			var ratio=shift/(distance*v.scale_x)
			check(ratio>=.81999 and ratio<=1.18001,"Zły kierunek lub zbyt szybki ruch przy nawrocie")
		map.locate(v)
		check(absf(map.project(165.0,1.0)-v._target_x(165.0*scale_factor))<.00001,"Cel odrywa się od terenu")
		for rate in [map.FARM,map.GROVE,map.VERGE]:
			var x=map.project(165.0,rate)
			check(absf(x-(map.CENTER+(165.0*v.scale_x-v.travel)*rate))<.00001,"Inna pozycja kamery w warstwie tła")
			check(absf(map.meter(x,rate)-165.0)<.00001,"Punkt nie wraca na swoje miejsce")
	check(v.anchor_x<v.CRUISE_X+1.0,"Kamera po powrocie do lotu w prawo")
	v.free()

func between_steps():
	var v=View.new()
	var f=flight().f
	f.angle=deg_to_rad(179)
	v.record_step(f)
	f.x=2.0
	f.angle=deg_to_rad(-179)
	v.record_step(f)
	var mid=v._sample_motion(.5)
	check(mid.x==1.0 and absf(absf(mid.angle)-PI)<.00001,"Obrót przez ±180°")
	check(f.x==2.0 and f.angle==deg_to_rad(-179),"Widok zmienił symulację")
	f.x=3.0
	f.submerged=true
	v.record_step(f)
	check(v._sample_motion(.15).x==3.0,"Interpolacja przez granicę wody")
	f.x=4.0
	v.record_step(f)
	v.freeze_motion()
	check(v._sample_motion(.5).x==4.0 and v.earlier.is_empty(),"Przesunięcie podczas pauzy")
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
		for scale_factor in [1.0,1000.0]:turn(fps,scale_factor)
	between_steps()
	print("Ruch tła • %d kontroli • %d błędów • 11 ramp • 30/60/120/144 Hz • dwa kierunki i postój" % [checks,failures])
	quit(1 if failures else 0)
