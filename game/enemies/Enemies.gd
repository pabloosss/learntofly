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

# Trasa Aktu II. Cele pokonuje się po kolei, tak jak na farmie. Polowanie na morsa
# jest osobnym lotem bez nich. Numer celu wskazuje też plik ilustracji.
# size to wysokość sylwetki w pikselach świata, radar to minimalny zasięg karty.
const POLAR = [
	{"index":10, "name":"Zamek z piasku", "x":500, "h":120, "power":110, "cash":250, "xp":40, "bp":10, "size":900, "radar":420, "biome":"Plaża"},
	{"index":11, "name":"Wrak statku", "x":1900, "h":180, "power":200, "cash":900, "xp":120, "bp":15, "size":900, "radar":900, "biome":"Ocean"},
	{"index":12, "name":"Platforma wiertnicza", "x":3200, "h":260, "power":320, "cash":2200, "xp":250, "bp":20, "size":900, "radar":1300, "biome":"Ocean"},
	{"index":13, "name":"Góra lodowa", "x":6800, "h":360, "power":480, "cash":5000, "xp":500, "bp":30, "size":940, "radar":2000, "biome":"Kry lodowe"},
	{"index":14, "name":"Stacja polarna", "x":12200, "h":520, "power":650, "cash":10000, "xp":1000, "bp":40, "size":960, "radar":2600, "biome":"Fiordy"},
	{"index":15, "name":"Lodowa twierdza", "x":21000, "h":1400, "power":900, "cash":25000, "xp":2500, "bp":100, "size":1000, "radar":3200, "biome":"Lodowiec"}
]

static func route(act: int) -> Array:
	return POLAR if act == 2 else FOES

# Minimalny poziomy zasięg karty z siłą i pułapem. Rosnące odległości między celami
# pozwalają przygotować nurkowanie także na późniejszych etapach.
static func radar_distance(foe):
	if foe.has("radar"):return foe.radar
	if foe.index==7:return minf(3200,foe.x*.8+300)
	return [400,620,890,1250,1800,2300,3000][foe.index]
