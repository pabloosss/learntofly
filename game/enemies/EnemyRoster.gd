extends RefCounted

const World = preload("res://world/World.gd")
const Enemies = preload("res://enemies/Enemies.gd")

## Dobiera cele kampanii, serii i polowania. Pokonane cele wracają
## wyłącznie na bieżący lot, bez zmiany zapisu i bez kolejnej nagrody.
const Collision = preload("res://physics/BossCollision.gd")
const PASS_MARGIN_M = 38.0

var _return_count = 0
var _route: Array = []
var _returned = 0


static func campaign_target(state) -> Dictionary:
	var route = Enemies.route(state.act)
	var index = beaten(state)
	if index >= route.size():
		return {}
	var foe = route[index].duplicate()
	foe.full_power = foe.power
	foe.power = maxi(1, foe.power - state.get("damage" if state.act == 1 else "south_damage", 0))
	return foe


# Każdy akt liczy pokonane cele osobno. Zapisy sprzed v40 nie mają pola south.
static func beaten(state) -> int:
	return state.cleared if state.act == 1 else state.get("south", 0)


func setup(f: Dictionary, state, active: Dictionary, duel: bool, series: bool) -> void:
	f.duel = duel
	f.series = series and not duel
	f.act = 1 if f.series else state.act
	f.foes = []
	f.next = 0
	# Wybrany mors zastępuje cele trasy na czas jednego lotu.
	f.hunt = f.act == 2 and not duel and not active.is_empty()
	_route = Enemies.route(f.act)
	_return_count = 0
	if not duel:
		if not f.hunt:
			f.foes = _route.duplicate()
			if not f.series:
				f.next = beaten(state)
				_return_count = f.next
				if f.next < f.foes.size():
					f.foes[f.next] = campaign_target(state)
		else:
			f.foes.append(active)
	_returned = -1
	advance_returning(f)


func advance_returning(f: Dictionary) -> void:
	f.revisit = {}
	_returned += 1
	if _returned < _return_count:
		f.revisit = _route[_returned].duplicate()
		f.revisit.returning = true


static func current(f: Dictionary) -> Dictionary:
	return f.foes[f.next] if f.next >= 0 and f.next < f.foes.size() else {}


# Portret, spojrzenie pilota i renderowany przeciwnik obserwują ten sam cel.
# Cel powracający nie przejmuje asysty lotu od celu kampanii.
static func visible_target(f: Dictionary) -> Dictionary:
	return f.revisit if not f.revisit.is_empty() else current(f)


func check_returning(f: Dictionary, x: float, y: float, angle: float, dt: float) -> Dictionary:
	if f.revisit.is_empty():
		return {}
	var foe = f.revisit
	if not f.submerged:
		var hit = Collision.crossing(foe, x, y, angle, f, dt)
		if not hit.is_empty():
			return hit
	if World.distance_m(f.x, foe.x, f.scale_dist) >= PASS_MARGIN_M:
		advance_returning(f)
	return {}
