extends SceneTree

const World = preload("res://world/World.gd")
const Enemies = preload("res://enemies/Enemies.gd")

const Sim=preload("res://flight/FlightSession.gd")
const View=preload("res://view/FlightView.gd")
var errors=0
var checks=0
var view

func check(ok,msg):
	checks+=1
	if not ok:
		if errors<8:push_error(msg)
		errors+=1

func show_at(foe,distance,height,speed):
	var f=view.f
	f.x=foe.x-distance
	f.y=height
	f.vx=speed
	f.t+=1.0/60
	view.queue_redraw()
	await process_frame

func _initialize():
	verify.call_deferred()

func verify():
	view=View.new()
	root.add_child(view)
	view.size=Vector2(1280,800)
	var actors=Enemies.FOES+Enemies.BOSSES+Enemies.POLAR
	var seen={}
	for i in actors.size():
		var foe=actors[i]
		var idx=foe.get("art_id",foe.index)
		var texture=view.art.get("enemy"+str(idx))
		check(texture!=null and texture.get_width()>=450 and texture.get_height()>=560,"Brak ilustracji "+foe.name)
		check(not seen.has(texture),"Wspólna ilustracja "+foe.name)
		seen[texture]=true
		var second=i>=7
		var hunt=foe.index==7
		var state={"act":2 if second else 1,"gear":[1,2,1,0],"levels":[0,0,0],
			"record":0,"cleared":0 if second else i,"polar":0,"voyages":0,"south":maxi(0,i-10)}
		var sim=Sim.new(state,Sim.BASE,foe if hunt else {})
		var f=sim.f
		view.f=f
		# Teleportacja w show_at nie wykonuje kroków Sim. Najpierw
		# sprawdzamy powracający cel, potem izolujemy bieżącego bossa.
		if hunt or i==10:check(f.revisit.is_empty(),"Cel z farmy w Akcie II")
		elif i>0:
			f.ramp=1
			var first=Enemies.route(f.act)[0]
			await show_at(first,5,10,20)
			check(view.enemy.get("returning",false) and view.enemy.index==first.index,"Brak powracającego celu "+first.name)
			check(absf(view.hud.marker_x-view.screen_x(first.x))<.001,"Znacznik powracającego celu")
			f.revisit={}
		view.hud.card_id=-1
		f.ramp=1
		f.t=7
		var reach=Enemies.radar_distance(foe)
		check(reach>=400 and (i==0 or second or reach>Enemies.radar_distance(actors[i-1])),"Zasięg "+foe.name)
		if i==6:check(reach>=3000,"Ostatni cel musi dawać czas na nurkowanie")
		await show_at(foe,reach+1100,2,12)
		check(view.hud.marker_x>=0 and view.hud.card_time<0,"Brak dalekiego portretu lub przedwczesna karta "+foe.name)
		var remote_x=view.hud.marker_x
		await show_at(foe,reach+410,2,12)
		check(view.hud.marker_x<remote_x,"Portret nie podąża za dalekim celem "+foe.name)
		await show_at(foe,reach,3,12)
		check(view.hud.card_time>=0,"Brak karty informacyjnej "+foe.name)
		check(view.hud.marker_x>view.actor.x and view.hud.marker_x<=1208,"Brak znacznika u dołu "+foe.name)
		for y in [0,5,21,foe.h*.5,foe.h,foe.h+5,4000,8000]:
			await show_at(foe,reach*.45,y,21)
			var pos=view.hud.pin_position(view,foe.x)
			check(view.hud.marker_x>view.actor.x and pos.is_finite() and pos.y>=525 and pos.y<735,"Niewidoczny znacznik "+foe.name)
			var size=view.Collision.height_for(foe)
			check(size>=800 and view._boss_top(foe,size)>=view.ground-World.elevation(foe.h)-32.01,"Rozmiar lub pułap bossa "+foe.name)
			if y==foe.h:
				check(absf(view._boss_top(foe,size)-view.actor.y)<.2,"Czubek poza progiem trafienia "+foe.name)
		await show_at(foe,0,6800,68)
		check(absf(view.hud.marker_x-view.actor.x)<.01,"Przelot nad celem "+foe.name)
		await show_at(foe,-33,6750,62)
		f.t+=2.0
		await show_at(foe,-160,6600,53)
		check(view.hud.passed_time>=0 and view.hud.marker_x>=72 and view.hud.marker_x<view.actor.x,"Zanik po minięciu "+foe.name)
		await show_at(foe,-145,6600,-53)
		check(view.hud.passed_time<0 and view.hud.marker_x<view.actor.x,"Nawrót "+foe.name)
		await show_at(foe,-3,6200,-52)
		check(absf(view.screen_x(foe.x)-view.hud.marker_x)<.001,"Wsteczny dolot "+foe.name)
		# Wykrycie przy pierwszym wejściu w zasięg wysoko nad celem,
		# także po ponownym utworzeniu kamery.
		view.hud.card_id=-1
		await show_at(foe,5800,4000,0)
		check(view.hud.marker_x>view.actor.x,"Brak dalekiego portretu z kosmosu "+foe.name)
		view.hud.card_id=-1
		await show_at(foe,reach,6900,0)
		check(view.hud.marker_x>=0 and view.hud.warning_range>=reach,"Brak wykrycia z kosmosu "+foe.name)
		await show_at(foe,reach+225,11,0)
		check(view.hud.marker_x>=0,"Utrata po zwolnieniu "+foe.name)
		f.lan=true
		for origin in [421.0,500.0,782.0]:
			view.origin=origin
			view.hud.warning_range=reach
			var prev=-1.0
			for dx in range(-4000,4001,5):
				var pin=view.hud.pin_position(view,f.x+dx)
				check(pin.x>=prev and pin.x>=72 and pin.x<=1208 and pin.y<=730,"Błędna pozycja przy nawrocie "+foe.name)
				check(pin.distance_to(Vector2(914,724))>124 and pin.distance_to(Vector2(1184,722))>156,"Portret zasłania przyrząd "+foe.name)
				prev=pin.x
	var last=Sim.new({"act":1,"gear":[0,0,0,0],"levels":[0,0,0],"record":0,"cleared":0},Sim.BASE,{},true)
	view.f=last.f
	view.f.ramp=1
	await show_at(Enemies.FOES[0],13,6,40)
	check(view.hud.marker_x<0,"Portret w pojedynku na dystans")
	view.queue_free()
	await process_frame
	if errors==0:print("PASS  •  16 przeciwników, zasięg i pełen przekrój wysokości, przelot i nawrót • %d kontroli" % checks)
	else:print("Błędy: %d / %d" % [errors,checks])
	quit(1 if errors else 0)
