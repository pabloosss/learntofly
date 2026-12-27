extends RefCounted

const TRACK_PIXELS = 38.0
# Wysokość w pikselach zachowuje dodatnie nachylenie również ponad chmurami.
# Przejście od 34 do 18 px/m nie zatrzymuje ruchu tła na dużej wysokości.
static func elevation(h:float):
	var past=maxf(0.0,h-10.0)
	return 34.0*minf(10.0,h)+18.0*past+144.0*(1.0-exp(-past/9.0))

const SPACE_HEIGHT = 4000
const RAMP_TIME = 2.15
const OASIS = 6000
const SEA_START = 2120.0
const SEA_END = 3890.0
const SOUTH_SEA = 6300.0
const ICE_SHORE = 7100.0
const POLAR_GOAL = 5000000

# Do oazy oba akty mają identyczną drogę. Skala wyprawy powiększa
# licznik dopiero dalej. Kamera, ślady i brzegi zawsze używają metrów trasy.
static func track_m(x:float,rate:float)->float:
	return x if rate<=1.0 or x<=OASIS else OASIS+(x-OASIS)/rate

static func map_m(m:float,rate:float)->float:
	return m if rate<=1.0 or m<=OASIS else OASIS+(m-OASIS)*rate

# Ten sam brzeg dla kolizji, warstwy pod postacią i znaków na trasie.
static func over_water(act, x, _goal, _has_foes, rate=1.0):
	var m=track_m(x,rate)
	return (m>SEA_START and m<SEA_END) or (act==2 and m>SOUTH_SEA and m<ICE_SHORE)

# Wspólny punkt odniesienia dla rysowania, kolizji i efektów kontaktu.
# Odległość środka kurczaka od powierzchni (piksele, dodatnia w górę).
static func pilot_height(h: float) -> float:
	return elevation(maxf(0.0, h)) + 32.0 - 12.0 * (1.0 - smoothstep(0.0, 1.8, h))


# Oba argumenty pozycyjne są w fizycznych metrach trasy, także w Akcie II.
static func screen_x(m: float, camera_m: float, origin: float, scale_x: float) -> float:
	return origin + (m - camera_m) * scale_x
