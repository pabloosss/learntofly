extends RefCounted

# Wszystkie odległości w metrach, czas w sekundach, prędkości wewnętrzne w m/s.
const DATA = preload("res://Data.gd")
const BASE = {"speed":1.0, "power":1.0, "lift":1.0, "fuel":1.0, "pay":1.0, "shade":"#ffffff"}
var f: Dictionary
var car
var wing
var engine
var loadout
var buffs
var auto_aim = true
var free_climb = 0.0
var sink = 0.0
var response = 0.0
var rotor = false
var stall_speed = 0.0
var turn_time = 0.0
var last_turn = 0.0
var guidance = 0.0
var impulse = 0.0
var lift_adjust = 0.0
var touchdown = 0.0
var skip_count = 0
var handled = false
var mouse_pitch = null
var min_pitch = deg_to_rad(-57.0)
var max_pitch = deg_to_rad(50.0)
var climb_in = 1.0
var launch = 0.0
var length = 0.0
var vertical = 0.0
var max_speed = 0.0
var volume = 0.0
var cooldown = 0.0
var running = false
var kicked = false
var spent = false
var sprung = false
var sliding = false
var coast = 0.0
var target_idx = 0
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

func _init(state, effects=BASE, active={}, duel=false):
	car = DATA.KIT[0][state.gear[0]]
	wing = DATA.KIT[1][state.gear[1]]
	engine = DATA.KIT[2][state.gear[2]]
	loadout = DATA.KIT[3][state.gear[3]]
	buffs = effects
	auto_aim = state.get("assist",true)
	var act = state.act
	var goals = [] if duel else (DATA.FOES if act == 1 else ([] if active.is_empty() else [active]))
	target_idx = state.cleared if act == 1 and not duel else 0
	var rate = 1.0 if act == 1 or duel or not active.is_empty() else 1.0 + state.voyages * 0.1
	var height = 3.0 + 2.1 * state.levels[1]
	var mass_time = 1.0 - loadout.loss / 100.0
	launch = (56.0 + state.levels[0]*7 + car.launch) * buffs.speed / 3.6
	length = (7.8 + 1.24 * wing.glide + 0.95 * state.levels[1]) * buffs.lift * mass_time
	if loadout.id == "parasol":
		length *= 1.15
	# Naturalne wytracanie wznoszenia po wybiciu. Skrzydło decyduje
	# o opadaniu, nie ma odliczania do końca lotu.
	rotor = wing.art == "fan"
	# Złożony papier ma małe wychylenie. Nawet przy wciśniętym
	# klawiszu początkujący ma czas na reakcję przed lądowaniem.
	if wing.id == "napkin":
		min_pitch = deg_to_rad(-7.0)
		max_pitch = deg_to_rad(12.0)
	vertical = 8.5 + 0.11 * wing.glide + 0.14 * state.levels[1]
	response = 2.30 + 0.027 * wing.glide
	var integral = response * (1.0 - exp(-length/response))
	sink = (height + vertical*integral) / maxf(0.1,length-integral)
	free_climb = vertical
	stall_speed = 8.0 + minf(13.0,wing.glide*0.24)
	max_speed = wing.cap * buffs.speed / 3.6
	volume = engine.capacity * (1.0 + state.levels[2]*0.15) * buffs.fuel
	if loadout.id == "can":
		volume *= 1.35
	if engine.mode == 3:
		volume = roundf(volume)
	f = {"t":0.0, "ramp":0.0, "x":0.0, "y":height, "vx":0.0, "vy":0.0, "angle":0.0,
		"start_h":height, "boost":false, "fuel":1.0 if volume>0 else 0.0,
		"gear":[car.art, wing.art, engine.art, loadout.art], "record":state.record if act==1 else state.polar,
		"act":act, "impact":0.0, "over":false, "crash":0.0, "foes":goals, "next":target_idx,
		"goal":DATA.OASIS if act==1 else 5000000, "power":0, "shade":buffs.shade, "scale_dist":rate,
		"steering":false, "splash":0.0, "trim":0.0, "stall":false, "soft":false, "guided":false, "companions":[], "duel":duel, "active_car":car.kick>0, "mode":engine.mode, "assist":auto_aim,
		"ids":[car.id,wing.id,engine.id,loadout.id],"max_charges":int(volume),"charges":int(volume) if engine.mode==3 else 0}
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
	return force_at(f.vx*3.6,loadout.mass,buffs.power,0 if spent else loadout.flat)

