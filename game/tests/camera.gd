extends SceneTree

const Catalog = preload("res://progression/Catalog.gd")
const World = preload("res://world/World.gd")

const View=preload("res://view/FlightView.gd")
const Sim=preload("res://flight/FlightSession.gd")
var failures=0
var checks=0

func check(passed,why):
	checks+=1
	if not passed:
		failures+=1
		if failures<=5:push_error(why)

func profile(fps):
	var v=View.new()
	var dt=1.0/fps
	var base=420.0
	v.camera.follow_height(base,dt,true)
	# Po pół sekundy stałego wznoszenia i opadania porównujemy dokładne
	# położenie dla każdego odświeżania. Ponowne rysowanie ma być bez ruchu.
	var samples=[]
	for speed in [290.0,0.0,-290.0,0.0]:
		for i in range(fps >> 1):
			base+=dt*speed
			var rise=v.camera.follow_height(base,dt,false)
			check(rise==v.camera.follow_height(base,0.0,false),"Dryf w pauzie przy %d Hz"%fps)
			check(absf(rise-base)<105.0,"Ucieczka z kadru")
		samples.append(v.camera.follow_height(base,0.0,false)-base)
	check(samples[0]<-40.0 and samples[2]>40.0,"Brak czytelnej zmiany przy wejściu w nurkowanie")
	check(absf(samples[1])<10.0 and absf(samples[3])<10.0,"Kamera zbyt długo dogania postać")
	for h in [0.0,3.8,20.0,600.0,4200.0,25.0,0.0]:
		var y=v.camera.lift(World.elevation(h))
		var rise=v.camera.follow_height(y,dt,false)
		check(rise>=0 and absf(rise-y)<105.0,"Skrajne prędkości")
		check(v.camera.follow_height(y,dt,true)==y,"Przeniesiono zwłokę na kolejny lot")
	v.camera.rig(deg_to_rad(179),World.RAMP_TIME,dt,true)
	check(v.camera.deployment<.4,"Skrzydło powinno najpierw się rozwinąć")
	v.camera.rig(deg_to_rad(-179),World.RAMP_TIME+dt,dt,false)
	check(v.camera.wing_lag>0.0 and v.camera.wing_lag<deg_to_rad(2.0),"Skok na granicy ±180°")
	for i in fps:
		var angle=wrapf(deg_to_rad(-179)+TAU*i*dt,-PI,PI)
		v.camera.rig(angle,World.RAMP_TIME+dt*(i+2),dt,false)
		check(absf(v.camera.wing_lag)<.12 and v.camera.deployment<=1.09,"Nadmierne wychylenie skrzydła")
	check(is_equal_approx(v.camera.deployment,1.0),"Rozmiar skrzydła po starcie")
	v.free()
	return samples

func chase():
	var v=View.new()
	# Wariant dragon to wirnik, z takim sterowaniem nadal wznosi się po 303. kroku.
	var glider = Catalog.KIT[1].find_custom(func(part): return part.id == "ray")
	check(glider >= 0, "Brak szybowca do próby kamery")
	if glider < 0:
		v.free()
		return
	var run=Sim.new({"act":1,"gear":[8,glider,16,6],"levels":[6,2,3],"record":0,"cleared":0,"assist":false})
	v.f=run.f
	v.dist_scale=1.0
	var high=0.0
	var low=800.0
	for tick in 460:
		run.mouse_pitch=deg_to_rad(25.0 if tick<303 else -15.0)
		run.step(1./60,0,tick<295)
		var f=run.f
		var e=World.elevation(f.y)
		var rise=v.camera.follow_height(v.camera.lift(e),1./60,f.ramp<1)
		v.camera.pan(v,f.x,f.ramp,1./60,tick==0)
		if f.t<World.RAMP_TIME+.5:continue
		var y=v.camera.pilot_y(v.camera.FLOOR_Y+rise, f.y)
		high=maxf(high,y)
		low=minf(low,y)
		check(y>200 and y<555,"Postać poza bezpiecznym kadrem")
		if tick==295:check(v.camera.anchor_x<=420,"Za mało miejsca przed szybkim szybowcem")
	check(high-low>=110,"Nie widać łuku lotu")
	v.free()

func spray():
	var run=Sim.new({"act":1,"gear":[7,12,12,6],"levels":[5,0,3],"record":0,"cleared":4,"assist":false})
	var v=View.new()
	v.f=run.f
	v.dist_scale=1.0
	for tick in 366:
		if tick==129:run.f.x=2140.0
		run.mouse_pitch=deg_to_rad(-6.5)
		run.step(1./60)
		v.camera.pan(v,run.f.x,run.f.ramp,1./60,tick==0)
		if run.f.splash>0:
			check(absf(v.screen_x(run.f.splash_x)+v.travel-v.camera.CRUISE_X-run.f.splash_x*World.TRACK_PIXELS)<.001,"Rozbryzg przestał trzymać się tafli")
			check(run.f.splash_x<run.f.x,"Rozbryzg zabrał się z kurczakiem")
	check(run.skip_count==1 and run.f.y>1.0,"Brak odbicia od wody")
	v.free()

func _initialize():
	var reference=profile(60)
	for fps in [30,120,144]:
		var data=profile(fps)
		for j in data.size():check(absf(reference[j]-data[j])<.001,"Prowadzenie zależy od liczby klatek")
	chase()
	spray()
	print("Kamera i skrzydło • %d kontroli • %d błędów • 30/60/120/144 Hz"%[checks,failures])
	quit(1 if failures else 0)
