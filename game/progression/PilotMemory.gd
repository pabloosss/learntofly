extends RefCounted

## Informacje dla mimiki. Nigdy nie wchodzą do statystyk lotu ani nagród.
static func record(s:Dictionary,result:Dictionary,contact:Dictionary,beaten:Array):
	var journal=s.get("pilot",{"fear":{},"flights":[]})
	for name in beaten:journal.fear.erase(name)
	var name=""
	var feeling="land" if result.soft else "crash"
	if result.won or result.new_record or result.boss:feeling="win"
	elif result.depth>0:feeling="shake"
	elif result.spins>=2:feeling="dizzy"
	if not contact.is_empty() and not contact.broken:
		name=contact.foe.name
		journal.fear[name]=mini(5,journal.fear.get(name,0)+1)
		feeling="straw" if name=="Pan Słoma" else ("fear" if journal.fear[name]>=2 else "crash")
	journal.flights.push_front({"act":s.act,"day":s.day,"foe":name,"gesture":feeling})
	journal.flights.resize(mini(4,journal.flights.size()))
	s.pilot=journal

static func recall(s:Dictionary)->String:
	for entry in s.get("pilot",{}).get("flights",[]):
		if entry.act==s.act and entry.day==s.day-1:return entry.gesture
	return ""

static func valid(data)->bool:
	if not data is Dictionary or not data.get("fear") is Dictionary or not data.get("flights") is Array:return false
	if data.flights.size()>4:return false
	for name in data.fear:
		if not name is String or not data.fear[name] is int or data.fear[name] not in range(1,6):return false
	for row in data.flights:
		if not row is Dictionary or row.get("act") not in [1,2] or not row.get("day") is int or not row.get("foe") is String:return false
		if row.get("gesture") not in ["crash","land","win","shake","dizzy","straw","fear"]:return false
	return true
