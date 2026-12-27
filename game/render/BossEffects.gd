extends RefCounted

## Oprawa zdarzenia z symulacji. Rysowanie nie rozstrzyga o trafieniu.
const Collision = preload("res://physics/BossCollision.gd")
const World = preload("res://world/World.gd")
const Mill = preload("res://enemies/Windmill.gd")
const INK = Color("#211935")
const GOLD = Color("#ffd22b")
const CREAM = Color("#fffbe3")
const ORANGE = Color("#ff6122")
var center := Vector2.ZERO
var touch := Vector2.ZERO
var size = Vector2.ZERO


func prepare(v):
	for index in v.FACES.size():
		if not Collision.profiles.has(index):
			var key = "mill_body" if index == 1 else "enemy" + str(index)
			Collision.cache_profile(index, v.art[key].get_image())


func _capture(v, hit):
	# Fragment, iskry i punkt uderzenia zachowują współrzędne w świecie.
	var h = Collision.height_for(hit.foe)
	size = Vector2(h * Collision.WIDTH, h)
	center = Vector2(v.screen_x(hit.foe.x), v.ground - Collision.depth(hit.foe, h, hit.y) + h * 0.5)
	touch = Vector2(v.screen_x(hit.x), v.ground - World.pilot_height(hit.y)) + hit.point


func scene(v):
	var hit = v.f.get("contact", {})
	if not v.enemy.is_empty() and (hit.is_empty() or hit.broken):
		var x = v.screen_x(v.enemy.x)
		if x >= -610 and x <= 1890:
			v._enemy(v.enemy, x)
	if hit.is_empty():
		return
	var t = maxf(0, v.clock - hit.at)
	if t > Collision.FRAGMENT_TIME and hit.broken:
		return
	_capture(v, hit)
	if not hit.broken:
		v._enemy(hit.foe, center.x)
	else:
		_fragments(v, hit, t / Collision.FRAGMENT_TIME)
	_burst(v, t, hit.side, hit.broken, hit.foe.get("art_id",hit.foe.index))


func _node(v, x, y, id):
	var uv = Vector2(x * 0.25, y * 0.2)
	if x > 0 and x < 4:
		uv.x += 0.107 * (v._rand(id + x + 5 * y) - 0.5)
	if y > 0 and y < 5:
		uv.y += 0.113 * (v._rand(id + x + 5 * y + 74) - 0.5)
	return uv


# Kształt i prędkość każdego kawałka są stałe przez całe zdarzenie.
# Bufor dotyczy tylko ostatniego trafienia, także w trybie serii.
class Shard:
	var uv := PackedVector2Array()
	var vertices := PackedVector2Array()
	var offset: Vector2
	var velocity: Vector2
	var spin: float

var _last_hit: Dictionary = {}
var _shards: Array[Shard] = []


func _prepare_fragments(v, hit: Dictionary, idx: int) -> void:
	if is_same(hit, _last_hit):
		return
	_last_hit = hit
	_shards.clear()
	var carry = clampf(absf(hit.vx) * 5, 64, 480)
	var drop = clampf(hit.vy * 4, -130, 130)
	# Siatka 5 × 6 tworzy dwadzieścia odłamków o wspólnych krawędziach.
	var nodes := PackedVector2Array()
	for row in 6:
		for col in 5:
			nodes.append(_node(v, col, row, idx))
	for row in 5:
		for col in 4:
			var id := idx * 41 + row * 4 + col
			var i := row * 5 + col
			var piece := Shard.new()
			piece.uv = PackedVector2Array([nodes[i], nodes[i+1], nodes[i+6], nodes[i+5]])
			var uv := piece.uv
			var mid := (uv[0] + uv[1] + uv[2] + uv[3]) * 0.25
			piece.offset = (mid - Vector2(0.5, 0.5)) * size
			for point in uv:
				piece.vertices.append((point - mid) * size)
			piece.velocity = Vector2(hit.side * (carry + v._rand(id + 38) * 161), -202 - v._rand(id) * 230 - drop)
			piece.spin = (v._rand(id + 40) * 2 - 1) * 3.1
			_shards.append(piece)