func _end():
	f.over = true
	f.boost = false
	f.fuel = clampf(f.fuel,0.0,1.0)

func _hit(enemy):
	last_force = f.power
	if f.power < enemy.power:
		f.soft = false
		report = "%s • siła %d / %d. Brakuje %d. Dodaj balast!" % [enemy.name,f.power,enemy.power,enemy.power-f.power]
		_end()
		return
	hits += 1
	defeated = enemy.index == 7
	report = "%s pokonany! Siła %d / %d. Premia %d $." % [enemy.name,f.power,enemy.power,enemy.cash]
	prizes[0] += enemy.cash
	prizes[1] += enemy.xp
	prizes[2] += enemy.bp
	var left = retention(float(last_force)/enemy.power)
	f.vx *= left
	free_climb = maxf(1.2,f.vy*left)
	if not sliding:
		f.vy = free_climb
		lift_adjust = 0.0
		f.trim = maxf(f.trim,0.0)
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
	if engine.mode == 2 and held:
		running = true
	if running or held:
		var burn = minf(dt,f.fuel*volume)
		f.fuel = maxf(0.0,f.fuel-burn/volume)
		f.boost = true
		impulse = engine.thrust / 3.6 * burn

# Ster zmienia kąt, puszczenie klawisza nie zmienia ustawienia.
# Krótki ruch koryguje o kilka stopni. Dłuższy pozwala szybko zanurkować.
func _turn_rate():
	var equipment = 1.16 if rotor else (1.0 if wing.art=="kite" else 1.07)
	var speed_ratio = f.vx/max_speed
	var resistance = 1.0 - 0.25*smoothstep(0.82,1.16,speed_ratio)
	return equipment * resistance

func _pitch(dt,steer,level):
	f.steering = mouse_pitch!=null or steer!=0 or level
	if f.steering:
		handled = true
	if level:
		f.trim = 0.0
		climb_in = 0.0
		turn_time = 0.0
		aid_delay = 1.35
	elif mouse_pitch != null and steer==0.0:
		turn_time = 0.0
		f.trim = move_toward(f.trim,clampf(mouse_pitch,min_pitch,max_pitch),deg_to_rad(78.0)*_turn_rate()*dt)
		aid_delay = 1.35
	elif steer != 0.0:
		if signf(steer) != signf(last_turn):
			turn_time = 0.0
		turn_time += dt
		var rate = lerpf(24.0,66.0,smoothstep(0.11,0.55,turn_time))*_turn_rate()
		f.trim = clampf(f.trim+deg_to_rad(rate)*dt*steer,min_pitch,max_pitch)
		aid_delay = 1.35
	else:
		# Nawet naciśnięcie i puszczenie między klatkami daje małą korektę.
		if turn_time > 0.0 and turn_time < 0.025:
			f.trim = clampf(f.trim + deg_to_rad(0.4) * last_turn,min_pitch,max_pitch)
		if turn_time > 0.0 and absf(f.trim) < deg_to_rad(0.24):
			f.trim = 0.0
		turn_time = 0.0
		aid_delay = maxf(0.0,aid_delay-dt)
	last_turn = steer

