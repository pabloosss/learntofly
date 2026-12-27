extends RefCounted

const World = preload("res://world/World.gd")
const Enemies = preload("res://enemies/Enemies.gd")

## Dobiera cele kampanii, serii i polowania. Pokonane cele wracają
## wyłącznie na bieżący lot, bez zmiany zapisu i bez kolejnej nagrody.
const Collision = preload("res://physics/BossCollision.gd")
const PASS_MARGIN_M = 38.0

var _return_count = 0


static func campaign_target(state) -> Dictionary:
	if state.act != 1 or state.cleared >= Enemies.FOES.size():
		return {}
	var foe = Enemies.FOES[state.cleared].duplicate()
	foe.full_power = foe.power
	foe.power = maxi(1, foe.power - state.get("damage", 0))
	return foe


func setup(f: Dictionary, state, active: Dictionary, duel: bool, series: bool) -> void:
	f.duel = duel
	f.series = series and not duel
	f.act = 1 if f.series else state.act
	f.foes = []
	f.next = 0
	_return_count = 0
	if not duel:
		if f.act == 1:
			f.foes = Enemies.FOES.duplicate()
			if not f.series:
				f.next = state.cleared
				_return_count = f.next
				if f.next < f.foes.size():
					f.foes[f.next] = campaign_target(state)
		elif not active.is_empty():
			f.foes.append(active)
	advance_returning(f, 0)


func advance_returning(f: Dictionary, index: int) -> void:
	f.revisit = {}
	if index < _return_count:
		f.revisit = Enemies.FOES[index].duplicate()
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
		advance_returning(f, foe.index + 1)
	return {}
