extends "res://progression/LootCatalog.gd"

## Magazyn offline. Nie przyjmuje identyfikatorów instancji Steam.
static func bound(s:Dictionary,id:String) -> int:
	return s.closet.bound.get(id,0)

static func count(s:Dictionary,id:String) -> int:
	if id=="heart":return s.hearts
	return s.closet.stock.get(id,0)

static func equipped(s:Dictionary,id:String) -> bool:
	return id in s.closet.active or s.closet.wear==id

static func available(s:Dictionary,id:String) -> int:
	return maxi(0,count(s,id)-int(equipped(s,id)))

static func seen(s:Dictionary,id:String):
	s.closet.fresh.erase(id)

static func grant(s:Dictionary,id:String,n:int=1,mark=true,personal=false):
	if n<=0 or info(id).is_empty() or id=="heart":return
	s.closet.stock[id]=count(s,id)+n
	if personal:s.closet.bound[id]=bound(s,id)+n
	if mark:
		s.closet.fresh.erase(id)
		s.closet.fresh.append(id)
		s.closet.order.erase(id)
		s.closet.order.append(id)
	if info(id).kind=="chest":s.chests+=n
	if id in LEGACY and count(s,id) == n:
		_sync(s)

static func reward(s:Dictionary,id:String):
	grant(s,id,1,true,true)

static func setup(s:Dictionary):
	_init_catalog()
	if not s.has("closet"):
		var remaining=s.chests
		s.chests=0
		s.closet={"stock":{},"active":[],"wear":"c"+str(s.skin),"fresh":[],"order":[],"awards":[],"records":{}}
		for n in s.relics.duplicate():
			if n<0 or n>=5:continue
			grant(s,LEGACY[n],1,false)
			if not LEGACY[n] in s.closet.active:s.closet.active.append(LEGACY[n])
		for n in s.skins:grant(s,"c"+str(n),1,false)
		grant(s,"b0",remaining,false)
	# Zapis v30 nie niósł informacji o pochodzeniu przedmiotów.
	if not s.closet.has("bound"):s.closet.bound=s.closet.stock.duplicate()
	# Licznik sumaryczny dla starej tabliczki warsztatu.
	s.chests=0
	for id in items(2):s.chests+=count(s,id)
	if count(s,"c0")==0:grant(s,"c0",1,false)
	var valid=[]
	for id in s.closet.active:
		if id in groups[0] and count(s,id)>0 and id not in valid and valid.size()<5:valid.append(id)
	s.closet.active=valid
	if s.closet.wear not in groups[1] or count(s,s.closet.wear)==0:s.closet.wear="c0"
	_sync(s)

static func _sync(s:Dictionary):
	s.skin=s.closet.wear.substr(1).to_int() if s.closet.wear.begins_with("c") else 0
	s.relics=[]
	for i in LEGACY.size():
		if count(s,LEGACY[i])>0:s.relics.append(i)

static func toggle(s:Dictionary,id:String) -> String:
	if count(s,id)<=0:return "Brak przedmiotu w ekwipunku."
	var bag=s.closet
	match info(id).get("kind",""):
		"skin":bag.wear="c0" if bag.wear==id else id
		"relic":
			if id in bag.active:bag.active.erase(id)
			elif bag.active.size()>=5:return "Zdejmij jeden z pięciu aktywnych reliktów."
			else:bag.active.append(id)
		_:return "Tego przedmiotu nie można założyć."
	seen(s,id)
	_sync(s)
	return ""

static func _consume(s:Dictionary,id:String,n:int):
	# W mieszanym stosie najpierw zużywamy sztuki przypisane do profilu.
	var remaining=bound(s,id)-n
	if remaining>0:s.closet.bound[id]=remaining
	else:s.closet.bound.erase(id)
	var left=count(s,id)-n
	if left>0:s.closet.stock[id]=left
	else:
		s.closet.stock.erase(id)
		s.closet.order.erase(id)
		seen(s,id)
		s.closet.active.erase(id)
		if s.closet.wear==id:s.closet.wear="c0"
	if info(id).kind=="chest":s.chests-=n
	if left == 0 and id in LEGACY:
		_sync(s)

# Osobny generator dla lokalnych nagród. Dekoracje taśmy, dźwięki
# i liczba wyrenderowanych klatek nie zużywają losów z tej puli.
static var _rewards=RandomNumberGenerator.new()
const RECENT=8

static func _roll(table: Array) -> int:
	return ticket_rank(table, _rewards.randi_range(1, TICKETS))

