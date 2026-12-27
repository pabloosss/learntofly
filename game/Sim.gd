extends RefCounted

# Wszystkie odległości w metrach, czas w sekundach, prędkości wewnętrzne w m/s.
const DATA = preload("res://Data.gd")
const LEVEL_RATE = deg_to_rad(300.0)
const BASE = {"speed":1.0, "power":1.0, "lift":1.0, "fuel":1.0, "pay":1.0, "shade":"#ffffff"}
var f: Dictionary
var car
var wing
var engine
var loadout
var buffs
var auto_aim = true
# Wektor szybowania i pionowy składnik grawitacji działają niezależnie.
# f.vx i f.vy zawsze opisują rzeczywisty ruch, również przy locie wstecz.
var air_y = 0.0
var fall = 0.0
var sink = 0.0
var rotor = false
var stall_speed = 0.0
var full_lift = 0.0
var control = 0.0
var spin_speed = 0.0
var paper = false
var leveling = false
var guidance = 0.0
var impulse = 0.0
var skip_count = 0
var mouse_pitch = null
var roll_arc = 0.0
var inverted_time = 0.0
var max_inverted = 0.0
var dive = 0.0
var max_dive = 0.0
var depth = 0.0
var submerged = false
var backwards = 0.0
var near_ground = 0.0
var boosted = false
var skid_time = 0.0
var water_time = 0.0
var combo_run = false
var chipped = 0
var wing_grade = 0.0
var drag = 0.0
var rotor_duration = 0.0
var launch = 0.0
var length = 0.0
var vertical = 0.0
var max_speed = 0.0
var volume = 0.0
var cooldown = 0.0
var fireworks_lit = false
var thrust_was_held = false
var kicked = false
var spent = false
var sprung = false
var sliding = false
var coast = 0.0
var target_idx = 0
var revisit_limit = 0
var repeat_hits = 0
var report = ""
var altitude = 0.0
var peak = 0.0
var prizes = [0,0,0]
var finish = false
var defeated = false
var hits = 0
var last_force = 0
var aid_delay = 0.0
var time_air = 0.0

