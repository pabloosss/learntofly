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
var assisted = false
var launch = 0.0
var length = 0.0
var vertical = 0.0
var gravity = 0.0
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
	length = (3.3 + wing.glide + 0.85 * state.levels[1]) * buffs.lift * mass_time
	if loadout.id == "parasol":
		length *= 1.15
	vertical = 2.3 + 0.115 * length
	gravity = 2.0 * (height + vertical * length) / (length * length)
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
		"goal":4600 if act==1 else 5000000, "power":0, "shade":buffs.shade, "scale_dist":rate,
		"companions":[], "duel":duel, "active_car":car.kick>0, "mode":engine.mode, "assist":auto_aim,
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
	f.vy = maxf(1.0,f.vy*left)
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
			f.vx += engine.thrust / 3.6
			f.vy += 0.6
			cooldown = 0.22
		f.boost = cooldown>0.0
		return
	if engine.mode == 2 and held:
		running = true
	if running or held:
		var burn = minf(dt,f.fuel*volume)
		f.fuel = maxf(0.0,f.fuel-burn/volume)
		f.boost = true
		f.vx += engine.thrust / 3.6 * burn
		f.vy += gravity * burn * 0.42

func step(dt, steer=0.0, held=false, tapped=false, kick=false):
	if f.over:
		f.crash += dt
		return
	f.t += dt
	f.impact = maxf(0.0,f.impact-dt)
	if f.ramp < 1:
		f.ramp = minf(1.0,f.t/1.45)
		if kick and f.ramp >= 0.68 and car.kick > 0:
			kicked = true
			f.kicked = true
		f.vx = (launch + (car.kick * buffs.speed / 3.6 if kicked else 0.0)) * f.ramp
		f.angle = lerpf(-0.25,0.26,pow(f.ramp,4))
		if f.ramp >= 1.0:
			f.vy = vertical + steer * 1.8
			f.angle = atan2(f.vy,f.vx)
		f.power = impact_power()
		altitude = f.start_h
		peak = f.vx * 3.6
		return
	time_air += dt
	var previous = f.x
	var enemy = f.foes[f.next] if f.next < f.foes.size() else {}
	if sliding:
		f.boost = false
		f.vx = maxf(0.0,f.vx-dt*(maxf(8.0,coast*1.3)))
		f.angle = 0.0
		if f.vx <= 0.1:
			_end()
	else:
		_thrust(dt,held,tapped)
		var rotor = wing.art == "fan"
		var drag = 0.0075 * f.vx + 0.34 * maxf(0.0,f.vx-max_speed)
		f.vx = clampf(f.vx - drag*dt,1.0,max_speed*1.16)
		f.vy -= gravity*dt
		aid_delay = maxf(0.0,aid_delay-dt)
		if steer != 0:
			aid_delay = 0.85
			var accel = clampf(0.18*f.vx,4.0,17.0)
			if steer > 0.0 and f.vx > 8.0:
				f.vy += dt * accel * (1.28 if rotor else 1.0)
				f.vx -= dt * accel * (0.50 if rotor else 0.66)
			elif steer < 0:
				f.vy -= dt * accel * 1.55
				f.vx += dt * maxf(0.0,-f.vy) * 0.10
		if f.vx < 9.0:
			f.vy -= dt * 6.0
		f.vy = clampf(f.vy,-maxf(12.0,f.vx*0.8),maxf(5.0,f.vx*0.45))
		# Asysta przejmuje tylko ostatnie sekundy przed celem. Ster gracza ma pierwszeństwo.
		if auto_aim and aid_delay <= 0.0 and not enemy.is_empty() and f.x < enemy.x:
			var eta = (enemy.x - f.x) / maxf(1.0,f.vx)
			if eta <= 3.5 and f.y > enemy.h * 0.72:
				var aim = (enemy.h*0.60 - f.y) / maxf(0.12,eta)
				f.vy = minf(f.vy, maxf(-maxf(9.0,f.vx*0.85),aim))
		f.y += f.vy * dt
		f.angle = lerp_angle(f.angle,atan2(f.vy,f.vx)+steer*0.20,minf(1,dt*6))
		if f.y <= 0:
			f.y = 0.0
			if loadout.id == "spring" and not sprung:
				sprung = true
				f.vy = clampf(-f.vy*0.60,1.8,6.0)
				f.vx *= 0.82
			elif f.vy < -maxf(8.0,0.5*f.vx):
				report = "Dziób w piachu. Przed lądowaniem wyrównaj lot."
				_end()
			else:
				sliding = true
				coast = f.vx
				f.vy = 0.0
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
	var payout = [floori(raw*0.46),floori(altitude*1.2),floori(time_air*1.8),floori(peak*0.18)]
	for i in range(4):
		payout[i] = floori(payout[i]*buffs.pay)
	var coins = payout[0]+payout[1]+payout[2]+payout[3]+prizes[0]
	var exp = maxi(3,floori(raw/13.0 + time_air*0.8)) + prizes[1]
	return {"distance":floori(f.x),"altitude":floori(altitude),"duration":snappedf(time_air,0.1),
		"speed":floori(peak),"message":report,"cash":coins,"xp":exp,"bp":prizes[2],"hits":hits,
		"fuel":f.fuel,"won":finish,"boss":defeated,"pays":payout,"new_record":f.x>=floorf(f.record)+1,
		"raw":raw,"normal":f.scale_dist==1.0,"impact":last_force}
