extends RefCounted

## Medal na wstążce z rysunkiem zadania. Niezdobyty jest szary.
const Progression = preload("res://progression/Progression.gd")

static func _medallion(canvas,rank,done,scale_factor=1.0):
	var ribbon=Color(["#ca5942","#387c9c","#418b79","#996491","#476b9c"][rank%5]) if done else Color("#abb8b6")
	var edge=Color("#874918" if done else "#718586")
	var outside=Color("#efa83a" if done else "#bac8c5")
	var inside=Color("#ffe393" if done else "#e6ede8")
	if done and rank==4:
		inside=Color("#f9e4bc")
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale_factor)
	for side in [-1,1]:
		var pts=PackedVector2Array([Vector2(0,-10),Vector2(12*side,-37),Vector2(29*side,-37),Vector2(11*side,-3)])
		canvas.draw_colored_polygon(pts,ribbon)
		canvas.draw_line(Vector2(19*side,-36),Vector2(6*side,-9),Color("#fff9d6c5"),3,true)
	canvas.draw_circle(Vector2(1,3),28,Color("#263b4a32"),true,-1,true)
	canvas.draw_circle(Vector2.ZERO,27.5,edge,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,25.9,outside,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,21.3,inside,true,-1,true)
	canvas.draw_circle(Vector2.ZERO,21.3,edge,false,1.1,true)
	canvas.draw_arc(Vector2.ZERO,24,-2.8,-1.7,19,Color("#ffffffcd"),2,true)
	canvas.draw_arc(Vector2.ZERO,24,0.2,1.1,19,Color("#54312647"),2,true)
	canvas.draw_set_transform(Vector2.ZERO)

static func coin(u, root, index: int, at: Vector2, zoom := 1.0) -> void:
	var done = index in u.s.badges
	var art = Node2D.new()
	art.position = at
	art.draw.connect(_medallion.bind(art,index/10,done,zoom))
	root.add_child(art)
	var w = 34*zoom
	var image = u.pic(root,Progression.MEDALS[index][5],Rect2(at.x-w/2,at.y-w/2,w,w))
	if not done:image.modulate = Color("#536574ab")
	image.rotation_degrees = -6+3*(index%5)