func _init(state, effects=BASE, active={}, duel=false, series=false):
	car = DATA.KIT[0][state.gear[0]]
	wing = DATA.KIT[1][state.gear[1]]
	engine = DATA.KIT[2][state.gear[2]]
	loadout = DATA.KIT[3][state.gear[3]]
	buffs = effects
	auto_aim = state.get("assist",true)
	combo_run = series and not duel
	var act = 1 if combo_run else state.act
	var goals = [] if duel else (DATA.FOES.duplicate(true) if act == 1 else ([] if active.is_empty() else [active]))
	target_idx = state.cleared if act == 1 and not duel and not combo_run else 0
	if not combo_run and act==1 and target_idx<goals.size():
		var foe = goals[target_idx]
		foe.full_power = foe.power
		foe.power = maxi(1,foe.power-state.get("damage",0))
	var rate = 1.0 if act == 1 or duel or not active.is_empty() else 1.0 + state.voyages * 0.1
	var height = 9.0 + 5.5 * state.levels[1]
	var mass_time = 1.0 - loadout.loss / 100.0
	launch = (56.0 + state.levels[0]*7 + car.launch) * buffs.speed / 3.6
	length = (7.8 + 1.24 * wing.glide + 0.95 * state.levels[1]) * buffs.lift * mass_time
	if loadout.id == "parasol":
		length *= 1.15
	# Szybsze skrzydła sprawniej utrzymują nośność. Opór narasta płynnie
	# w czerwonym zakresie. Parametry dla świata w metrach, krok w sekundach.
	rotor = wing.art == "fan"
	wing_grade = clampf(wing.glide/55.0,0.0,1.0)
	var incline = deg_to_rad(buffs.get("ramp",0.0))
	var base_rise = 3.18 + 0.052 * wing.glide + 0.06 * state.levels[1]
	vertical = base_rise + launch*sin(incline)
	launch *= cos(incline)
	max_speed = wing.cap * buffs.speed / 3.6
	stall_speed = 5.3 + wing_grade*7.0
	full_lift = 14.0 + wing_grade*15.0
	# 10% różnicy między nosem a wektorem szybowania na klatkę
	# przy 33 Hz to stała -33*ln(0,9) ≈ 3,48 na sekundę.
	paper = wing.id == "napkin"
	# Na papierze działa mały zakres steru. Skracamy czas odpowiedzi
	# w tym zakresie, bez przyspieszania samego obrotu kurczaka.
	control = 5.85 if paper else -33.0*log(0.9)
	if wing.art != "kite":control += 11.5*sqrt(wing_grade)
	# Liczba stopni obrotu na sekundę przy prędkości znamionowej.
	spin_speed = 66.0*(0.7 if paper else (1.2 if wing.art=="kite" else 1.65))
	if rotor:control = 2.65 + wing_grade*1.3
	rotor_duration = length*0.72*buffs.fuel
	var decay = 0.58
	var integral = (1.0-exp(-length*decay))/decay
	sink = (height+base_rise*integral)/maxf(0.1,length-integral)*(1.0-0.26*pow(wing_grade,1.3))
	drag = (0.00455 + 0.031/(1.0 + 0.75*wing.glide))*buffs.get("drag",1.0)
	volume = engine.capacity * (1.0 + state.levels[2]*0.15) * buffs.fuel
	if loadout.id == "can":
		volume *= 1.35
	if engine.mode == 3:
		volume = roundf(volume)
	f = {"t":0.0, "ramp":0.0, "x":0.0, "y":height, "vx":0.0, "vy":0.0, "angle":0.0,
		"run_level":state.levels[0],"ramp_duration":DATA.RAMP_TIME,
		"run_speed":launch,"takeoff_slope":vertical/maxf(0.1,launch),
		"start_h":height, "boost":false, "fuel":1.0 if volume>0 else 0.0,
		"gear":[car.art, wing.art, engine.art, loadout.art], "record":state.record if act==1 else state.polar,
		"act":act, "impact":0.0, "over":false, "contact":{}, "oasis_at":-10.0, "arrival":false, "crash":0.0, "foes":goals, "next":target_idx,
		"goal":DATA.OASIS if act==1 else DATA.POLAR_GOAL, "power":0, "shade":buffs.shade, "scale_dist":rate,
		"steering":false, "splash":0.0, "trim":0.0, "stall":false, "soft":false, "guided":false, "companions":[], "duel":duel, "active_car":car.kick>0, "mode":engine.mode, "assist":auto_aim,
		"spins":0, "spin_flash":0.0, "speed":0.0, "cap":max_speed, "series":combo_run, "submerged":false,
		"hud_level":buffs.get("hud",0), "drag_pct":0.0, "rotor_fuel":1.0 if rotor else 0.0,
		"ids":[car.id,wing.id,engine.id,loadout.id],"max_charges":int(volume),"charges":int(volume) if engine.mode==3 else 0}
	# Powracający przeciwnicy nie są bieżącym celem zapisu.
	revisit_limit = 0 if duel or combo_run else (target_idx if act==1 else DATA.FOES.size())
	_revisit(0)
	if duel:
		f.goal = 99999999
		f.record = 0.0

static func force_at(kmh,weight,mod,bonus):
	return floori(kmh * weight * mod + bonus + 0.000001)

static func retention(ratio):
	if ratio >= 2.0: return 1.0
	if ratio >= 1.5: return 0.85
	if ratio >= 1.25: return 0.65
	return 0.40

func impact_power():
	return force_at(f.speed*3.6,loadout.mass,buffs.power,0 if spent else loadout.flat)

func _end():
	f.over = true
	f.boost = false
	f.fuel = clampf(f.fuel,0.0,1.0)

func _revisit(i):
	f.revisit = {}
	if i < revisit_limit:
		f.revisit = DATA.FOES[i].duplicate()
		f.revisit.returning = true

