extends SceneTree

const World = preload("res://world/World.gd")

const View=preload("res://view/FlightView.gd")
const Sim=preload("res://flight/FlightSession.gd")
var failures=0

# Rejestrujemy pozycje rzeczywiście rysowanych tekstur, również bez GPU.
class ProbeView extends View:
	var stamps={}
	var pivot=Vector2.ZERO

	func _move_canvas(x: float, y: float, rot: float = 0, sc: float = 1.0) -> void:
		pivot=Vector2(x,y)
		super(x,y,rot,sc)

	func _reset():
		pivot=Vector2.ZERO
		super()

	func _blit(key, x: float, y: float, w: float, h: float, col: Color = Color.WHITE) -> void:
		if key in ["alps","cloudbank","balloon","cloud","tuft","cirrus"]:
			stamps.get_or_add(key,[]).append([x,y,w,h,col.a,pivot])
		super(key,x,y,w,h,col)

func check(ok,why):
	if not ok:
		push_error(why)
		failures+=1

# Przesuwamy tylko kamerę, bez czasu i sterowania postaci. Rozmiar danej
# tekstury identyfikuje obłok także po zmianie kierunku lotu.
class Clouds extends View:
	var stamps={}
	func _move_canvas(_x: float, _y: float, _rot: float = 0, _sc: float = 1.0) -> void:pass
	func _reset():pass
	func _grad(_y,_ht,_from,_to):pass
	func _blit(key, x: float, y: float, w: float, h: float, col: Color = Color.WHITE) -> void:
		if key in ["cloud","tuft","cirrus","feather","bank","tower"]:stamps[w]=[x,y,h,col.a]
	func at(height,d):
		travel=d
		rise=camera.lift(World.elevation(height))
		stamps={}
		sky._clouds(self,height/World.SPACE_HEIGHT,0.0)
		return stamps

func _cloud_speed(art):
	var view=Clouds.new()
	view.art=art
	for h in [9.0,620.0,2400.0]:
		var far=0
		var near=0
		for d in [0.0,1050.0,3800.0,75000.0]:
			var a=view.at(h,d)
			var b=view.at(h,d+10)
			var c=view.at(h,d+40)
			view.clock+=1.0
			check(c==view.at(h,d+40),"Chmury przesunęły się przy postoju")
			check(a==view.at(h,d),"Zmiana chmur po powrocie")
			for w in a:
				if a[w][0]+w<40:continue
				if not b.has(w) or not c.has(w):
					check(false,"Zniknięcie chmury w kadrze")
					continue
				var dx=a[w][0]-b[w][0]
				var dx_fast=b[w][0]-c[w][0]
				check(dx>0 and dx<10 and absf(dx_fast-3.0*dx)<.001,"Błąd prędkości warstwy nieba")
				check(a[w][1]==c[w][1] and a[w][3]==c[w][3],"Wysokość lub krycie zależne od prędkości")
				# W kadrze 1280 × 800 odległy plan przesuwa się o 4,1–9,6%
				# drogi kamery, a bliski o 21–33%. Kontrolujemy oba zakresy.
				if a[w][3]<.07 or a[w][1]>770 or a[w][1]+a[w][2]<30:continue
				if w<260 and dx>=.41 and dx<=.96:far+=1
				if w>380 and dx>=2.1 and dx<=3.3:near+=1
		check(far>0 and near>0,"Brak obu planów chmur przy %d m"%h)
	view.free()

func _initialize():
	_run.call_deferred()