func _fragments(v, hit: Dictionary, u: float) -> void:
	var idx = hit.foe.get("art_id", hit.foe.index)
	_prepare_fragments(v, hit, idx)
	var im = v.art["mill_body" if idx == 1 else "enemy" + str(idx)]
	var alpha = 1 - smoothstep(0.43, 1, u)
	var ink = PackedColorArray([Color(1, 1, 1, alpha)])
	var dir = hit.side
	var split = 1 - exp(-12 * u)
	for piece in _shards:
		var source := center + piece.offset
		var outward := (source - touch).normalized()
		var pos := source + (piece.velocity + outward * 268) * u + Vector2(dir * 24, 634 * u * u)
		var gap := source.y - touch.y
		pos.y += (1 if gap > 0 else -1) * split * maxf(0, 164 - absf(gap))
		if pos.x < -225 or pos.x > 1505 or pos.y < -240 or pos.y > 1040:
			continue
		v._move_canvas(pos.x, pos.y, piece.spin * u, 1 - 0.48 * u)
		v.draw_polygon(piece.vertices, ink, piece.uv, im)
	v._reset()

	if idx == 1:
		var s = size.y / 320.0
		var axis = center + Vector2(0, (Mill.AXLE.y - 160) * s) + Vector2(dir * 440 * u, -320 * u + 890 * u * u)
		v._move_canvas(axis.x, axis.y, Mill.angle(hit.at) + u * (0.75 + dir * 2.7), s * (1 - 0.48 * u))
		v._blit("mill_rotor", -124, -124, 248, 248, Color(1, 1, 1, alpha))
		v._reset()


func _star(v, r):
	v._poly([0, -19 * r, 5 * r, -6 * r, 18 * r, -8 * r, 8 * r, 3 * r, 13 * r, 16 * r, 0, 9 * r, -14 * r, 16 * r, -8 * r, 2 * r, -19 * r, -7 * r, -5 * r, -6 * r], GOLD, INK, 2.4)


func _burst(v, t, side, broken, idx):
	var k = (1 - smoothstep(0.09, 0.27, t)) * (0.48 + 0.52 * smoothstep(0, 0.068, t))
	if k > 0.01:
		v._move_canvas(touch.x, touch.y, -0.11, k * (1.16 if broken else 0.92))
		var cold=idx>=7 and idx!=10 or idx==4
		var outer=Color("#288cc9") if cold else ORANGE
		var middle=Color("#8eeaff") if cold else GOLD
		for scale in [1.0, 0.76, 0.48]:
			var pts = []
			for i in 26:
				var p = Vector2.from_angle(i * TAU / 26) * scale * (66.0 if i % 2 else 115 + v._rand(i) * 56)
				pts.append(p.x)
				pts.append(p.y)
			v._poly(pts, outer if scale == 1.0 else (middle if scale > 0.5 else CREAM), INK if scale == 1.0 else Color.TRANSPARENT, 5)
		v._reset()
	if t > 0.63:
		return
	var u = t / 0.63
	for j in 17:
		var ray = Vector2.from_angle(j * TAU / 17 + 0.16)
		var p = touch + ray * ((1 - pow(1 - u, 2)) * (116 + 204 * v._rand(j + 46))) + Vector2(side * 32 * u, 148 * u * u)
		if j % 3 == 0:
			var r = (16 + v._rand(j) * 23) * (1 - u)
			v._dot(p.x, p.y, r, CREAM, INK, (1 - u) * 3)
			v._dot(p.x - r * 0.3, p.y - r * 0.4, 0.65 * r, Color.WHITE)
		else:
			if j % 3 == 1:
				v._move_canvas(p.x, p.y, j + u * 6, 0.42 + 0.55 * (1 - u))
				_star(v, 1 - u)
			else:
				v._move_canvas(p.x,p.y,j + u * 6,maxf(.001,1.14*(1-u*u)))
				_chip(v,idx)
			v._reset()


func recoil(v, hit):
	var t = v.f.crash
	var dir = hit.side
	# Odbicie zachowuje część pędu. Stromy lot w dół daje krótki odskok.
	var vx = clampf(absf(hit.vx) * 11.0, 210, 840)
	var vy = clampf(175 + absf(hit.vx) * 3.1 + hit.vy * 7, 45, 470)
	var x = v.actor.x - dir * vx * (1 - exp(-2.9 * t)) / 2.9
	var floor_y = v.ground - 4
	var clearance = maxf(0, floor_y - v.actor.y - 22)
	var gravity = 1900.0
	var land = (vy + sqrt(vy * vy + 2 * gravity * clearance)) / gravity
	var tint = Color(v.f.shade)
	if t < land:
		var y = v.actor.y - vy * t + 0.5 * gravity * t * t
		if y > 930:
			return
		var rot = -hit.angle - dir * (0.72 + vx * 0.004) * (1 - exp(-2.8 * t))
		var squash = 0.19 * sin(PI * clampf(t / 0.115, 0, 1))
		v.draw_set_transform(Vector2(x, y), rot, Vector2(1 - squash, 1 + squash) * v.zoom)
		if t < 0.09:
			v._pilot(tint)
		else:
			v._bird(10, 0, 0, 217, 0.5, 0.5, tint)
		v._reset()
		return
	if floor_y > 940:
		return
	var age = t - land
	var bounce = minf(214, (gravity * land - vy) * 0.31)
	var hop = maxf(0, bounce * age - 0.5 * gravity * age * age)
	v._move_canvas(x, floor_y - hop, -0.02, v.zoom)
	v._bird(11, 0, 0, 257, 0.44, 0.89, tint)
	v._reset()
	for i in 3:
		var angle = t * 6 + i * TAU / 3
		v._move_canvas(x + 20 + cos(angle) * 54, floor_y - 78 - hop + sin(angle) * 16, angle * 0.9, 0.77)
		_star(v, 1)
	v._reset()


