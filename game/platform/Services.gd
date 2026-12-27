extends RefCounted

## Most do usług wydawcy. Domyślna wersja jest w całości lokalna.
## Żadna operacja sieciowa nie przyjmuje stanu zapisu ani lokalnych nagród.
signal refreshed
const Loot=preload("res://progression/Loot.gd")
const PACKS=[1,5,10]
const COST={"wood":199,"silver":399,"gold":799}
const BILLING=["steam_microtxn","google_play"]
var provider
var _instances={}
var _worn=[]
var _revision=-1
var _account=""
var _match=false

func attach(service):
	provider=service
	_instances.clear()
	_worn.clear()
	_revision=-1
	_account=""
	if is_instance_valid(provider):_account=provider.user_id()
	refreshed.emit()

func ready_for(feature:String) -> bool:
	return is_instance_valid(provider) and not _account.is_empty() and _account==provider.user_id() and provider.supports(feature)

func social_ready() -> bool:
	return ready_for("friends")

func official() -> bool:
	return _match or (ready_for("tournament") and provider.official_match())

func begin_flight():
	_match=false
	_match=official()

func participation_ticket() -> String:
	if official() and ready_for("tournament") and provider.has_method("participation_ticket"):
		return provider.participation_ticket()
	return ""

func end_flight():
	_match=false

func friends(act:int) -> Array:
	if not social_ready():return []
	return provider.friends(act)

func ranking(tab:int,act:int) -> Array:
	if tab not in [1,2,3] or not ready_for("leaderboards"):return []
	var period=Loot.week() if tab==3 else 0
	return provider.ranking(act,["","global","friends","weekly"][tab],period)

func submit(act:int,summary:Dictionary):
	if ready_for("leaderboards"):provider.submit_run(act,summary.duplicate(true))

func quote(id:String,pack:int) -> Dictionary:
	if not COST.has(id) or pack not in PACKS:return {}
	return {"sku":"coop."+id+"."+str(pack),"id":id,"count":pack,"currency":"PLN",
		"amount":COST[id]*pack,"test":true,"odds_version":2}

func simulate(s:Dictionary,order:Dictionary) -> bool:
	if order.is_empty() or order!=quote(order.get("id",""),order.get("count",0)):return false
	Loot.grant(s,order.id,order.count)
	return true

func checkout_policy(store:String) -> Dictionary:
	# Zamknięte także po zainstalowaniu adaptera. Wymaga oddzielnego wydania.
	return {"allowed":false,"known":store in BILLING,"random_items":true,"requires_age_review":true,
		"requires_regional_consent":true,"requires_live_quote":true,"requires_server_receipt":true}

func replace_inventory(account:String,revision:int,rows:Array,equipped_ids:Array) -> bool:
	# Wyłącznie pełna migawka z autorytatywnej usługi, nigdy z pliku .sav.
	if not ready_for("inventory") or account!=_account or revision<=_revision:return false
	var next={}
	for row in rows:
		if not row is Dictionary or not row.get("instance") is String or row.instance=="" or next.has(row.instance):return false
		if not row.get("quantity") is int or row.quantity<1 or Loot.info(row.get("def","")).is_empty():return false
		var copy=row.duplicate(true)
		# Decyduje serwer. Brak danych o pochodzeniu nie daje praw do handlu.
		if copy.get("bound",true)!=false or copy.get("source","") not in ["playtime","purchase","unseal","forge","trade","market"]:
			copy.bound=true
			copy.tradable=false
			copy.marketable=false
		next[row.instance]=copy
	_instances=next
	_revision=revision
	_worn=[]
	for key in equipped_ids:
		if _instances.has(key) and key not in _worn:_worn.append(key)
	refreshed.emit()
	return true

func inventory() -> Dictionary:
	return _instances.duplicate(true) if ready_for("inventory") else {}

func remote_loadout() -> Array:
	if not ready_for("inventory"):return []
	return _worn.map(func(key):return _instances[key].def)

func can(action:String,instance:String) -> bool:
	if not ready_for("inventory") or not _instances.has(instance):return false
	var row=_instances[instance]
	var kind=Loot.info(row.def).kind
	match action:
		"trade":return ready_for("trade") and row.get("tradable",false)
		"list","market":return ready_for("market") and row.get("marketable",false)
		"equip","remove":return kind in ["relic","skin"] and (instance in _worn)==(action=="remove")
		"open":return kind=="chest" and ready_for("server_loot")
	return false

func request(action:String,instance:String):
	if can(action,instance):
		# Adapter otwiera okno Steam albo wysyła intencję do serwera.
		# Zmiana własności trafia dopiero do replace_inventory.
		provider.item_action(action,instance,_revision)

func active_relics(s:Dictionary) -> Array:
	if official():return []
	# W wersji sieciowej wyłącz lokalne bonusy nawet w trakcie odświeżania.
	if not _account.is_empty() and is_instance_valid(provider) and provider.supports("inventory"):
		var active=[]
		for id in remote_loadout():
			if Loot.info(id).kind=="relic" and id not in active and active.size()<5:active.append(id)
		return active
	return s.closet.active.filter(func(id):return Loot.count(s,id)>0)

func visual(s:Dictionary) -> String:
	for id in remote_loadout():
		if Loot.info(id).kind=="skin":return id
	return s.closet.wear

func request_smelting(selected:Dictionary) -> bool:
	# Klient przekazuje jedynie instancje i ilości. Bez lokalnego losowania.
	if not ready_for("server_loot") or not ready_for("inventory"):return false
	var rank=-1
	var total=0
	for instance in selected:
		var n=selected[instance]
		if not _instances.has(instance) or not n is int or n<1 or n>10:return false
		var row=_instances[instance]
		if row.quantity-int(instance in _worn)<n:return false
		var relic=Loot.info(row.def)
		if relic.kind!="relic" or relic.rank==5 or (rank!=-1 and relic.rank!=rank):return false
		rank=relic.rank
		total+=n
	if total!=10:return false
	provider.request_smelting(selected.duplicate(),_revision)
	return true

func checkout_request(store:String,id:String,pack:int) -> Dictionary:
	# Dane dla przyszłego adaptera bez lokalnej deklaracji kwoty i wyniku.
	var order=quote(id,pack)
	if order.is_empty() or store not in BILLING:return {}
	return {"method":store,"product":order.sku,"odds_version":order.odds_version,
		"policy":checkout_policy(store),"verification":"InitTxn / FinalizeTxn" if store=="steam_microtxn" else "purchaseToken"}