func _hit(enemy,side=1.0,contact_y=null):
	last_force = f.power
	if contact_y==null:contact_y=f.y
	var broken=enemy.get("returning",false) or f.power>=enemy.power
	# Zdarzenie żyje też po zatrzymaniu fizyki. Zachowujemy trafiony cel,
	# nawet gdy licznik wskazuje już kolejnego przeciwnika.
	f.contact={"foe":enemy,"at":f.t,"side":side,"y":contact_y,"angle":f.angle,
		"power":last_force,"broken":broken}
	if enemy.get("returning",false):
		# Tylko efekt i dźwięk. Bez drugiej nagrody i bez utraty pędu.
		hits += 1
		repeat_hits += 1
		f.impact = .5
		_revisit(enemy.index+1)
		return
	if not broken or enemy.index==7:
		f.x=float(enemy.x)
		f.y=contact_y
	if not broken:
		f.soft = false
		if f.act==1 and not combo_run:
			chipped = f.power
			report = "%s traci %d pkt. Do rozbicia zostało %d. Uszkodzenia zostają na kolejny lot!" % [enemy.name,f.power,enemy.power-f.power]
		else:
			report = "%s • siła %d / %d. Brakuje %d. Dodaj balast!" % [enemy.name,f.power,enemy.power,enemy.power-f.power]
		_end()
		return
	hits += 1
	defeated = enemy.index == 7
	if combo_run:
		report = "Seria trafień ×%d! Ostatni cel to %s." % [hits,enemy.name]
	else:
		report = "%s pokonany! Siła %d / %d. Premia %d $." % [enemy.name,f.power,enemy.power,enemy.cash]
		prizes[0] += enemy.cash
		prizes[1] += enemy.xp
		prizes[2] += enemy.bp
	var left = retention(float(last_force)/enemy.power)
	f.vx *= left
	if not sliding:
		air_y = maxf(0.0,air_y*left)
		fall = minf(-1.2,fall*left)
		f.vy = air_y - fall
	f.speed = Vector2(f.vx,f.vy).length()
	guidance = 0.0
	f.guided = false
	if loadout.flat > 0:
		spent = true
		f.gear[3] = "none"
	f.next += 1
	f.impact = 0.5
	if defeated:
		_end()

func _thrust(dt, held, tapped):
	cooldown = maxf(0.0,cooldown-dt)
	f.boost = false
	if engine.mode == 0 or f.fuel <= 0.00001:
		return
	if engine.mode == 3:
		if tapped and cooldown <= 0.0:
			f.fuel = maxf(0.0,f.fuel-1.0/volume)
			f.charges = ceili(f.fuel*volume-0.0001)
			impulse = engine.thrust / 3.6
			cooldown = 0.22
		f.boost = cooldown>0.0
		return
	# Tylko fajerwerki po odpaleniu palą się do końca.
	if engine.mode == 2 and (tapped or (held and not thrust_was_held)):
		fireworks_lit = true
	thrust_was_held = held
	if fireworks_lit or held:
		var burn = minf(dt,f.fuel*volume)
		f.fuel = maxf(0.0,f.fuel-burn/volume)
		f.boost = true
		impulse = engine.thrust / 3.6 * burn

# Ster działa na dziób. Prędkość kątowa maleje przy szybkim locie.
# Krótkie dotknięcie klawisza służy do precyzyjnego celowania.
func _turn_rate():
	# 2° na krok przy 33 Hz. Ruch od pierwszego kroku, bez licznika
	# przytrzymania. Szybciej kręcimy się po utracie prędkości.
	var ratio = f.speed/max_speed
	if paper:
		# Przy złożonym papierze zmiany prędkości mają mniejszy wpływ.
		ratio = lerpf(0.73,ratio,0.28)
	elif wing.art=="kite":
		# Skrzydło mocniej reaguje przy stromym wznoszeniu. W nurkowaniu
		# wzrost prędkości ogranicza wychylenie.
		ratio += 0.06*cos(f.trim) - 0.23*maxf(0.0,sin(f.trim))
	var factor = clampf(1.0+1.25*(1.0-ratio),0.70,2.0)
	var rate = spin_speed*factor
	if paper:
		var tilt = absf(f.trim)
		rate += 7.5*smoothstep(0.0,deg_to_rad(30.0),tilt)
		# Po przejściu przez pion łatwiej dokończyć obrót bez zmiany
		# czułości małych korekt ani zwłoki przy zmianie kierunku.
		rate = lerpf(rate,242.0,smoothstep(deg_to_rad(70.0),deg_to_rad(102.0),tilt))
	return deg_to_rad(rate)

