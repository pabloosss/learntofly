extends RefCounted

## Czas tylko podczas interakcji. Zegar systemowy wyznacza dobę, nigdy liczbę minut gry.
const Loot=preload("res://progression/Loot.gd")
const MINUTES=[30,60,90,120,180]
const LIMIT_MS = MINUTES[-1] * 60000
const RETRY_MS = 15000
const DROP=[60,30,10]
const PREP=["work","catalog","tree","research","build","base","ready"]
const IDLE_MS=12000
var last_input=-1
var next_sample=-1
var blocked_until=0
var checkpoint=0
var random=RandomNumberGenerator.new()

func _init():
	random.randomize()

static func valid_progress(d) -> bool:
	if not d is Dictionary:
		return false
	for key in ["day", "ms", "taken"]:
		if not d.get(key) is int or d[key] < 0:
			return false
	if d.taken > MINUTES.size() or d.ms > LIMIT_MS:
		return false
	# Po błędzie zapisu czas może już wystarczać do kolejnej nagrody.
	return d.taken == 0 or d.ms >= MINUTES[d.taken - 1] * 60000

static func progress(s:Dictionary,day:int=-1) -> Dictionary:
	if day<0:day=floori(Time.get_unix_time_from_system()/86400.)
	if not s.closet.has("drops") or day>s.closet.drops.day:
		s.closet.drops={"day":day,"ms":0,"taken":0}
	return s.closet.drops

static func kind(roll:int) -> String:
	if roll<DROP[0]:return "wood"
	if roll<DROP[0]+DROP[1]:return "silver"
	return "gold"

func rest():
	last_input=-1
	next_sample=-1

func active():
	last_input=Time.get_ticks_msec()
	if next_sample<0:next_sample=last_input

func input(u,e):
	if u.save_slot<0 or u.duo or is_instance_valid(u.pause_layer):return
	if u.page=="flight":
		if u.sim.f.over:return
		if e is InputEventKey and not e.echo and (e.keycode in u.controls.keys or e.keycode in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_W,KEY_F]):active()
		elif e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value)>.4):active()
		elif e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:active()
		elif e is InputEventMouseMotion and u.controls.pointer_flight and e.relative.length_squared()>1:active()
	elif u.page in PREP and _touch(e):
		# W warsztacie dopiero następne kliknięcie potwierdza aktywny odcinek.
		var now=Time.get_ticks_msec()
		if last_input>=0 and now-last_input<=IDLE_MS and u.get_window().has_focus():
			_add(u,now-last_input)
		last_input=now

static func _touch(e) -> bool:
	if e is InputEventMouseButton:return e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if e is InputEventKey:return e.pressed and not e.echo
	return e is InputEventJoypadButton and e.pressed

func flight(u):
	if next_sample<0 or u.save_slot<0 or u.duo:return
	var now=Time.get_ticks_msec()
	if now-next_sample<200:return
	if u.sim.f.over or is_instance_valid(u.pause_layer) or not u.get_window().has_focus():
		rest()
		return
	var end=mini(now,last_input+IDLE_MS)
	# Po uśpieniu komputera nie doliczamy przerwy.
	if now-next_sample<=1000:_add(u,maxi(0,end-next_sample))
	next_sample=now
	if end<now:rest()

func _persist(u) -> bool:
	# Zmiana profilu ponawia zapis, jeśli od ostatniego sukcesu upłynął czas.
	if not u.save_game():
		blocked_until = Time.get_ticks_msec() + RETRY_MS
		return false
	checkpoint = 0
	return true

func _add(u, ms: int) -> void:
	if ms <= 0:
		return
	var d = progress(u.s)
	if d.taken >= MINUTES.size():
		return
	d.ms = mini(LIMIT_MS, d.ms + ms)
	checkpoint += ms
	if Time.get_ticks_msec() < blocked_until:
		return
	if d.ms < MINUTES[d.taken] * 60000:
		if checkpoint >= 60000:
			_persist(u)
		return

	# Cofamy tylko nagrodę. Próg czasu zostaje osiągnięty także po błędzie.
	var previous = u.s.duplicate(true)
	var id = kind(random.randi_range(0, 99))
	Loot.grant(u.s, id)
	d.taken += 1
	if not _persist(u):
		u.s = previous
		return
	u.drop_notice(id, d.taken)

# Taką samą skalę pokazują skrót w warsztacie i zegar w ładowni.
static func segment(d:Dictionary,i:int)->float:
	var a=MINUTES[i-1] if i>0 else 0
	return clampf((d.ms/60000.-a)/(MINUTES[i]-a),0.,1.)

static func remaining_seconds(d: Dictionary) -> int:
	if d.taken >= MINUTES.size():
		return 0
	return maxi(0, MINUTES[d.taken] * 60 - floori(d.ms / 1000.0))

static func remaining(d:Dictionary)->String:
	if d.taken>=MINUTES.size():return ""
	var seconds=remaining_seconds(d)
	return "%02d:%02d"%[floori(seconds/60.),seconds%60]
