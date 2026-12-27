extends RefCounted

## Jeden opis najbliższego celu dla strzałki startu, warsztatu i wyprawy.
const World = preload("res://world/World.gd")
const Enemies = preload("res://enemies/Enemies.gd")

static func known(s: Dictionary, i: int) -> bool:
	# Nazwa celu pojawia się, gdy rekord mieści się w zasięgu jego karty.
	if i < s.cleared:return true
	if i != s.cleared or i >= Enemies.FOES.size() or s.record <= 0:return false
	return s.record >= Enemies.FOES[i].x-Enemies.radar_distance(Enemies.FOES[i])

static func goal(u) -> Dictionary:
	var s: Dictionary = u.s
	var target: Dictionary = u.target()
	if not target.is_empty():
		var seen = s.act == 2 or known(s,s.cleared)
		return {"name":target.name if seen else "Nieznany cel", "x":target.x, "foe":target, "known":seen}
	if s.act == 1:
		if s.oasis_done:return {"name":"Wolny lot", "x":maxi(World.OASIS,ceili(s.record)), "foe":{}, "known":true}
		return {"name":"Oaza", "x":World.OASIS, "foe":{}, "known":true}
	for i in World.SOUTH_STOPS.size():
		if s.polar < World.SOUTH_STOPS[i]:
			return {"name":World.SOUTH_NAMES[i], "x":World.SOUTH_STOPS[i], "foe":{}, "known":true}
	return {"name":"Wolny lot", "x":ceili(s.polar), "foe":{}, "known":true}
