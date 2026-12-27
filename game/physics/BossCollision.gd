extends RefCounted

## Przekroje sylwetek i wykrywanie pierwszego kontaktu w obrębie kroku.
## Współrzędne na trasie są w metrach, przekroje w pikselach świata.
const World = preload("res://world/World.gd")
const Mill = preload("res://enemies/Windmill.gd")
const WIDTH = 260.0 / 320.0
const ROWS = 120
const COLUMNS = 98
const ALPHA_LIMIT = 0.1
const NO_CONTACT = Vector3(-INF, 0, 0)
const FRAGMENT_TIME = 0.72
const PILOT_RX = 78.0
const PILOT_RY = 28.0
const PILOT_OFFSET = 6.0
const SAMPLE_GAP_PX = 13.0
static var profiles = {}
const HALF_SLICES = 5
const SLICE_STEP = 1.0 / HALF_SLICES
static var _width_factors := _pilot_slices()

# Współczynniki elipsy zależą tylko od numeru przekroju, również po obrocie.
static func _pilot_slices() -> PackedFloat64Array:
	var widths := PackedFloat64Array()
	for i in range(-HALF_SLICES, HALF_SLICES + 1):
		var u: float = i * SLICE_STEP
		widths.append(sqrt(maxf(0.0, 1.0 - u * u)))
	return widths


# Kadr i symulacja korzystają z identycznego rozmiaru oraz przekroju przeszkody.
static func height_for(foe: Dictionary) -> float:
	if foe.has("size"):
		return foe.size
	if foe.index == 7:
		return 960.0 + clampf((foe.power - 220.0) * 0.62, 0, 145)
	return 810.0 + 49.0 * foe.index


static func depth(foe: Dictionary, h: float, y: float) -> float:
	# Dopóki widać grunt, podstawa stoi na nim. Wyżej przewijamy sylwetkę
	# wzdłuż jej wysokości bez przesuwania jej w bok ani zmiany rozmiaru.
	var altitude = clampf(y, 0.0, float(foe.h))
	var high = World.elevation(altitude) + World.PILOT_CENTER + (h - 560.0) * (1.0 - altitude / foe.h)
	var blend = maxf(0.0, 64.0 - absf(h - high))
	return maxf(h, high) + blend * blend / 256.0


static func cache_profile(idx: int, im: Image) -> void:
	if im.is_compressed():
		im.decompress()
	if im.has_mipmaps():
		im.clear_mipmaps()
	im.resize(COLUMNS, ROWS, Image.INTERPOLATE_BILINEAR)
	var center = COLUMNS * 0.5
	var rows = PackedVector2Array()
	for y in ROWS:
		var a = 0
		var b = COLUMNS - 1
		while a <= b and im.get_pixel(a, y).a < ALPHA_LIMIT:
			a += 1
		while b >= a and im.get_pixel(b, y).a < ALPHA_LIMIT:
			b -= 1
		rows.append(Vector2(center - a, b + 1 - center) / COLUMNS if b >= a else Vector2(-1, -1))
	profiles[idx] = rows


static func _ensure_profile(idx: int) -> void:
	if profiles.has(idx):
		return
	# Symulacja może ruszyć również bez widoku, np. w trybie obliczania wyniku.
	if idx == 1:
		var im = Image.new()
		im.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="260" height="320"><g fill="none" stroke-linejoin="round" stroke-linecap="round">' + Mill.HOUSING + '</g></svg>', 3.0)
		cache_profile(idx, im)
	else:
		cache_profile(idx, load("res://art/foe%d.webp" % idx).get_image())


static func _slice(profile: PackedVector2Array, y_norm: float) -> Vector2:
	if y_norm < 0 or y_norm > 1:
		return Vector2(-1, -1)
	var p := clampf(y_norm * ROWS - 0.5, 0, ROWS - 1.001)
	var k := floori(p)
	var a := profile[k]
	var b := profile[k + 1]
	return a.max(b) if a.x == -1 or b.x == -1 else a.lerp(b, p - k)

