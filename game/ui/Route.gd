extends RefCounted

## Jeden opis najbliższego celu dla strzałki startu, warsztatu i wyprawy.
const World = preload("res://world/World.gd")
const Enemies = preload("res://enemies/Enemies.gd")
const EnemyRoster = preload("res://enemies/EnemyRoster.gd")

static func known(s: Dictionary, i: int) -> bool:
	# Nazwa celu pojawia się, gdy rekord mieści się w zasięgu jego karty.
	var route = Enemies.route(s.act)
	var beaten = EnemyRoster.beaten(s)
	var best = s.record if s.act == 1 else s.polar
	if i < beaten:return true
	if i != beaten or i >= route.size() or best <= 0:return false
	return best >= route[i].x-Enemies.radar_distance(route[i])

static func goal(u) -> Dictionary:
	var s: Dictionary = u.s
	var target: Dictionary = u.target()
	if not target.is_empty():
		var seen = target.index == 7 or known(s,EnemyRoster.beaten(s))
		return {"name":target.name if seen else "Nieznany cel", "x":target.x, "foe":target, "known":seen}
	if s.act == 1:
		if s.oasis_done:return {"name":"Wolny lot", "x":maxi(World.OASIS,ceili(s.record)), "foe":{}, "known":true}
		return {"name":"Oaza", "x":World.OASIS, "foe":{}, "known":true}
	for i in World.SOUTH_STOPS.size():
		if s.polar < World.SOUTH_STOPS[i]:
			return {"name":World.SOUTH_NAMES[i], "x":World.SOUTH_STOPS[i], "foe":{}, "known":true}
	return {"name":"Wolny lot", "x":ceili(s.polar), "foe":{}, "known":true}
