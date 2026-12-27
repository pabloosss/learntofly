extends RefCounted

## Podczas rysowania używamy dwóch ostatnich kroków fizyki.
## Próbki przechowują własne liczby. Dane zagnieżdżone (sprzęt i partner)
## są podmieniane w całości przez symulację przy każdej zmianie.
const World = preload("res://world/World.gd")
const TWEEN_KEYS = ["t", "ramp", "y", "vx", "vy", "speed"]

var earlier: Dictionary = {}
var latest: Dictionary = {}
var drawn_fraction := -1.0

func record(state: Dictionary) -> void:
	earlier = latest
	latest = state.duplicate()
	drawn_fraction = -1.0


func freeze() -> Dictionary:
	earlier = {}
	return latest


# Godot potrafi poprosić o drugie rysowanie tej samej próbki fizyki.
# Pominięcie powtórki oszczędza kopiowanie stanu i zapobiega cofaniu czasu.
func advance(fraction: float) -> bool:
	if earlier.is_empty() or fraction <= drawn_fraction:
		return false
	drawn_fraction = fraction
	return true


func sample_at(fraction: float) -> Dictionary:
	if earlier.is_empty():
		return latest
	if latest.over and earlier.over:
		var ending = latest.duplicate()
		ending.crash = lerpf(earlier.crash, latest.crash, fraction)
		return ending
	# Przy uderzeniu, wodowaniu lub lądowaniu pokazujemy rzeczywisty stan.
	if latest.over or latest.next != earlier.next or latest.soft != earlier.soft or latest.submerged != earlier.submerged:
		return latest
	if not latest.contact.is_empty() and latest.contact.at > earlier.t:
		return latest
	var sample = latest.duplicate()
	for key in TWEEN_KEYS:
		sample[key] = lerpf(earlier[key], latest[key], fraction)
	# Licznik przyspiesza dopiero za oazą. Oba loty interpolujemy w metrach
	# trasy, także podczas powrotu do pierwszego aktu.
	var rate = latest.scale_dist
	var a = World.track_m(earlier.x, rate)
	var b = World.track_m(latest.x, rate)
	sample.x = World.map_m(lerpf(a, b, fraction), rate)
	sample.angle = lerp_angle(earlier.angle, latest.angle, fraction)
	if not latest.companions.is_empty() and not earlier.companions.is_empty():
		var from = earlier.companions[0]
		var to = latest.companions[0]
		var guest = to.duplicate()
		guest.m = lerpf(from.m, to.m, fraction)
		guest.x = World.map_m(guest.m, rate)
		guest.y = lerpf(from.y, to.y, fraction)
		guest.angle = lerp_angle(from.angle, to.angle, fraction)
		sample.companions = [guest]
	return sample
