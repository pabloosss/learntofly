extends RefCounted

const World = preload("res://world/World.gd")

## Stałe parametry celów. Stan obrażeń konkretnego gracza przechowuje EnemyRoster.
const FOES = [
	{"index": 0, "name": "Pan Słoma", "x": 400, "h": 40, "power": 80, "cash": 75, "xp": 25, "bp": 5, "biome": "Farma i łąki"},
	{"index": 1, "name": "Don Śmigło", "x": 720, "h": 48, "power": 120, "cash": 150, "xp": 50, "bp": 10, "biome": "Wietrzne wzgórza"},
	{"index": 2, "name": "Dziad Borowy", "x": 1100, "h": 88, "power": 160, "cash": 350, "xp": 100, "bp": 15, "biome": "Las"},
	{"index": 3, "name": "Kapitan Mewa", "x": 1850, "h": 160, "power": 220, "cash": 1000, "xp": 200, "bp": 25, "biome": "Wybrzeże"},
	{"index": 4, "name": "Kraken", "x": 2950, "h": 300, "power": 280, "cash": 2500, "xp": 400, "bp": 50, "biome": "Morze"},
	{"index": 5, "name": "Baron Głaz", "x": 4300, "h": 480, "power": 340, "cash": 5000, "xp": 750, "bp": 75, "biome": "Skaliste klify"},
	{"index": 6, "name": "Faraon Piachu", "x": 5800, "h": 1400, "power": 400, "cash": 15000, "xp": 1500, "bp": 150, "biome": "Pustynia"}
]

# Wspólny numer 7 określa rozmiar i podstawę na lodzie. Każdy mors ma własny rysunek.
const BOSSES = [
	{"name":"Pan Wąs", "art_id":7, "x":World.ICE_SHORE + 600, "h": 620, "power":220, "index":7, "biome":"Kry lodowe", "cash":600, "xp":60, "bp":0},
	{"name":"Baron Kieł", "art_id":8, "x":World.FJORDS + 600, "h": 600, "power":320, "index":7, "biome":"Fiordy", "cash":1150, "xp":115, "bp":0},
	{"name":"Król Lodowca", "art_id":9, "x":World.GLACIER + 600, "h": 560, "power":450, "index":7, "biome":"Lodowiec", "cash":2000, "xp":200, "bp":0}
]

# Minimalny poziomy zasięg karty z siłą i pułapem. Rosnące odległości między celami
# pozwalają przygotować nurkowanie także na późniejszych etapach.
static func radar_distance(foe):
	if foe.index==7:return minf(3200,foe.x*.8+300)
	return [400,620,890,1250,1800,2300,3000][foe.index]
