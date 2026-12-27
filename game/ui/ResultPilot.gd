extends Control

## Krótkie puenty na kartce wyników. Stopy opadają zawsze na tę samą linię.
const POSES = {
	0:preload("res://bird/0.png"), 5:preload("res://bird/5.png"),
	11:preload("res://bird/11.png"), 12:preload("res://bird/12.png"),
	14:preload("res://bird/14.png"), 16:preload("res://bird/16.png"),
	17:preload("res://bird/17.png")
}
const Suits=preload("res://render/Costumes.gd")
var look=""
var pilot
const INK=Color("#442736")
var finish:String
var wet:bool
var t:=0.0

func play(parent,r,verdict,outfit=""):
	look=outfit
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	position=Vector2(775,142)
	finish=verdict
	wet=r.get("depth",0)>0
	parent.add_child(self)

func _process(dt):
	t=minf(2.4,t+dt)
	if finish=="crash" and t>=.57 and not pilot:
		pilot=Suits.actor(self,look,true)
		pilot.scale=Vector2(.345,.225)
		pilot.position=Vector2(-57,-71)
		pilot.react("recover")
		var rise=create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		rise.tween_property(pilot,"scale",Vector2.ONE*.345,.32)
		rise.tween_property(pilot,"position:y",-109.,.32)
	if t>=2.4:set_process(false)
	queue_redraw()

func _star(at:Vector2,angle:float,r:float):
	var shape=PackedVector2Array()
	for i in 10:
		shape.append(at+Vector2.from_angle(angle+TAU*i/10.0)*r*(.48 if i%2 else 1.0))
	draw_colored_polygon(shape,Color("#ffc331"))
	shape.append(shape[0])
	draw_polyline(shape,INK,1.6,true)

func _draw():
	var n=0
	var x=0.0
	var y=0.0
	var width=93.0
	var tilt=0.0
	var ground=Vector2.ZERO
	if finish=="win":
		# Przysiad, wyskok i drugi mniejszy skok.
		for phase in [0.0,.62]:
			var flight=clampf((t-phase-.12)/.40,0,1)
			if t>=phase and t<phase+.53:
				if flight==0.0:n=14
				else:
					n=5
					y=-4*flight*(1-flight)*(27.0 if phase==0 else 16.0)
					tilt=.12*sin(flight*TAU)
		for i in 5:
			var u=clampf((t-.18-.065*i)/.82,0,1)
			if u>0 and u<1:
				_star(Vector2(-74+37*i,-65-56*sin(PI*u)+20*u),3*u,8*sin(PI*u))
	elif finish=="crash":
		x=-22*(1-smoothstep(0,.29,t))
		if not pilot:
			n=11
			width=174
			y=-19*absf(sin(t*12))*maxf(0,1-t/.5)
		elif t<1.35:
			n=17
			width=143
		elif t<1.53:n=14
		elif t<1.72:n=12
		if t<1.24:
			for i in 3:
				var a=t*7.7+i*TAU/3
				_star(Vector2(x+46+33*cos(a),y-70+10*sin(a)),a,7*(1-smoothstep(.86,1.24,t)))
	else:
		x=-73*(1-smoothstep(0,.49,t))
		if t<.34:
			n=16
			width=155
		elif t<.48:n=14
		elif t<.77:n=12
		tilt=.085*sin(17*t)*exp(-t*3)
	if wet and t<.73:
		for i in 7:
			var u=clampf((t-.018*i)/.6,0,1)
			var dx=(1 if i%2 else -1)*(35+9*i+36*u)
			draw_circle(Vector2(dx,-14-(160+i*13)*u*(1-u)),4*(1-u),Color("#43abd6"))
	var texture:Texture2D=POSES[n]
	var h=width*texture.get_height()/texture.get_width()
	ground.x=x
	draw_set_transform(ground,0,Vector2(width*.37,4.0))
	draw_circle(Vector2.ZERO,1.0,Color("#30203335"),true,-1,true)
	if pilot:return
	draw_set_transform(Vector2(x,y),tilt)
	var corner=Vector2(-width*.5,-h)
	draw_texture_rect(texture,Rect2(corner,Vector2(width,h)),false,Suits.tint(look))
	Suits.dress(self,look,n,corner,width/texture.get_width(),Vector2.ZERO,t)