func _guide(dt,enemy):
	# Delikatne wsparcie początkujących wyłącznie na neutralnym sterze.
	# Nie nadpisuje pochylenia ani prędkości pionowej pilota.
	var correction = 0.0
	if auto_aim and not enemy.is_empty() and f.x<enemy.x and aid_delay<=0.0 and absf(f.trim)<0.001:
		var eta = (enemy.x-f.x)/maxf(1.0,f.vx)
		if eta<5.0 and f.y>enemy.h*0.65:
			var need = (enemy.h*0.53-f.y)/maxf(0.23,eta)
			correction = clampf(need-free_climb,-f.vx*0.52,0.0)
	guidance = lerpf(guidance,correction,1.0-exp(-dt/0.18))
	if aid_delay>0.0 or absf(f.trim)>0.001:
		guidance=0.0
	f.guided = guidance < -0.5

func _glide(dt,enemy,held,tapped):
	impulse = 0.0
	_thrust(dt,held,tapped)
	var pitch = sin(f.trim)
	var up = maxf(0.0,pitch)
	var dive = maxf(0.0,-pitch)
	# Ciąg biegnie wzdłuż dzioba. Wznoszenie zużywa rozpęd, nurkowanie go oddaje.
	f.vx += impulse*cos(f.trim)
	free_climb += impulse*(0.075 + 0.58*pitch)
	var drag = (0.008 + 0.022*pitch*pitch) * f.vx + 0.34*maxf(0.0,f.vx-max_speed)
	var climb_cost = lerpf(3.55,9.3,smoothstep(0.035,0.64,up)) * (0.74 if rotor else 1.0)
	var recovery = maxf(0.0,stall_speed*1.04-f.vx)*1.95
	var gain = dive*5.7 - up*climb_cost*smoothstep(0.55,1.05,f.vx/stall_speed) + recovery
	f.vx = clampf(f.vx+(gain-drag)*dt,2.0,max_speed*1.16)
	var lift = smoothstep(0.52,1.19,f.vx/stall_speed)
	f.stall = f.vx<stall_speed and f.trim>deg_to_rad(6.0)
	var airflow = clampf(pow(0.72*max_speed/maxf(2.0,f.vx),0.40),0.70,1.85)
	var falling = sink*airflow + (1.0-lift)*6.0
	free_climb = lerpf(free_climb,-falling,1.0-exp(-dt/response))
	var climb = up * lift * (1.13 if rotor else 0.91)
	var aim = clampf((climb-dive*1.08)*f.vx,-70.0,46.0)
	lift_adjust = lerpf(lift_adjust,aim,1.0-exp(-dt/0.34))
	_guide(dt,enemy)
	f.vy = free_climb + lift_adjust + guidance
	var glide_angle = atan2(free_climb+guidance,maxf(2.0,f.vx))
	# Dziób podąża za sterem szybciej niż tor lotu. W czasie swobodnego
	# szybowania nie musi wskazywać kierunku opadania maszyny.
	climb_in = minf(climb_in,1.0-smoothstep(0.12,2.0,time_air))
	var attitude = glide_angle if f.stall else climb_in*maxf(0.0,glide_angle)
	if f.guided:
		attitude = minf(0.0,glide_angle)
	var nose = clampf(f.trim*lift + attitude,-1.23,1.11)
	f.angle = lerp_angle(f.angle,nose,1.0-exp(-dt/0.095))
	f.y += f.vy * dt

func _touch_down():
	f.y = 0.0
	# Dwa płaskie odbicia od wody za świadome wyprowadzenie maszyny z nurkowania.
	var water = (f.act == 1 and f.x>2120.0 and f.x<3890.0) or (f.act==2 and f.foes.is_empty() and f.x/f.goal<0.52)
	if water and handled and skip_count<2 and f.vx>=25.0 and absf(f.trim)<deg_to_rad(8) and f.vy>=-0.20*f.vx:
		skip_count+=1
		free_climb = clampf(-f.vy*0.72+f.vx*0.047,2.4,6.0)
		lift_adjust = 0.0
		f.vy = free_climb
		f.vx *= 0.85
		f.splash = 0.65
		f.trim = 0.0
		handled = false
		return
	if loadout.id=="spring" and not sprung:
		sprung = true
		free_climb = clampf(-f.vy*0.72,4.0,10.0)
		lift_adjust = 0.0
		f.vy = free_climb
		f.vx *= 0.82
		f.trim = 0.0
		return
	if f.vy < -maxf(8.0,0.43*f.vx) or f.trim < deg_to_rad(-25.0):
		report = "Dziób w piachu. Przed lądowaniem wyrównaj lot klawiszem S."
		_end()
		return
	sliding = true
	f.soft = true
	f.stall = false
	coast = f.vx
	touchdown = time_air
	f.vy = 0.0
	f.trim = 0.0
	f.boost = false