static func preferred_box(s:Dictionary,subset:Dictionary={}) -> String:
	for id in ["festive","gold","silver","wood"]+items(2):
		if (subset.is_empty() or subset.has(id)) and count(s,id)>0:return id
	return "wood"

static func unseal(s:Dictionary,id:String) -> Dictionary:
	if id not in items(2) or count(s,id)<=0:return {}
	var collections=sets_for(id)
	if collections.is_empty():return {}
	# Sto procent na jeden relikt. Drugi, niezależny los daje strój
	# w 100 przypadkach na 10 000. Motyw wybieramy osobno dla obu.
	var rank=_roll(weights(id))
	var extra=_roll(EXTRA)
	var theme=collections[_rewards.randi_range(0,collections.size()-1)]
	var prizes=["r%d%d"%[theme,rank]]
	if extra>=0:
		var skin_theme=collections[_rewards.randi_range(0,collections.size()-1)]
		prizes.append("s%02d"%(skin_theme*4+extra))
	var personal=bound(s,id)>0
	var fresh=prizes.filter(func(prize):return count(s,prize)==0)
	_consume(s,id,1)
	s.opened+=1
	for prize in prizes:grant(s,prize,1,true,personal)
	var outcome={"source":id,"prizes":prizes,"rank":rank,"bound":personal,"new_items":fresh}
	var history:Array=s.closet.get("history",[])
	history.push_front(outcome.duplicate(true))
	history.resize(mini(RECENT,history.size()))
	s.closet.history=history
	return outcome

static func melt(s:Dictionary,picks:Dictionary) -> Dictionary:
	var tier=-1
	var total=0
	for id in picks:
		var n=picks[id]
		if not id is String or id not in items(0) or not n is int or n<1 or n>10 or n>available(s,id):return {}
		var rank=info(id).rank
		if rank==5 or (tier!=-1 and tier!=rank):return {}
		tier=rank
		total+=n
	if total!=10:return {}
	var personal=picks.keys().any(func(id):return bound(s,id)>0)
	for id in picks:_consume(s,id,picks[id])
	var prizes=[]
	if _rewards.randi_range(0, 1) == 1:
		var eligible = ranks[tier + 1]
		prizes.append(eligible[_rewards.randi_range(0, eligible.size() - 1)])
		grant(s,prizes[0],1,true,personal)
	return {"source":"forge","prizes":prizes,"rank":tier+1,"bound":personal}

static func effects(active:Array,out:Dictionary):
	for id in active:
		var row=info(id)
		var k=row.stat
		if k in ["lift","power","speed","fuel","pay"]:out[k]+=row.value/100.0
		elif k in ["drag","gravity"]:out[k]=out.get(k,1.0)*(1.0-row.value/100.0)
		elif k=="thrust":out[k]=out.get(k,1.0)+row.value/100.0
		elif k=="bounce":out[k]=out.get(k,0)+row.value

static func extra_pay(s:Dictionary,r:Dictionary,active:Array) -> int:
	var units={"alt":floori(r.altitude/100.0),"flip":r.get("spins",0),"skip":r.get("skips",0),
		"hit":r.get("hits",0),"record":int(r.get("new_record",false)),
		"dry":int(r.distance>=500 and not r.get("boosted",false)),
		"reserve":int(r.distance>=1000 and r.fuel>=.25 and s.gear[2]!=0)}
	var cash=0
	for id in active:
		var row=info(id)
		cash+=units.get(row.stat,0)*row.value
	return cash

static func milestone(s:Dictionary,medals:int,challenges:int) -> int:
	if s.badges.size()>medals:reward(s,"silver")
	if s.trials.size()>challenges:reward(s,"wood")
	return int(s.badges.size()>medals)+int(s.trials.size()>challenges)

static func event(s:Dictionary,key:String,tournament=false) -> bool:
	# Bilety wyłącznie do lokalnych wydarzeń. Zewnętrzny grant obsługuje serwer.
	if key.is_empty() or key in s.closet.awards:return false
	s.closet.awards.append(key)
	reward(s,"gold" if tournament else (SEASON if season_active() else "silver"))
	return true

static func settle(s:Dictionary,r:Dictionary) -> int:
	var before=s.chests
	if r.boss:reward(s,"gold")
	elif r.get("hits",0)>0:reward(s,"silver")
	if r.distance>=1000:event(s,"week-"+str(week()))
	if r.get("new_record",false) and r.altitude>=1000:reward(s,"gold")
	return s.chests-before

static func week() -> int:
	return floori((Time.get_unix_time_from_system()+259200.0)/604800.0)
