extends RefCounted

## Tylko zawartość warsztatu zmienia się przy podróży. Rekordy są w record
## i polar, wspólny dziennik pilota pozostaje na najwyższym poziomie zapisu.
const LOCAL = ["day","cash","gear","levels","owned","best","ramp_angle"]
const DISTANCES = [250,900,2400,4200,9000,15000,24000,30000,36000]
const MODULES = [8,24,60,120,200]
const BASE = [
	["Katapulta", "Prędkość", "speed", 0.04, "board"],
	["Tunel", "Nośność", "lift", 0.05, "kite"],
	["Rafineria", "Paliwo", "fuel", 0.06, "rocket"],
	["Kuźnia", "Siła uderzenia", "power", 0.08, "tank"],
	["Poczta", "Zarobki", "pay", 0.07, "crate"],
	["Laboratorium", "PN w Akcie II", "pn", 0.15, "light"]
]

static func camp(s: Dictionary) -> Dictionary:
	var data = {}
	for key in LOCAL:
		data[key] = s[key]
	return data

static func travel(s: Dictionary, target: int) -> void:
	if not s.oasis_done or target == s.act or target not in [1,2]:return
	var next: Dictionary = s.other_camp
	s.other_camp = camp(s)
	for key in LOCAL:
		s[key] = next[key]
	s.act = target
	s.epilogue = false

static func setup(s: Dictionary, fresh: Dictionary) -> void:
	if s.has("other_camp"):return
	s.other_camp = camp(fresh)
	s.oasis_done = s.act == 2 or s.journey.get("oasis",0) > 0
	s.lab = {"pn":{}, "free":0, "plans":[], "fitted":[]}
	s.base_levels = [0,0,0,0,0,0]
	if s.act == 2:
		# Do v27 oba akty korzystały z jednej kasy. Zostaw ją ze sprzętem
		# na farmie. Zachowaj też dawny wynik z mnożnikiem poza nową trasą.
		s.old_polar = s.polar
		s.old_finished = s.finished
		s.polar = 0.0
		s.act = 1
		s.epilogue = true
		s.finished = false
		s.best[0]=s.record
		s.oasis_done = true
		s.boss_id = -1
		s.contract = -1

static func prestige(s: Dictionary) -> int:
	if not s.finished:return 0
	return 1 + int(s.polar >= 30000) + int(s.polar >= 36000)

static func earned(s: Dictionary) -> int:
	var total = int(s.oasis_done)
	for mark in DISTANCES:
		if s.polar >= mark:total += 1
	for goal in MODULES:
		if s.lab.fitted.size() >= goal:total += 1
	for k in range(3):
		if s.kills[k] > 0:total += 1
	return total

static func stars(s: Dictionary) -> int:
	var count = earned(s)
	for n in s.base_levels:count -= n
	return count

static func expand(u, index: int) -> void:
	var s: Dictionary = u.s
	if index < 0 or index >= BASE.size():return
	if not s.oasis_done or u.page!="base" or s.base_levels[index]>=3:return
	if stars(s)<1:
		u.note("Zdobądź gwiazdkę za dystans, moduły lub polowanie.")
		return
	var before = s.duplicate(true)
	s.base_levels[index]+=1
	if not u._commit_change(before):return
	u.sound("buy")
	u.go("base")

static func effects(s: Dictionary, mods: Dictionary) -> void:
	if not s.get("oasis_done",false):return
	for i in 5:
		mods[BASE[i][2]] += s.base_levels[i] * BASE[i][3]
	mods.pay += prestige(s) * 0.05
