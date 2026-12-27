extends Control

const UI=preload("res://ui/FarmUI.gd")
const Club=preload("res://ui/Club.gd")
var game
var targets=[]
var cursor=0
var remaining:Label
var mark:Panel
var toast:Panel
var message:Label
var ttl=0.0
var last=-1

func setup(u,rows:Array):
	game=u
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for r in rows:
		if r.get("distance",0)>0:targets.append(r)
	targets.sort_custom(func(a,b):return a.distance<b.distance)
	toast=UI.panel(self,Rect2(827,185,329,46),UI.HONEY,12,3,2)
	message=UI.label(u,toast,"",Rect2(8,0,313,46),23)
	message.clip_text=true
	toast.hide()
	_next()

func _next():
	if is_instance_valid(mark):
		mark.hide()
		mark.queue_free()
	if cursor==targets.size():return
	var r=targets[cursor]
	mark=UI.panel(self,Rect2(827,100,329,76),UI.PAPER,14,4,3)
	Club.avatar(mark,r,Rect2(11,10,55,55))
	UI.label(game,mark,r.name+"   ·   "+game.num(r.distance)+" m",Rect2(75,4,240,33),23,UI.INK,"body","left")
	remaining=UI.label(game,mark,"",Rect2(75,36,240,33),23,Color("#10665f"),"body","left")
	last=-1

func _process(dt):
	if is_instance_valid(game.pause_layer):return
	var x=game.sim.f.x
	var prev=cursor
	while cursor<targets.size() and x>targets[cursor].distance:cursor+=1
	if cursor>prev:
		message.text="Pobity rekord • "+targets[cursor-1].name
		ttl=2.7
		_next()
	if cursor<targets.size():
		var distance=ceili(targets[cursor].distance-x)
		if last!=distance:
			last=distance
			remaining.text="Do rekordu   "+game.num(distance)+" m"
	ttl=maxf(ttl-dt,0)
	toast.visible=ttl>0
	if cursor==targets.size() and ttl<=0:set_process(false)