func _pitch(dt,steer,level):
	# S wystarczy nacisnąć raz. Ręczna korekta przerywa wyrównanie.
	var manual = mouse_pitch!=null or steer!=0.0
	leveling = level or (leveling and not manual)
	f.steering = manual or leveling
	var before = f.trim
	var rate_limit = _turn_rate()
	if leveling or (mouse_pitch!=null and steer==0.0):
		var target = 0.0 if leveling else mouse_pitch
		var delta = angle_difference(f.trim,target)
		var limit = (LEVEL_RATE if leveling else maxf(rate_limit,deg_to_rad(190.0)))*dt
		var gain = 24.0 if leveling else 17.0
		f.trim += clampf(delta*(1.0-exp(-dt*gain)),-limit,limit)
		if absf(delta)<deg_to_rad(0.35):f.trim = target
		if leveling:roll_arc = 0.0
	elif steer != 0.0:
		f.trim += rate_limit*dt*steer
	f.trim = wrapf(f.trim,-PI,PI)
	var change = angle_difference(before,f.trim)
	if not leveling and not sliding and not submerged:
		# Liczymy pełny obrót od ostatniej zmiany kierunku. S nie nabija wyniku.
		if change!=0.0:
			if change*roll_arc < 0:roll_arc = 0.0
			roll_arc += change
			if absf(roll_arc)+0.00001>=TAU:
				f.spins += 1
				f.spin_flash = 1.15
				roll_arc -= signf(roll_arc)*TAU
	f.angle = f.trim
	if is_zero_approx(f.trim):leveling = false
	aid_delay = 1.35 if f.steering else maxf(0.0,aid_delay-dt)

func _guide(dt,enemy):
	var correction = 0.0
	if auto_aim and not enemy.is_empty() and f.x<enemy.x and f.vx>0 and aid_delay<=0.0 and absf(f.trim)<0.001:
		var eta = (enemy.x-f.x)/f.vx
		if eta<5.0 and f.y>enemy.h*0.65:
			var need = (enemy.h*0.53-f.y)/maxf(0.23,eta)
			correction = clampf(need-(air_y-fall),-f.vx*0.52,0.0)
	# Przejęcie steru wygasza korektę bez skoku składowej pionowej.
	var manual = aid_delay>0.0 or absf(f.trim)>0.001
	guidance = lerpf(guidance,correction,1.0-exp(-dt/(0.075 if manual else 0.18)))
	if manual and absf(guidance)<0.001:guidance = 0.0
	f.guided = not manual and guidance < -0.5