# Przekroje obróconej sylwetki kurczaka. Wartość x to odstęp środków
# w chwili styku. Wartości y i z to punkt na obrysie względem kurczaka.
static func surface(
		foe: Dictionary, y: float, angle: float, side: float, time: float, offset: float = INF
) -> Vector3:
	var idx: int = foe.get("art_id", foe.index)
	_ensure_profile(idx)
	var profile: PackedVector2Array = profiles[idx]
	var h := height_for(foe)
	var row := depth(foe, h, y) - World.pilot_height(y)
	var sn := sin(angle)
	var cs := cos(angle)
	var ry := sqrt(PILOT_RX * PILOT_RX * sn * sn + PILOT_RY * PILOT_RY * cs * cs)
	var skew := -(PILOT_RX * PILOT_RX - PILOT_RY * PILOT_RY) * cs * sn / ry
	var result := NO_CONTACT
	var blades := Mill.corners(time) if idx == 1 else PackedVector2Array()
	var unit := h / 320.0
	var clipped := is_finite(offset)
	var radius := PILOT_RX * PILOT_RY / ry
	for i in _width_factors.size():
		var u: float = (i - HALF_SLICES) * SLICE_STEP
		var dy := ry * u - PILOT_OFFSET * sn
		var mid := PILOT_OFFSET * cs + skew * u
		var half_width := radius * _width_factors[i]
		var dx := mid + side * half_width
		var left := offset + mid - half_width if clipped else -INF
		var right := offset + mid + half_width if clipped else INF
		var level := (row + dy) / h
		var body := _slice(profile, level) * WIDTH * h
		var edge := -INF
		if body.x + body.y >= 0 and -body.x <= right and body.y >= left:
			edge = body.x if side > 0 else body.y
		if idx == 1:
			edge = maxf(edge, Mill.edge(blades, level * 320.0 - Mill.AXLE.y, side, left / unit, right / unit) * unit)
		if edge + side * dx > result.x:
			if clipped:
				dx = clampf(-side * edge, left, right) - offset
			result = Vector3(edge + side * dx, dx, dy)
	return result

# Kolizja w metrach trasy, niezależna od liczby wyświetlanych klatek.
# W szybkim przelocie szukamy pierwszego kontaktu wewnątrz kroku symulacji.
static func crossing(
		foe: Dictionary, previous: float, prev_y: float, prev_angle: float,
		f: Dictionary, dt: float
) -> Dictionary:
	if minf(prev_y, f.y) > foe.h:
		return {}
	var a := World.track_m(previous, f.scale_dist)
	var b := World.track_m(f.x, f.scale_dist)
	var m := World.track_m(foe.x, f.scale_dist)
	# Szybki test przed próbkowaniem obrysu. Pod uwagę bierzemy
	# rozmiar przeszkody i największy możliwy zasięg obróconego dzioba.
	var reach := (height_for(foe) * WIDTH * 0.5 + PILOT_RX + PILOT_OFFSET + 1.0) / World.TRACK_PIXELS
	if minf(a, b) > m + reach or maxf(a, b) < m - reach:
		return {}
	var dx := absf(b - a) * World.TRACK_PIXELS
	var dy := absf(f.y - prev_y) * World.MAX_ELEVATION_SLOPE
	var steps := clampi(ceili(maxf(dx, dy) / SAMPLE_GAP_PX), 1, 64)
	var side := signf(b - a) if absf(b - a) > 0.00001 else (1.0 if m >= a else -1.0)
	var lo := 0.0
	for j in range(steps + 1):
		var hi := float(j) / steps
		var part := hi
		var found := NO_CONTACT
		# Po pierwszym trafieniu zawężamy przedział czasu sześć razy.
		for k in 7:
			var x := lerpf(a, b, part)
			var y := lerpf(prev_y, f.y, part)
			var angle := lerp_angle(prev_angle, f.angle, part)
			var when = f.t - dt * (1 - part)
			var shape := NO_CONTACT
			if y <= foe.h:
				shape = surface(foe, y, angle, side, when, (x - m) * World.TRACK_PIXELS)
			if is_finite(shape.x):
				found = shape
				hi = part
				if j == 0:
					break
			else:
				lo = part
				if k == 0:
					break
			part = (lo + hi) * 0.5
		# Dopiero końcowy punkt wymaga pełnego opisu zdarzenia. Wcześniejsze
		# przybliżenia nie tworzą osobnych słowników dla każdego podziału.
		if is_finite(found.x):
			return {
				"x": World.map_m(lerpf(a, b, hi), f.scale_dist),
				"y": lerpf(prev_y, f.y, hi),
				"angle": lerp_angle(prev_angle, f.angle, hi),
				"side": side,
				"point": Vector2(found.y, found.z),
				"at": f.t - dt * (1 - hi)
			}
	return {}