func _run():
	var view=ProbeView.new()
	root.add_child(view)
	view.size=Vector2(1280,800)
	var sim=Sim.new({"act":1,"gear":[1,2,1,0],"levels":[1,2,0],"record":386,"cleared":7})
	var f=sim.f
	view.f=f
	_cloud_speed(view.art)
	f.ramp=1.0
	f.t=10.0
	f.x=18.0
	f.vx=30.0
	f.vy=20.0
	f.speed=Vector2(f.vx,f.vy).length()
	var layers={5:"Łąki",31:"W chmurach",128:"Nad chmurami",600:"Wysokie chmury",
		1600:"Stratosfera",2800:"Pod gwiazdami",3600:"Krawędź kosmosu",
		3999.9:"Krawędź kosmosu",4000:"Kosmos",8100:"Kosmos"}
	var heights=layers.keys()
	var entered=-10.0
	for direction in [1,-1]:
		f.vx=30.0*direction
		f.vy=20.0*direction
		for h in heights:
			f.y=h
			f.t+=1.0/60
			f.x+=f.vx/60
			view.queue_redraw()
			await process_frame
			check(view.zone==layers[h],"Strefa przy %s m • %s" % [h,view.zone])
			check(view.actor.is_finite() and is_finite(view.rise),"Nieprawidłowa kamera")
			if entered<0 and h>=World.SPACE_HEIGHT:entered=f.t
			check(is_equal_approx(view.sky.entered,entered),"Przedwczesny lub powtórzony napis Kosmos")
		heights.reverse()
	check(view.sky.trail.size()>=3,"Zawracanie przerwało ślad lotu")
	# Ta sama pionowa trasa i nieruchoma kamera w osi X. Zmiana kierunku
	# nie może przesuwać obiektów na inną warstwę ani ich wygaszać.
	f.t=15.0
	f.vy=0
	f.vx=0
	f.speed=0
	f.x=18.0
	var seen={}
	var last_peak=-INF
	var last_deck=-INF
	for h in [20,80,120,240,480,560,640,800,1200,2400,2900,3300,2900,2400,1200,800,640,560,480,240,120,80,20]:
		f.y=h
		view.stamps.clear()
		view.queue_redraw()
		await process_frame
		if seen.has(h):
			check(seen[h]==view.stamps,"Po zawróceniu zmieniły się warstwy nieba na %d m"%h)
			continue
		seen[h]=view.stamps.duplicate(true)
		if h<=1200:
			check(view.stamps.has("alps"),"Brak dalszych gór na %d m"%h)
			if view.stamps.has("alps"):
				var peak=view.stamps.alps[0][1]
				check(peak>last_peak,"Zatrzymanie lub cofnięcie grzbietu na %d m"%h)
				last_peak=peak
		check(view.stamps.has("cloudbank"),"Brak ławicy na %d m"%h)
		if view.stamps.has("cloudbank"):
			var deck=view.stamps.cloudbank[0][1]
			check(deck>last_deck,"Zatrzymanie lub cofnięcie ławicy na %d m"%h)
			last_deck=deck
	# Ten sam obłok (stałe X oraz szerokość) ma przejechać przez kadr
	# bez zmiany krycia, również na granicy dwóch pięter chmur.
	var tracked=0
	for key in ["cloud","tuft"]:
		for a in seen[560].get(key,[]):
			for b in seen[640].get(key,[]):
				if a[0]!=b[0] or a[2]!=b[2]:continue
				check(b[1]>a[1] and is_equal_approx(a[4],b[4]),"Przeskok obłoku przy 600 m")
				tracked+=1
	check(tracked>0,"Brak wspólnej chmury nad i pod granicą piętra")
	# Lot na wprost balonu nie może go wygasić przy zbliżeniu do pilota.
	f.y=88
	# Dobierz odległość do rzeczywistej fazy balonu. Kadr startowy
	# i skala pozioma mogą się zmienić razem z geometrią rampy.
	f.x=0
	view.queue_redraw()
	await process_frame
	var size=view.art["balloon"].get_size()/1.6*.82
	var center=view.actor.x+size.length()*.54
	var delta=fposmod(1390.0-view.travel*.29-center,2450.0)
	f.x=delta/(.29*view.landscape.DENSITY)
	view.stamps.clear()
	view.queue_redraw()
	await process_frame
	check(view.stamps.has("balloon"),"Balon zniknął za pilotem")
	if view.stamps.has("balloon"):
		var balloon=view.stamps.balloon[0]
		check(balloon[5].distance_to(view.actor)<74 and balloon[4]>.8,"Balon zniknął przy mijaniu pilota")
	# Nowy start nie może dziedziczyć smug ani komunikatu z poprzedniej próby.
	f.ramp=.2
	f.t=.2
	view.queue_redraw()
	await process_frame
	check(view.sky.trail.is_empty() and not view.sky.was_in_space and view.sky.entered<0,"Ślad lub komunikat z poprzedniego lotu")
	view.queue_free()
	await process_frame
	if failures==0:print("PASS  •  strefy nieba do 8100 m i z powrotem, powrót tą samą trasą, paralaksa gór, ruch chmur przy zmianach prędkości, mijanie balonu, nowy lot")
	quit(1 if failures else 0)