func _glide(dt,enemy,held,tapped,attitude):
	impulse = 0.0
	_thrust(dt,held,tapped)
	boosted = boosted or f.boost
	var nose = Vector2.from_angle(attitude)
	var velocity = Vector2(f.vx,air_y)
	# Dopalacz dodaje pęd w osi maszyny, nawet przy locie do tyłu.
	impulse *= buffs.get("thrust",1.0) * (1.0-0.04*maxf(0.0,nose.y))
	velocity += nose*impulse
	# Po przeciągnięciu poziomo ustawione skrzydło musi znów złapać
	# strugę. Część opadania trafia do wektora odchylanego przez
	# skrzydło. Suma air_y - fall zostaje w tym miejscu bez zmian.
	var excess = fall - maxf(3.0,sink*1.2)
	if excess>0.0 and not rotor:
		var low = 1.0-smoothstep(stall_speed,full_lift*.82,velocity.length())
		var recovery = 1.0-smoothstep(.04,.4,nose.y)
		var transfer_rate = low*recovery*(2.15+1.6*maxf(0.0,-nose.y))
		var shifted = excess*(1.0-exp(-transfer_rate*dt))
		velocity.y -= shifted
		fall -= shifted
	var speed = velocity.length()
	var heading = velocity.angle()
	# Papier pozwala na niewielką korektę toru. Przy pionowym ustawieniu
	# składa się w strudze powietrza, pozostawiając rozpęd do obrotu.
	var aim = attitude
	if paper:
		var area = 1.0-smoothstep(deg_to_rad(27.0),deg_to_rad(73.0),absf(aim))
		aim = deg_to_rad(12.0)*tanh(aim/deg_to_rad(14.0))*area
		nose = Vector2.from_angle(aim)
	var slip = angle_difference(heading,aim)
	var pitch = asin(clampf(nose.y,-1.0,1.0))
	# Opór w czerwonym polu narasta z nadmiarem prędkości. Zapas ciągu
	# pozwala na chwilę przekroczyć prędkość znamionową skrzydła.
	var red = maxf(0.0,speed/max_speed-1.0)
	var loss = drag + 1.62*minf(5.0,red)*buffs.get("redzone",1.0)
	var turn_loss = 0.12*(1.0-cos(slip))
	# Wznoszenie kosztuje prędkość. W nurkowaniu maszyna odzyskuje
	# energię proporcjonalnie do nachylenia, prędkości i opadania.
	var climb = maxf(0.0,nose.y)
	var dive_angle = maxf(0.0,-nose.y)
	var climb_drag = climb*(0.17+0.56*climb)
	if wing.art=="kite" and not paper:
		climb_drag += 1.30*climb*smoothstep(0.35,0.65,climb)
	if rotor:climb_drag *= 0.72
	if impulse>0:climb_drag *= 0.12
	var resistance = loss + turn_loss + climb_drag
	f.drag_pct = 100.0*(1.0-exp(-resistance))
	speed *= exp(-dt*resistance)
	speed += dive_angle*(9.0+0.28*speed+0.40*maxf(fall,0.0))*dt
	# Szybki szybowiec zakreśla szerszy łuk. Przy 44 m/s osiąga
	# 63% zmiany kierunku w ok. 0,15 s zamiast gwałtownie odbijać.
	var rate = control
	if not rotor and wing.art!="kite":
		rate = lerpf(rate,6.6,smoothstep(12.0,44.0,speed))
	# Wyrównanie także śledzi aktualny dziób. Prędkość kątowa
	# skrętu jest ograniczona do tempa wyprowadzania dzioba przez S.
	if leveling:rate = maxf(9.0,rate)
	var turn = slip*(1.0-exp(-dt*rate))
	var limit = LEVEL_RATE*dt
	heading += clampf(turn,-limit,limit)
	velocity = Vector2.from_angle(heading)*speed
	# Odwzorowanie krzywej nośności oryginalnego wskaźnika. Nawet przy
	# umiarkowanym nadmiarze prędkości skrzydło odzyskuje część nośności.
	var t = sqrt(clampf((speed-stall_speed)/(full_lift-stall_speed),0,1))
	var lift = clampf(t*(1.845-t*(0.697+0.148*t)),0.0,1.0)
	var gravity = buffs.get("gravity",1.0)
	var gravity_pull = lerpf(7.26,sink*0.58,lift)*gravity
	if rotor:
		# Wirnik unosi maszynę prostopadle do skrzydła. Po wyczerpaniu
		# własnego zasilania wyhamowuje jeszcze przez 1,4 sekundy.
		f.rotor_fuel = maxf(0.0,1.0-time_air/rotor_duration)
		var prop = 1.0-smoothstep(rotor_duration,rotor_duration+1.4,time_air)
		velocity.x -= nose.y*1.9*prop*dt
		gravity_pull = lerpf(gravity_pull,0.58*sink*gravity+1.9*(1.0-nose.x),prop)
		lift = maxf(lift,prop)
	fall *= exp(-dt*(0.085+0.495*lift))
	fall += dt*gravity_pull
	if impulse>0.0:
		fall -= impulse*0.125*(1.0-smoothstep(0.115,0.225,absf(pitch)))
	f.vx = velocity.x
	air_y = velocity.y
	f.stall = lift<0.44 and fall>1.0 and not f.boost
	_guide(dt,enemy)
	f.vy = air_y - fall + guidance
	f.y += f.vy*dt
	if f.vy<0.0:
		dive += -f.vy*dt
		max_dive = maxf(max_dive,dive)
	else:
		dive = 0.0
	if cos(f.angle)<0:
		inverted_time += dt
		max_inverted = maxf(max_inverted,inverted_time)
	else:
		inverted_time = 0.0

func _bounce(jump,retained):
	f.vx *= retained
	f.vy = jump
	air_y = 0.0
	fall = -jump
	guidance = 0.0
	f.trim = 0.0
	f.angle = 0.0
	leveling = false
	f.y = 0.06
	f.stall = false
	roll_arc = 0.0

