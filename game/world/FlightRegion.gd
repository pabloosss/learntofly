extends RefCounted

## Mieszanie krain zależy wyłącznie od aktu i położenia na trasie w metrach.
## Niebo i wszystkie warstwy tła odczytują ten sam wynik dla danej klatki.
const World = preload("res://world/World.gd")
var polar := 0.0
var sea := 0.0
var desert := 0.0
var oasis := 0.0


func sample(act: int, m: float) -> String:
	var coast := World.water_start(act)
	var shore := World.water_end(act)
	if act == 2:
		# Oazę i lód oddziela jeden ocean, również w locie powrotnym.
		polar = smoothstep(coast + 250, shore + 270, m)
		sea = smoothstep(coast - 350, coast + 90, m) - smoothstep(shore - 150, shore + 220, m)
		oasis = 1.0 - smoothstep(220, coast - 110, m)
		desert = 1.0 - smoothstep(280, coast + 90, m)
		var zone := "Oaza" if m < coast - 260 else "Plaża"
		for i in World.SOUTH_STOPS.size():
			if m < World.SOUTH_STOPS[i]:
				break
			zone = "Ocean Południowy" if i == 0 else World.SOUTH_NAMES[i]
		return zone

	var p := m / float(World.OASIS)
	polar = 0.0
	oasis = smoothstep(0.971, 0.998, p)
	desert = smoothstep(0.703, 0.807, p)
	sea = smoothstep(coast - 365, coast + 90, m) - smoothstep(shore - 90, shore + 365, m)
	if p > 0.978: return "Oaza"
	if p > 0.774: return "Pustynia"
	if m >= shore: return "Klify"
	if m > coast: return "Morze"
	if p > 0.273: return "Wybrzeże"
	if p > 0.148: return "Lasy"
	if p > 0.081: return "Pola wiatraków"
	return "Łąki"
