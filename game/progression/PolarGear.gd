extends RefCounted

const Catalog = preload("res://progression/Catalog.gd")

## Ten sam identyfikator oznacza ten sam punkt mocowania w atlasie.
## Oddzielny katalog chroni ceny kampanii na farmie i trybów budżetowych.
# Indeksy 0–12 mają właścicieli w starszych zapisach. Nowe modele zawsze na końcu.
const MODULE_COUNT=9
const EXTRA=[
	{"id":"winglets","name":"Stateczniki","art":"winglets","price":1580,"type":"gadżet",
		"info":"Opór powietrza −18%","desc":"Mniej tracisz po wyłączeniu dopalacza. Dobre do długiego szybowania.",
		"mass":1.0,"loss":0,"flat":0,"factors":{"drag":.82}},
	{"id":"thermal","name":"Balon termiczny","art":"thermal","price":4950,"type":"gadżet",
		"info":"Nośność +30%  ·  prędkość −8%","desc":"Zostań dłużej w powietrzu kosztem wolniejszego startu i niższego limitu prędkości.",
		"mass":1.0,"loss":0,"flat":0,"factors":{"lift":1.30,"speed":.92}},
	{"id":"nitro","name":"Wtrysk nitro","art":"nitro","price":3820,"type":"gadżet",
		"info":"Ciąg +28%  ·  paliwo −12%","desc":"Mocne, krótkie przyspieszenie. Potrzebujesz dopalacza. Mniejszy zapas zasila też wirnik.",
		"mass":1.0,"loss":0,"flat":0,"factors":{"thrust":1.28,"fuel":.88}},
	{"id":"dewar","name":"Bak kriogeniczny","art":"dewar","price":9350,"type":"gadżet",
		"info":"Paliwo +55%  ·  opór +6%","desc":"Więcej paliwa do silnika i wirnika. Ciężka izolacja zwiększa opór podczas lotu.",
		"mass":1.0,"loss":0,"flat":0,"factors":{"fuel":1.55,"drag":1.06}},
	{"id":"harpoon","name":"Harpun","art":"harpoon","price":19700,"type":"gadżet",
		"info":"+260 siły raz  ·  lot −6%","desc":"Wzmacnia pierwsze uderzenie w aktywny cel. Wraca na hak w kolejnym locie.",
		"mass":1.0,"loss":6,"flat":260},
	{"id":"ram","name":"Taran lodowy","art":"ram","price":14600,"type":"ładunek",
		"info":"Siła ×2,25  ·  lot −12%","desc":"Stalowy klin na serię zderzeń. Uderza wielokrotnie, a ciąży mniej niż silnik traktora.",
		"mass":2.25,"loss":12,"flat":0}
]
static var KIT: Array = build()

static func build() -> Array:
	var result = Catalog.KIT.duplicate(true)
	for group in result:
		for item in group:
			item.price = roundi(item.price * 1.3 / 5.0) * 5
	result[0][0].merge({"name":"Deska surfingowa","info":"+5 km/h  ·  automat","launch":5,
		"desc":"Pożyczona z plaży. Wosk na spodzie daje rozpęd na pierwsze loty."},true)
	result[1][0].merge({"name":"Liść palmowy","info":"+1,5 s  ·  limit 87 km/h","glide":1.2,"cap":87,
		"desc":"Lekki żagiel z oazy. Stuknij A albo D, żeby ustawić dziób."},true)
	result[2][1].merge({"name":"Syfon kokosowy","info":"Dozuj  ·  +18/s przez 2,8 s","thrust":18,"capacity":2.8,
		"desc":"Trzymaj spację, żeby wycisnąć ciąg z kokosa."},true)
	result[3][1].merge({"name":"Sieć muszelek","info":"Siła ×1,18  ·  lot −2%","mass":1.18,"loss":2,
		"desc":"Zebrane na plaży. Lekki balast na pierwsze polowanie."},true)
	result[3].append_array(EXTRA)
	return result

static func available(s: Dictionary, item: Dictionary) -> bool:
	return s.get("act",1)!=2 or item.id in s.owned or item.id in s.lab.plans

static func module_key(id: String, n: int) -> String:
	return id + "/" + str(n)

static func mask(s: Dictionary, id: String) -> int:
	var bits = 0
	for i in MODULE_COUNT:
		if module_key(id,i) in s.lab.fitted:bits |= 1 << i
	return bits