func _touch_down():
	f.y = 0.0
	var water = DATA.over_water(f.act,f.x,f.goal,not f.foes.is_empty(),f.scale_dist)
	var incidence = rad_to_deg(atan2(-f.vy,absf(f.vx)))
	if water:
		# Środek rozbryzgu zostaje w punkcie zetknięcia z wodą.
		f.splash_x = f.x
		f.splash = 0.65
		if skip_count < 3 + buffs.get("bounce",0) and absf(f.vx)>=18.0 and incidence<=17.0 and absf(f.trim)<=deg_to_rad(18.0):
			skip_count+=1
			_bounce(clampf(-f.vy*0.85+absf(f.vx)*0.07,2.4,11.0),0.85)
			return
	if loadout.id=="spring" and not sprung:
		sprung = true
		_bounce(clampf(-f.vy*0.72,4.0,12.0),0.82)
		return
	if water:
		submerged = true
		f.submerged = true
		f.boost = false
		f.stall = false
		return
	if incidence>36.0 or absf(f.trim)>deg_to_rad(38.0):
		report = "Dziób w piachu. Przed lądowaniem wyrównaj lot klawiszem S."
		_end()
		return
	sliding = true
	f.soft = true
	f.stall = false
	coast = absf(f.vx)
	f.vy = 0.0
	fall = 0.0
	air_y = 0.0
	f.trim = 0.0
	f.boost = false
	roll_arc = 0.0

func _underwater(dt):
	water_time += dt
	var resistance = exp(-dt*(3.25/maxf(1.0,loadout.mass)))
	f.vx *= resistance
	f.vy = f.vy*resistance + dt*13.0
	f.y += f.vy*dt
	f.angle = lerp_angle(f.angle,PI*0.5,1.0-exp(-dt*2.15))
	depth = maxf(depth,-f.y)
	if f.y>=0.0 or water_time>3.5:
		f.y = 0.0
		if depth<0.1:
			report = "Wodowanie. Do odbicia potrzebujesz co najmniej 65 km/h i płaskiego podejścia."
		else:
			report = "Nurkowanie na %s m. Po wodzie odbijesz się przy kącie do 17°." % ("%.1f" % depth).replace(".",",")
		_end()

func _slide(dt,steer,held,level):
	skid_time += dt
	f.vx = move_toward(f.vx*exp(-dt*0.55),0.0,dt*maxf(6.7,coast*0.54))
	f.angle = lerp_angle(f.angle,0.0,1.0-exp(-dt*9.0))
	# Na płaskim lądowaniu można raz jeszcze oderwać się od ziemi,
	# wykorzystując zachowaną prędkość, zanim poślizg wytraci pęd.
	if not level and (steer>0 or (mouse_pitch!=null and mouse_pitch>0.1)) and f.vx>maxf(10.0,stall_speed*1.5):
		sliding = false
		f.soft = false
		_bounce(clampf(f.vx*0.18,2.5,8.0),0.78)
		f.trim = deg_to_rad(8.0)
		f.angle = f.trim
	elif absf(f.vx)<=0.1:
		_end()