func lettering(v):
	var hit = v.f.get("contact", {})
	if hit.is_empty():
		return
	var t = v.clock - hit.at
	var duration = 0.69 if hit.broken else 1.17
	if t < 0.012 or t > duration:
		return
	var k = smoothstep(0.01, 0.08, t) * (1 - smoothstep(duration - 0.14, duration, t))
	if k < 0.01:
		return
	var text = "TRACH!" if hit.broken else "BĘC!"
	var x = clampf(v.actor.x + hit.side * 174, 225, 1040)
	var y = clampf(v.actor.y - 106, 245, 488) - 40 * smoothstep(0.09, duration, t)
	v._move_canvas(x, y, -0.132, k * (1 + 0.18 * sin(22 * t) * exp(-t * 5)))
	var pos = Vector2(-v.marker.get_string_size(text, 0, -1, 88).x * 0.5, 0)
	v.draw_string_outline(v.marker, pos + Vector2(0, 7), text, 0, -1, 88, 18, INK)
	v.draw_string_outline(v.marker, pos, text, 0, -1, 88, 15, INK)
	v.draw_string(v.marker, pos, text, 0, -1, 88, CREAM)
	v.draw_string(v.marker, pos + Vector2(0, 4), text, 0, -1, 88, GOLD)
	if not hit.broken:
		var s = "Brakuje %d siły" % (hit.foe.power - hit.power)
		var width = v.hand.get_string_size(s, 0, -1, 32).x / 2 + 14
		v._box(-width, 14, 2 * width, 44, INK)
		v._text(s, 0, 45, 32, CREAM, v.hand, 1)
	v._reset()

# Drobiny po uderzeniu korzystają z lokalnego obrotu rozbłysku.
# To wyłącznie warstwa farby i nie dodaje elementów kolizji.
func _chip(v, idx:int):
	match idx:
		0: # źdźbła z rękawa stracha
			v._poly([-19,2,-5,-5,18,-6,9,0,-6,1,-17,9],GOLD,INK,2)
			v._line(-10,-5,11,-11,CREAM,2)
		1: # odłamki cegieł
			v._poly([-13,-6,9,-10,16,5,-4,11,-13,4],Color("#bb5236"),INK,2.4)
			v._poly([-11,-5,8,-9,4,-3,-9,1],Color("#ffb565"))
		2:
			v._poly([-18,0,-10,-10,5,-9,19,1,7,9,-7,8],Color("#83cc41"),INK,2.2)
			v._line(-19,3,7,-2,Color("#306535"),2.4)
		3:
			v._poly([-16,3,-7,-7,10,-10,21,-4,10,5,4,3,1,8,-10,8],CREAM,INK,2.2)
			v._line(-20,6,9,-4,Color("#688e99"),2)
		4: # krople z rozbitej fali
			v._dot(0,0,10,Color("#42d3f0"),INK,2.2)
			v._dot(-3,-4,3.8,CREAM)
			v._dot(11,-12,4,Color("#bdfcff"),INK,1.3)
		5,6:
			v._poly([-14,1,-6,-10,13,-8,16,2,2,11],Color("#dd7e38"),INK,2.5)
			v._poly([-11,0,-5,-8,11,-7,0,3],Color("#ffe397"))
		10: # grudki piasku
			v._poly([-13,-6,-2,-11,12,-7,15,4,3,11,-11,7],Color("#e5b45e"),INK,2.4)
			v._poly([-10,-5,-1,-9,8,-6,-3,1],Color("#ffdf94"))
			v._dot(17,-10,3,Color("#ffdf94"),INK,1.3)
		11: # drzazgi z kadłuba
			v._poly([-21,-3,-12,-7,16,-6,22,0,13,3,18,7,-14,6],Color("#a66b43"),INK,2.4)
			v._line(-13,-2,11,-2,Color("#d99c5e"),2.4)
		12: # stalowe kształtowniki
			v._poly([-17,-8,15,-10,16,-4,3,-3,4,5,17,5,16,11,-15,11,-16,5,-4,5,-5,-2,-17,-2],Color("#dc4b3c"),INK,2.2)
			v._line(-12,-5,10,-7,Color("#ff9a7a"),2)
		14: # kawałki poszycia stacji
			v._poly([-15,-9,13,-11,17,3,5,10,-13,7],Color("#e2622f"),INK,2.4)
			v._poly([-11,-6,10,-8,3,-2,-10,0],Color("#ff9a52"))
		_:
			v._poly([-9,-7,14,-14,8,7,-5,14,-14,3],Color("#4ebada"),INK,2.1)
			v._poly([-8,-6,12,-12,-2,4,-12,2],Color("#b9f5ff"))
			v._line(-6,-5,8,-10,CREAM,2.5)
