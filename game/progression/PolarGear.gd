extends RefCounted

const Catalog = preload("res://progression/Catalog.gd")

## Ten sam identyfikator oznacza ten sam punkt mocowania w atlasie.
## Oddzielny katalog chroni ceny kampanii na farmie i trybów budżetowych.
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
	return result

static func available(s: Dictionary, item: Dictionary) -> bool:
	return s.get("act",1)!=2 or item.id in s.owned or item.id in s.lab.plans

static func module_key(id: String, n: int) -> String:
	return id + "/" + str(n)

static func mask(s: Dictionary, id: String) -> int:
	var bits = 0
	for i in 4:
		if module_key(id,i) in s.lab.fitted:bits |= 1 << i
	return bits