func step(dt, steer=0.0, held=false, tapped=false, kick=false, level=false):
	if dt<=0.0:return
	if f.over:
		f.crash += dt
		return
	f.t += dt
	for key in ["splash","impact","spin_flash"]:
		f[key] = maxf(0.0,f[key]-dt)
	if f.ramp < 1:
		f.ramp = 1.0 if f.t >= DATA.RAMP_TIME-0.000001 else f.t/DATA.RAMP_TIME
		if kick and f.ramp >= 0.68 and car.kick > 0:
			kicked = true
			f.kicked = true
		f.vx = (launch + (car.kick * buffs.speed / 3.6 if kicked else 0.0)) * f.ramp
		var track = lerpf(-0.25,0.26,pow(f.ramp,4))
		# Wózek jedzie po krzywiźnie rampy. Skrzydło rozkłada się w poziomie
		# jeszcze przed odłączeniem. Pionowy impuls pochodzi z toru.
		f.angle = lerp_angle(track,0.0,smoothstep(0.82,1.0,f.ramp))
		if f.ramp >= 1.0:
			fall = -vertical
			f.vy = vertical
		f.speed = Vector2(f.vx,f.vy).length()
		f.power = impact_power()
		altitude = f.start_h
		peak = f.speed * 3.6
		return
	time_air += dt
	var previous = f.x
	var previous_y = f.y
	if not f.contact.is_empty() and f.t-f.contact.at>.72:f.contact={}
	var enemy = f.foes[f.next] if f.next < f.foes.size() else {}
	if submerged:
		_underwater(dt)
	elif sliding:
		_slide(dt,steer,held,level)
	else:
		# Najpierw pęd z poprzedniego kroku, następnie nowy kąt dzioba.
		# Nie ma dodatkowej zwłoki przy puszczaniu lub zmianie strony.
		var attitude = f.trim
		_pitch(dt,steer,level)
		_glide(dt,enemy,held,tapped,attitude)
		if f.y<=0.0:_touch_down()
	var advance = f.vx*dt
	f.x = DATA.map_m(DATA.track_m(previous,f.scale_dist)+advance,f.scale_dist)
	if f.act==2 and previous<DATA.OASIS and f.x>=DATA.OASIS:f.oasis_at=f.t
	if advance<0.0:backwards -= advance
	if not sliding and not submerged and f.y>0.0 and f.y<=5.0:near_ground += absf(advance)
	f.speed = Vector2(f.vx,f.vy).length()
	peak = maxf(peak,f.speed*3.6)
	altitude = maxf(altitude,f.y)
	f.power = impact_power()
	var returning=f.revisit
	if not f.over and not returning.is_empty() and f.x>=returning.x:
		if previous<returning.x and not submerged:
			var y_at=lerpf(previous_y,f.y,(returning.x-previous)/(f.x-previous))
			if y_at<=returning.h:
				_hit(returning,1.0,y_at)
		# Po przelocie nad głową zostaw portret do zejścia postaci z ekranu.
		if f.x>=returning.x+18.0:_revisit(returning.index+1)
	if not f.over and not submerged and not enemy.is_empty() and ((previous < enemy.x and f.x >= enemy.x) or (previous > enemy.x and f.x <= enemy.x)):
		# Wysokość w chwili przecięcia celu, także przy nurkowaniu i powrocie.
		var part=clampf((enemy.x-previous)/(f.x-previous),0.0,1.0)
		var contact_y=lerpf(previous_y,f.y,part)
		if contact_y <= enemy.h:
			_hit(enemy,signf(advance),contact_y)
		else:
			report = "Za wysoko! %s został na trasie. Zniż lot klawiszem D." % enemy.name
	if not f.over and f.x >= f.goal:
		f.x = float(f.goal)
		if f.next >= f.foes.size():
			finish = true
			f.arrival = f.act==1 and not combo_run and not f.duel
			report = "Oaza! Bociany przecierają oczy." if f.act == 1 else "Antarktyda! Nareszcie można rozgrzać skrzydła."
		else:
			report = "Wróć po pominięty cel. Na trasie czeka %s." % f.foes[f.next].name
		_end()
	if time_air > 180.0:
		_end()

func results():
	var raw = maxf(0.0,DATA.track_m(f.x,f.scale_dist))
	var payout = [floori(raw*0.32+maxf(0.0,raw-1000.0)*0.20),floori(altitude),floori(time_air),floori(peak*0.14)]
	for i in range(4):
		payout[i] = floori(payout[i]*buffs.pay)
	var coins = payout[0]+payout[1]+payout[2]+payout[3]+prizes[0]
	var exp = maxi(3,floori(raw/13.0 + time_air*0.8)) + prizes[1]
	return {"distance":maxi(0,floori(f.x)),"altitude":floori(altitude),"duration":snappedf(time_air,0.1),
		"combo":hits,"spins":f.spins,"skips":skip_count,"depth":depth,"inverted":max_inverted,"backwards":backwards,
		"near_ground":near_ground,"max_dive":max_dive,"boosted":boosted,"kicked":kicked,"soft":f.soft,
		"damage":chipped,"series":combo_run,"airborne":time_air-skid_time-water_time,"speed":floori(peak),"message":report,"cash":coins,"xp":exp,"bp":prizes[2],"hits":0 if combo_run else hits-repeat_hits,
		"fuel":f.fuel,"won":finish,"boss":defeated,"pays":payout,"new_record":f.x>=floorf(f.record)+1,
		"raw":raw,"normal":f.scale_dist==1.0,"impact":last_force}
