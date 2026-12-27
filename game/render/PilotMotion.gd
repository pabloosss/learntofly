extends RefCounted

## Siatka pozy 07. Punkty są podane w pikselach oryginalnego rysunku.
## Środek tułowia pozostaje na miejscu, a głowa z oczami porusza się w całości.
const X = [0, 40, 78, 101, 125, 149, 172, 194, 218, 241, 263, 350]
const Y = [0, 25, 45, 65, 83, 98, 115, 129]
const SIZE = Vector2(350, 129)
const PIVOT = Vector2(.46, .58)
const SCALE = 243.0 / 350.0
var uv := PackedVector2Array()
var rest := PackedVector2Array()
var points := PackedVector2Array()
var faces := PackedInt32Array()
var weights := PackedVector4Array()
var strain := 0.0
var wind := 0.0

func _init():
	for y in Y:
		for x in X:
			var i := rest.size()
			if x > 0 and y > 0:
				var up := i - X.size()
				faces.append_array(PackedInt32Array([up-1, up, i, up-1, i, i-1]))
			var p := Vector2(x, y)
			uv.append(p / SIZE)
			rest.append((p - SIZE * PIVOT) * SCALE)
			var head := smoothstep(194, 263, x)
			var comb := smoothstep(84, 125, x) * (1.0-head) * (1.0-smoothstep(65, 87, y))
			var legs := (1.0-smoothstep(36, 132, x)) * smoothstep(55, 85, y)
			var wing := smoothstep(101, 129, x) * (1.0-smoothstep(144, 178, x)) * smoothstep(80, 105, y)
			weights.append(Vector4(head, comb, legs, wing))
	points.resize(rest.size())

func advance(f, dt:float, reset:bool):
	var target := 1.0 if f.get("stall", false) else 0.0
	strain = lerpf(strain, target, 1.0 if reset else 1.0-exp(-dt*9.0))
	# Zmiana prędkości zmienia częstotliwość, nie przeskakuje do innej fazy.
	wind = 0.0 if reset else fposmod(wind + dt*(8.0+12.0*smoothstep(5, 48, f.speed)), TAU)

func paint(v, shade:Color, air_time:float) -> Vector2:
	var t:float = v.clock
	var boost:float = v.throttle
	var fast := smoothstep(7, 42, v.f.speed)
	var dive := smoothstep(2, 20, -v.f.vy)
	var launch := 1.0-smoothstep(.02, .38, air_time)
	var brace := maxf(boost, dive)
	var hit:Dictionary = v.f.get("contact", {})
	var recoil := 0.0
	if not hit.is_empty():
		recoil = sin(PI*clampf((t-hit.at)/.21, 0, 1))
	var head := Vector2(4*boost-4*strain-6*launch-8*recoil, 1.7*sin(t*4.6)+3*dive-4*strain-25*v.camera.wing_lag)
	var kick := sin(t*18.0)
	var feet := Vector2(6*launch+strain*(3+3*kick)-3*brace,
			(1.0-brace)*3*sin(t*6.4)+9*launch+strain*(4+5*kick)-4*brace)
	var flap := 1.5*sin(t*5.5)-3.5*strain*kick+1.8*brace
	# Fala biegnie od nasady grzebienia do końcówek.
	for column in X.size():
		var phase:float = wind - (263-X[column])*.016
		var crest := Vector2(-4*boost+1.5*cos(phase), (2.7+fast*2+boost)*sin(phase)+3*dive)
		for row in Y.size():
			var i:int = column + row*X.size()
			var w := weights[i]
			var offset := head*w.x + crest*w.y + feet*w.z
			offset.y += flap*w.w
			points[i] = rest[i] + offset
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(), faces, points,
			PackedColorArray([shade]), uv, PackedInt32Array(), PackedFloat32Array(), v.birds[7].get_rid())
	return head
