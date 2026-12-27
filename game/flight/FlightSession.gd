extends "res://physics/FlightPhysics.gd"

## Przebieg pojedynczego lotu. Godot odmierza stałe kroki w _physics_process.
## Widok może wyświetlić dowolną liczbę klatek między wywołaniami step.
const Roster = preload("res://enemies/EnemyRoster.gd")
const Impact = preload("res://physics/BossCollision.gd")
const BASE = {"speed": 1.0, "power": 1.0, "lift": 1.0, "fuel": 1.0, "pay": 1.0, "shade": "#ffffff"}

var roster = Roster.new()
var repeat_hits = 0
var chipped = 0
var bonus_cash = 0
var bonus_xp = 0
var bonus_bp = 0
var finish = false
var defeated = false
var hits = 0
var last_force = 0


func _init(state, effects = BASE, active = {}, duel = false, series = false):
	_configure_physics(state, effects)
	roster.setup(f, state, active, duel, series)
	f.record = state.record if f.act == 1 else state.polar
	f.goal = World.OASIS if f.act == 1 else World.POLAR_GOAL
	f.scale_dist = 1.0
	# Rekordy po ukończeniu aktu nie uruchamiają finału po raz drugi.
	var completed = state.get("oasis_done", false) if f.act == 1 else state.get("finished", false)
	f.free_flight = completed and not f.series and not duel and active.is_empty()
	if f.free_flight:
		f.goal = 99999999
	f.impact = 0.0
	f.contact = {}
	f.arrival = false
	f.shade = buffs.shade
	f.costume = buffs.get("costume", "")
	f.hud_level = buffs.get("hud", 0)
	f.companions = []
	if duel:
		f.goal = 99999999
		f.record = 0.0


func _hit(enemy: Dictionary, contact: Dictionary = {}) -> void:
	last_force = f.power
	var returning = enemy.get("returning", false)
	var broken = returning or f.power >= enemy.power
	var hunt = enemy.index == 7
	# Zachowujemy miejsce dotknięcia i pęd sprzed uderzenia.
	f.contact = {
		"foe": enemy, "at": f.t, "side": 1.0, "x": f.x, "y": f.y, "angle": f.angle,
		"vx": f.vx, "vy": f.vy, "point": Vector2.ZERO, "power": last_force, "broken": broken,
	}
	f.contact.merge(contact, true)
	if returning:
		# Tylko efekt i dźwięk. Bez drugiej nagrody i bez utraty pędu.
		hits += 1
		repeat_hits += 1
		f.impact = 0.5
		roster.advance_returning(f, enemy.index + 1)
		return
	if not broken or hunt:
		f.x = f.contact.x
		f.y = f.contact.y
		f.angle = f.contact.angle
	if not broken:
		f.soft = false
		if f.act == 1 and not f.series:
			chipped = f.power
			report = "%s traci %d pkt. Do rozbicia zostało %d. Uszkodzenia zostają na kolejny lot!" % [enemy.name, f.power, enemy.power - f.power]
		else:
			report = "%s • siła %d / %d. Brakuje %d. Dodaj balast!" % [enemy.name, f.power, enemy.power, enemy.power - f.power]
		_end()
		return
	hits += 1
	defeated = hunt
	if f.series:
		report = "Seria trafień ×%d! Ostatni cel to %s." % [hits, enemy.name]
	else:
		report = "%s pokonany! Siła %d / %d. Premia %d $." % [enemy.name, f.power, enemy.power, enemy.cash]
		bonus_cash += enemy.cash
		bonus_xp += enemy.xp
		bonus_bp += enemy.bp
	_retain_momentum(float(last_force) / enemy.power)
	f.next += 1
	f.impact = 0.5
	if defeated:
		_end()


func step(dt: float, steer: float = 0.0, held = false, tapped = false, kick = false, level = false) -> void:
	if dt <= 0.0:
		return
	if f.over:
		f.crash += dt
		return
	f.t += dt
	f.splash = maxf(0.0, f.splash - dt)
	f.impact = maxf(0.0, f.impact - dt)
	f.spin_flash = maxf(0.0, f.spin_flash - dt)
	if f.ramp < 1:
		_launch_from_ramp(kick)
		return

	time_air += dt
	var previous = f.x
	var previous_y = f.y
	var previous_angle = f.angle
	if not f.contact.is_empty() and f.t - f.contact.at > Impact.FRAGMENT_TIME:
		f.contact = {}
	var enemy = Roster.current(f)
	_advance_motion(dt, steer, enemy, held, tapped, level)
	_check_contacts(enemy, previous, previous_y, previous_angle, dt)
	_check_finish()


func _check_contacts(enemy, previous, previous_y, previous_angle, dt) -> void:
	if not f.over and not f.revisit.is_empty():
		var repeat_hit = roster.check_returning(f, previous, previous_y, previous_angle, dt)
		if not repeat_hit.is_empty():
			_hit(f.revisit, repeat_hit)
	if not f.over and not submerged and not enemy.is_empty():
		var collision = Impact.crossing(enemy, previous, previous_y, previous_angle, f, dt)
		if not collision.is_empty():
			_hit(enemy, collision)
		elif previous < enemy.x and f.x >= enemy.x and f.y > enemy.h:
			report = "Za wysoko! %s został na trasie. Zniż lot klawiszem D." % enemy.name


func _check_finish() -> void:
	if not f.over and f.x >= f.goal:
		f.x = float(f.goal)
		if f.next >= f.foes.size():
			finish = true
			f.arrival = f.act == 1 and not f.series and not f.duel
			report = "Oaza! Bociany przecierają oczy." if f.act == 1 else "Antarktyda! Nareszcie można rozgrzać skrzydła."
		else:
			report = "Wróć po pominięty cel. Na trasie czeka %s." % f.foes[f.next].name
		_end()
	if not f.free_flight and time_air > (600.0 if f.act == 2 and not f.duel else 180.0):
		_end()


func results() -> Dictionary:
	# Ten sam zarobek na starcie, mniejsza dodatkowa premia za długie loty polarne.
	var raw = maxf(0.0, World.track_m(f.x, f.scale_dist))
	var premium = 0.06 if f.act == 2 else 0.20
	var payout = [
		floori(raw * 0.32 + maxf(0.0, raw - 1000.0) * premium),
		floori(altitude),
		floori(time_air),
		floori(peak * 0.14),
	]
	var coins = bonus_cash
	for i in payout.size():
		payout[i] = floori(payout[i] * buffs.pay)
		coins += payout[i]
	var experience = maxi(3, floori(raw / 13.0 + time_air * 0.8)) + bonus_xp

	return {
		"distance": maxi(0, floori(f.x)), "altitude": floori(altitude),
		"duration": snappedf(time_air, 0.1), "combo": hits, "spins": f.spins,
		"skips": skip_count, "depth": depth, "inverted": max_inverted, "backwards": backwards,
		"near_ground": near_ground, "max_dive": max_dive, "boosted": boosted,
		"kicked": kicked, "soft": f.soft, "damage": chipped, "series": f.series,
		"airborne": time_air - skid_time - water_time, "speed": floori(peak), "message": report,
		"cash": coins, "xp": experience, "bp": bonus_bp, "hits": 0 if f.series else hits - repeat_hits,
		"fuel": f.fuel, "won": finish, "boss": defeated, "pays": payout,
		"new_record": f.x >= floorf(f.record) + 1, "raw": raw, "normal": f.scale_dist == 1.0,
		"impact": last_force,
	}