func step(dt, steer=0.0, held=false, tapped=false, kick=false, level=false):
	if f.over:
		f.crash += dt
		return
	f.t += dt
	f.splash = maxf(0.0,f.splash-dt)
	f.impact = maxf(0.0,f.impact-dt)
	if f.ramp < 1:
		f.ramp = minf(1.0,f.t/1.45)
		if kick and f.ramp >= 0.68 and car.kick > 0:
			kicked = true
			f.kicked = true
		f.vx = (launch + (car.kick * buffs.speed / 3.6 if kicked else 0.0)) * f.ramp
		f.angle = lerpf(-0.25,0.26,pow(f.ramp,4))
		if f.ramp >= 1.0:
			f.vy = vertical
			f.angle = atan2(f.vy,f.vx)
		f.power = impact_power()
		altitude = f.start_h
		peak = f.vx * 3.6
		return
	time_air += dt
	var previous = f.x
	var enemy = f.foes[f.next] if f.next < f.foes.size() else {}
	if sliding:
		f.vx = maxf(0.0,f.vx-dt*maxf(7.0,coast*0.93))
		f.angle = lerp_angle(f.angle,0.0,1.0-exp(-dt*9.0))
		if f.vx<=0.1:
			_end()
	else:
		_pitch(dt,steer,level)
		_glide(dt,enemy,held,tapped)
		if f.y<=0.0:
			_touch_down()
	f.x += f.vx * dt * f.scale_dist
	peak = maxf(peak,f.vx*3.6)
	altitude = maxf(altitude,f.y)
	f.power = impact_power()
	if not enemy.is_empty() and previous < enemy.x and f.x >= enemy.x:
		if f.y <= enemy.h:
			_hit(enemy)
		else:
			report = "Za wysoko! %s został na trasie. Zniż lot klawiszem D." % enemy.name
	if f.x >= f.goal:
		f.x = float(f.goal)
		if f.next >= f.foes.size():
			finish = true
			report = "Oaza! Bociany przecierają oczy." if f.act == 1 else "Antarktyda! Nareszcie można rozgrzać skrzydła."
		else:
			report = "Wróć po pominięty cel. Na trasie czeka %s." % f.foes[f.next].name
		_end()
	if time_air > 180.0:
		_end()

func results():
	var raw = f.x / f.scale_dist
	var payout = [floori(raw*0.32+maxf(0.0,raw-1000.0)*0.20),floori(altitude),floori(time_air),floori(peak*0.14)]
	for i in range(4):
		payout[i] = floori(payout[i]*buffs.pay)
	var coins = payout[0]+payout[1]+payout[2]+payout[3]+prizes[0]
	var exp = maxi(3,floori(raw/13.0 + time_air*0.8)) + prizes[1]
	return {"distance":floori(f.x),"altitude":floori(altitude),"duration":snappedf(time_air,0.1),
		"airborne":touchdown if sliding else time_air,"speed":floori(peak),"message":report,"cash":coins,"xp":exp,"bp":prizes[2],"hits":hits,
		"fuel":f.fuel,"won":finish,"boss":defeated,"pays":payout,"new_record":f.x>=floorf(f.record)+1,
		"raw":raw,"normal":f.scale_dist==1.0,"impact":last_force}
